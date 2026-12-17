#!/usr/bin/env python3
"""Baixa as skills de terceiros de um skills-lock.json, cada uma no commit fixado.

Uso: python3 fetch-skills.py <skills-lock.json> <destino/.claude/skills> [--force] [--only a,b]

Sem --force, uma skill que já existe no destino fica como está.
"""

import io
import json
import shutil
import sys
import tarfile
import urllib.request
from pathlib import Path, PurePosixPath


def download(repo, commit):
    url = f"https://codeload.github.com/{repo}/tar.gz/{commit}"
    with urllib.request.urlopen(url, timeout=120) as response:
        return tarfile.open(fileobj=io.BytesIO(response.read()), mode="r:gz")


def members_under(archive, prefix):
    prefix = prefix.strip("/")
    for member in archive.getmembers():
        parts = PurePosixPath(member.name).parts[1:]
        if not parts:
            continue
        relative = PurePosixPath(*parts)
        if prefix in ("", "."):
            yield member, relative
            continue
        try:
            yield member, relative.relative_to(prefix)
        except ValueError:
            continue


def wanted(relative, include):
    if not include:
        return True
    text = relative.as_posix()
    return any(text == item or text.startswith(item.rstrip("/") + "/") for item in include)


def extract(archive, prefix, target, include=None):
    written = 0
    for member, relative in members_under(archive, prefix):
        if not member.isfile() or relative.as_posix() == "." or not wanted(relative, include):
            continue
        destination = target / relative
        destination.parent.mkdir(parents=True, exist_ok=True)
        with archive.extractfile(member) as source, open(destination, "wb") as sink:
            shutil.copyfileobj(source, sink)
        written += 1
    return written


def fetch(name, entry, root, force):
    target = root / name
    if target.exists() and not force:
        return "mantida"
    if target.exists():
        shutil.rmtree(target)
    archive = download(entry["repo"], entry["commit"])
    count = extract(archive, entry["path"], target, entry.get("include"))
    for folder, source in entry.get("extra", {}).items():
        count += extract(archive, source, target / folder)
    license_path = entry.get("license")
    if license_path:
        count += extract(archive, ".", target, [license_path])
    if not (target / "SKILL.md").exists():
        shutil.rmtree(target, ignore_errors=True)
        raise RuntimeError(f"{name}: SKILL.md não encontrado em {entry['repo']}@{entry['commit'][:7]}:{entry['path']}")
    return f"{count} arquivos"


def main():
    argv = sys.argv[1:]
    if "--only" in argv:
        index = argv.index("--only")
        argv = argv[:index] + argv[index + 2 :]
    args = [arg for arg in argv if not arg.startswith("--")]
    if len(args) != 2:
        sys.exit(__doc__)
    lock = json.loads(Path(args[0]).read_text(encoding="utf-8"))
    root = Path(args[1])
    root.mkdir(parents=True, exist_ok=True)
    force = "--force" in sys.argv
    only = None
    if "--only" in sys.argv:
        only = set(sys.argv[sys.argv.index("--only") + 1].split(","))
    failures = 0
    for name, entry in sorted(lock["skills"].items()):
        if only and name not in only:
            continue
        try:
            print(f"{name}: {fetch(name, entry, root, force)}")
        except Exception as error:
            failures += 1
            print(f"aviso: {error}", file=sys.stderr)
    sys.exit(1 if failures else 0)


if __name__ == "__main__":
    main()
