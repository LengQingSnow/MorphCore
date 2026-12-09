"""Archive completed TritonRoute snapshots, keeping the newest ready to load."""

import gzip
import hashlib
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import time


def digest(stream):
    value = hashlib.sha256()
    for chunk in iter(lambda: stream.read(1024 * 1024), b""):
        value.update(chunk)
    return value.hexdigest()


def archive_completed(folder, retention=None):
    ordered = sorted(
        (int(match[1]), path)
        for path in folder.glob("drt_iter*.odb")
        if (match := re.fullmatch(r"drt_iter(\d+)\.odb", path.name))
    )
    for _, path in ordered[:-1]:
        archive = path.with_suffix(".odb.gz")
        temporary = archive.with_suffix(".gz.tmp")
        with path.open("rb") as source, gzip.open(temporary, "wb", compresslevel=1) as output:
            shutil.copyfileobj(source, output, length=1024 * 1024)
        with path.open("rb") as source, gzip.open(temporary, "rb") as output:
            if digest(source) != digest(output):
                raise RuntimeError(f"Compressed snapshot differs from {path.name}")
        temporary.replace(archive)
        path.unlink()
        print(f"Archived identical snapshot {archive.name}", flush=True)
    if retention is not None:
        archived = sorted(
            (int(match[1]), path)
            for path in folder.glob("drt_iter*.odb.gz")
            if (match := re.fullmatch(r"drt_iter(\d+)\.odb\.gz", path.name))
        )
        for _, path in archived[:-retention]:
            path.unlink()


def archive_snapshots(folder, retention):
    if retention is None:
        archive_completed(folder)
    else:
        for pass_folder in folder.glob("pass-[0-9][0-9]"):
            archive_completed(pass_folder, retention)


def main():
    snapshots, log = map(Path, sys.argv[1:3])
    retention_value = os.environ.get("MORPHCORE_RECENT_SNAPSHOTS")
    retention = None if retention_value is None else int(retention_value)
    if retention is not None and retention < 1:
        raise ValueError("MORPHCORE_RECENT_SNAPSHOTS must be positive")
    with log.open("w") as output, subprocess.Popen(
        sys.argv[3:], stdout=output, stderr=subprocess.STDOUT
    ) as route:
        try:
            while route.poll() is None:
                archive_snapshots(snapshots, retention)
                time.sleep(7)
            archive_snapshots(snapshots, retention)
        except Exception:
            if route.poll() is None:
                route.terminate()
            raise
        return route.returncode


if __name__ == "__main__":
    sys.exit(main())
