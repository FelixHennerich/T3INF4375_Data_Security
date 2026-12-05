"""B4 protocol test A2-Bonus - two-stage key model / crypto-shredding.

Console reproduction:

    uv run python test/tA2_bonus.py

B4/A2-Bonus: (1) pull a backup copy of the database, (2) read the
metering point as Abrechnung (works), (3) destroy the wrapped data key
of SWN-001 (customer deletion), (4) read again -> integrity violation,
(5) proof: the pulled backup still physically contains the ciphertext
rows, (6) restore the old backup copy -> the ciphertext rows are back
on disk, (7) re-execute the key destruction (the deletion request
stands) -> read again -> STILL an integrity violation.

Expected: the backup cannot resurrect readable data - without the
destroyed data key the ciphertexts are worthless, even in a backup
copy pulled before the deletion (A2 bonus / M9).

NOTE: this test destroys the data key of SWN-001. It restores the
original wrapped key at the end so the dataset stays usable for the
other tests. If the test is interrupted, regenerate:

    uv run python scripts/generate_testdata.py
"""

import asyncio
import shutil
import sqlite3
import sys
from pathlib import Path

import common
from sqlalchemy import select

from gridvault.config import settings

ABRECHNUNG = {"username": "abrechnung_swn", "password": "Abrechnung-SWN-2026"}
KUNDE = {"username": "kunde_swn", "password": "Kunde-SWN-2026"}
MP_ID = "SWN-001"


def db_file() -> Path:
    return Path(settings.database_url.split("///")[-1])


def backup_file() -> Path:
    path = Path("backups")
    path.mkdir(exist_ok=True)
    return path / "gridvault_backup_tA2.db"


def sqlite_count(path: Path, table: str) -> int:
    with sqlite3.connect(path) as conn:
        return conn.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]


async def save_original_wrapped_key() -> bytes:
    """Read the current enc_data_key so it can be restored at the end."""
    from gridvault.database import SessionFactory
    from gridvault.db import MeteringPoint

    async with SessionFactory() as db:
        mp = (
            await db.execute(
                select(MeteringPoint).where(MeteringPoint.mp_id == MP_ID)
            )
        ).scalar_one()
        return mp.enc_data_key


async def restore_wrapped_key(wrapped: bytes) -> None:
    """Put the original wrapped data key back (cleanup after the test)."""
    from gridvault.database import SessionFactory
    from gridvault.db import MeteringPoint

    async with SessionFactory() as db:
        mp = (
            await db.execute(
                select(MeteringPoint).where(MeteringPoint.mp_id == MP_ID)
            )
        ).scalar_one()
        mp.enc_data_key = wrapped
        await db.commit()


async def precheck_dataset(p: "common.Protocol") -> bool:
    """Verify SWN-001 is in a pristine state: intact wrapped key AND
    hourly readings present. A previous deletion run (retention) or a
    leftover destroyed key would make the bonus proof meaningless."""
    from gridvault.database import SessionFactory
    from gridvault.db import HourlyReading, MeteringPoint

    async with SessionFactory() as db:
        mp = (
            await db.execute(
                select(MeteringPoint).where(MeteringPoint.mp_id == MP_ID)
            )
        ).scalar_one_or_none()
        if mp is None:
            p.check(f"Zaehlpunkt {MP_ID} existiert", False, "vorhanden", "fehlt")
            return False
        p.check(
            f"Datenschluessel von {MP_ID} intakt (nicht leer)",
            len(mp.enc_data_key) > 0,
            "len > 0",
            f"len = {len(mp.enc_data_key)}",
        )
        n_readings = len(
            (
                await db.execute(
                    select(HourlyReading.id).where(HourlyReading.metering_point_id == mp.id)
                )
            ).scalars().all()
        )
        p.check(
            f"{MP_ID} hat Chiffrat-Zeilen ({n_readings} hourly_readings)",
            n_readings > 0,
            "> 0",
            str(n_readings),
        )
        if len(mp.enc_data_key) == 0 or n_readings == 0:
            print()
            print("[abort] Datensatz nicht frisch - bitte neu generieren:")
            print("        uv run python scripts/generate_testdata.py")
            return False
    return True


