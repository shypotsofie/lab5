from __future__ import annotations
import shutil
import sys
from datetime import datetime
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile


def log_message(log_file: Path, message: str) -> None:
    timestamp = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    line = f"{timestamp} {message}"
    print(line)
    with log_file.open("a", encoding="utf-8") as stream:
        stream.write(line + "\n")


def create_archive(backup_dir: Path, archive_file: Path) -> None:
    with ZipFile(archive_file, "w", ZIP_DEFLATED) as archive:
        for file in backup_dir.rglob("*"):
            if file.is_file():
                archive.write(file, file.relative_to(backup_dir.parent))


def main() -> int:
    source_dir = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("input")
    output_dir = Path(sys.argv[2]) if len(sys.argv) > 2 else Path("output_py")

    backup_dir = output_dir / "backup"
    log_dir = backup_dir / "logs"
    text_dir = backup_dir / "text"
    data_dir = backup_dir / "data"  # Самостійна модифікація
    archive_dir = output_dir / "archive"
    log_file = output_dir / "automation.log"

    log_dir.mkdir(parents=True, exist_ok=True)
    text_dir.mkdir(parents=True, exist_ok=True)
    data_dir.mkdir(parents=True, exist_ok=True)
    archive_dir.mkdir(parents=True, exist_ok=True)

    if not source_dir.is_dir():
        log_message(log_file, f"ERROR Source directory does not exist: {source_dir}")
        return 1

    destinations = {
        ".log": log_dir,
        ".txt": text_dir,
        ".csv": data_dir,  # Самостійна модифікація
    }

    count = 0
    try:
        for file in source_dir.iterdir():
            if not file.is_file():
                continue

            destination = destinations.get(file.suffix.lower())
            if destination is None:
                continue

            shutil.copy2(file, destination / file.name)
            log_message(log_file, f"COPIED {file.name} -> {destination}")
            count += 1

        stamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        archive_file = archive_dir / f"backup_{stamp}.zip"
        create_archive(backup_dir, archive_file)

        log_message(log_file, f"ARCHIVE {archive_file}")
        log_message(log_file, f"DONE Files copied: {count}")
        return 0

    except OSError as error:
        log_message(log_file, f"ERROR {error}")
        return 2


if __name__ == "__main__":
    raise SystemExit(main())