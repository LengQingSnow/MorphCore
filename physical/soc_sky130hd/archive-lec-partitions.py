"""Archive reproducible EQY partition files, verify every byte, then release matched copies."""
from pathlib import Path
import hashlib
import json
import sys
import tarfile

def digest(file):
    h = hashlib.sha256()
    for block in iter(lambda: file.read(2**20), b""):
        h.update(block)
    return h.hexdigest()

def archive(folder):
    evidence = Path(__file__).resolve().parent / "evidence"
    folder = Path(folder).resolve(strict=True)
    if not folder.is_relative_to(evidence.resolve()) or folder.parts[-2:] != ("proof","partitions"):
        raise ValueError("Expected a prepared EQY proof/partitions folder under local evidence")
    target = folder.parent / "eqy-generated-partitions.tar.gz"
    if target.exists():
        raise FileExistsError(target)
    paths=sorted(folder.iterdir())
    if not paths or any(p.is_symlink() or not p.is_file() or p.suffix not in {".il",".sby",".json",".sv"} for p in paths):
        raise ValueError("Unexpected EQY directory contents")
    hashes={}
    for p in paths:
        with p.open("rb") as f:
            hashes[p.name]=digest(f)
    temp=target.with_suffix(".partial")
    with temp.open("xb") as stream, tarfile.open(mode="w:gz",fileobj=stream,compresslevel=4) as tar:
        for p in paths:
            tar.add(p,arcname="partitions/"+p.name,recursive=False)
    verified={}
    with tarfile.open(temp,mode="r|gz") as tar:
        for member in tar:
            if not member.isfile() or not member.name.startswith("partitions/"):
                raise ValueError(member.name)
            with tar.extractfile(member) as f:
                verified[member.name.removeprefix("partitions/")]=digest(f)
    if hashes != verified:
        raise ValueError("Archive byte verification failed")
    temp.rename(target)
    (folder.parent/"partition-sha256.json").write_text(json.dumps(hashes,indent=2)+"\n")
    for p in paths:
        with p.open("rb") as f:
            if digest(f)!=hashes[p.name]:
                raise ValueError(f"File changed since archival: {p}")
        p.unlink()
    print(f"Archived and verified {len(paths)} files, {target.stat().st_size} compressed bytes at {target}",flush=True)

if __name__=="__main__":
    for folder in sys.argv[1:]:
        archive(folder)