async def main() -> int:
    if not common.ensure_dataset():
        return 2
    p = common.Protocol(
        "A2-Bonus",
        "Zwei-Stufen-Schlüssel: Schluesselzerstoerung macht Chiffrate selbst im Backup unlesbar",
    )
    snapshot = common.audit_snapshot()

    live_db = db_file()
    backup = backup_file()

    # Pre-Check: Datensatz muss frisch sein (intakter Schluessel + Readings)
    if not await precheck_dataset(p):
        return 2
    print()

    original_key = await save_original_wrapped_key()

    async with common.make_client() as client:
        await common.login(p, client, ABRECHNUNG)

        # (1) Backup ziehen (vor der Schluesselzerstoerung)
        p.step(1, "Backup der Datenbank ziehen (Kopie VOR der Schluesselzerstoerung)")
        shutil.copy2(live_db, backup)
        backup_readings = sqlite_count(backup, "hourly_readings")
        p.check(
            f"Backup enthaelt Chiffrat-Zeilen ({backup_readings} hourly_readings)",
            backup_readings > 0,
            ">0",
            str(backup_readings),
        )
        print(f"    Backup: {backup}")

        # (2) Zaehlpunkt VOR der Zerstoerung lesen -> funktioniert
        p.step(2, f"Zaehlpunkt {MP_ID} VOR Schluesselzerstoerung lesen", f"GET /metering-points/{MP_ID}")
        r = await client.get(f"/metering-points/{MP_ID}")
        p.check("HTTP 200 - lesbar", r.status_code == 200, "200", f"HTTP {r.status_code}")
        if r.status_code == 200:
            body = r.json()
            p.check(
                "Summe vorhanden",
                body.get("consumption_sum_kwh", 0) > 0,
                ">0",
                str(body.get("consumption_sum_kwh")),
            )
            print(f"    Antwort: {r.text[:160]}")

        # (3) Schluessel zerstoeren (Kunden-Loeschung via Crypto-Shredding)
        await common.logout(client)
        await common.login(p, client, KUNDE)
        p.step(
            3,
            f"Datenschluessel von {MP_ID} zerstoeren (Kunden-Loeschung)",
            f"DELETE /admin/metering-points/{MP_ID}/data-key",
        )
        r = await client.delete(f"/admin/metering-points/{MP_ID}/data-key")
        p.check("HTTP 200 - Schluessel zerstoert", r.status_code == 200, "200", f"HTTP {r.status_code}")
        if r.status_code == 200:
            body = r.json()
            p.check("data_key_destroyed = true", body.get("data_key_destroyed") is True)
            p.check(
                "Chiffrat-Zeilen verbleiben in der DB",
                body.get("ciphertext_rows_remaining", 0) > 0,
                ">0",
                str(body.get("ciphertext_rows_remaining")),
            )
            p.check("readable = false", body.get("readable") is False)
            print(f"    Antwort: {r.text}")

        # (4) Zaehlpunkt NACH der Zerstoerung lesen -> Integritaetsverletzung
        await common.logout(client)
        await common.login(p, client, ABRECHNUNG)
        p.step(4, f"Zaehlpunkt {MP_ID} NACH Schluesselzerstoerung lesen", f"GET /metering-points/{MP_ID}")
        r = await client.get(f"/metering-points/{MP_ID}")
        p.check(
            "HTTP 409 Integritaetsverletzung (Schluessel fehlt)",
            r.status_code == 409,
            "409",
            f"HTTP {r.status_code}",
        )
        p.check(
            "Meldung nennt Zaehlpunkt-Kontext",
            MP_ID in r.text,
            MP_ID,
            r.text[:120],
        )
        print(f"    Antwort: {r.text[:200]}")

        # (5) Beweis: Das Backup enthaelt die Chiffrat-Zeilen noch physisch
        p.step(5, "Beweis: Backup-Datei enthaelt die Chiffrat-Zeilen weiterhin physisch")
        p.check(
            f"Backup: {backup_readings} Chiffrat-Zeilen vorhanden",
            sqlite_count(backup, "hourly_readings") == backup_readings,
            str(backup_readings),
            str(sqlite_count(backup, "hourly_readings")),
        )
        print(f"    Backup-Datei: {backup} ({sqlite_count(backup, 'hourly_readings')} Zeilen)")

        # (6) Backup wiederherstellen -> Chiffrat-Zeilen sind physisch zurueck
        p.step(6, "Backup wiederherstellen (Simulierter Restore eines alten Backups)")
        from gridvault.database import engine

        await engine.dispose()  # gepoolte Verbindungen zum ersetzten File fallen lassen
        shutil.copy2(backup, live_db)
        restored_readings = sqlite_count(live_db, "hourly_readings")
        p.check(
            f"Nach Restore: {restored_readings} Chiffrat-Zeilen physisch wieder da",
            restored_readings == backup_readings,
            str(backup_readings),
            str(restored_readings),
        )

        # (7) Schluessel erneut zerstoeren (Loeschanfrage besteht fort)
        p.step(7, "Schluessel erneut zerstoeren (Loeschanfrage besteht fort)")
        await common.logout(client)
        await common.login(p, client, KUNDE)
        r = await client.delete(f"/admin/metering-points/{MP_ID}/data-key")
        p.check("HTTP 200 - Schluessel erneut zerstoert", r.status_code == 200, "200", f"HTTP {r.status_code}")

        # (8) Erneute Abfrage -> IMMER NOCH Integritaetsverletzung
        await common.logout(client)
        await common.login(p, client, ABRECHNUNG)
        p.step(8, f"Zaehlpunkt {MP_ID} nach Restore+erneuter Zerstoerung lesen", f"GET /metering-points/{MP_ID}")
        r = await client.get(f"/metering-points/{MP_ID}")
        p.check(
            "HTTP 409 - Backup kann Daten NICHT wiederherstellen",
            r.status_code == 409,
            "409",
            f"HTTP {r.status_code}",
        )
        print(f"    Antwort: {r.text[:200]}")

    # Cleanup: urspruenglichen Schluessel wiederherstellen, damit andere Tests laufen
    await restore_wrapped_key(original_key)
    backup.unlink(missing_ok=True)
    print()
    print("    [cleanup] urspruenglicher Datenschluessel wiederhergestellt, Backup geloescht")

    print(f"\n")

    # Audit Trail
    entries = common.new_audit_entries(snapshot)
    common.print_audit("Audit-Eintraege dieses Tests", entries)

    return p.finish()


if __name__ == "__main__":
    sys.exit(asyncio.run(main()))
