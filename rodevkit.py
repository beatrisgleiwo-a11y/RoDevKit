"""RoDevKit • offline reviews for Roblox projects."""
import argparse
from collections import Counter
from pathlib import Path
import re
import sys
from xml.etree.ElementTree import ParseError

from placediff import scripts, compare

EXT = {".lua", ".luau", ".rbxlx", ".rbxmx"}
MASK = re.compile(r"""(?:--)?\[(=*)\[.*?\]\1\]|--[^\n]*|"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|""" + r"\x60(?:\\.|[^\x60\\])*\x60", re.S)
RULES = {
    "R01": (r"\b(?:if|elseif|while)\s+\w+\s*=[^=]", "Check assignment in condition. Use == for equality."),
    "R02": (r"\bnot\s+[A-Za-z_][\w.]*\s*[=~]=", "Check precedence. Use not (a == b) to negate the comparison."),
    "R03": (r"^\s*while\s+true\s+do\s+end\s*;?\s*$", "Empty infinite loop. Remove it or add an exit."),
    "P03": (r"(?<![\w.:])(?:spawn|delay)\s*\(", "Review legacy scheduling. Consider task.spawn or task.delay."),
    "P01": (r"(?<![\w.:])wait\s*\(", "Review legacy wait(). Consider task.wait()."),
    "P02": (r":GetDescendants\s*\(", "Review traversal cost if called frequently."),
}
FUNCTION = re.compile(r"^\s*(local\s+)?function\s+([\w.:]+)\s*\(([^)]*)\)")


def load(path):
    if not path.exists():
        raise ValueError(f"Missing path: {path}")
    files = [path] if path.is_file() else sorted(
        f for f in path.rglob("*") if f.is_file() and not f.is_symlink()
        and not {".git", "node_modules", ".venv"}.intersection(f.relative_to(path).parts))
    data = {}
    for f in files:
        ext = f.suffix.lower()
        name = f.relative_to(path).as_posix() if path.is_dir() else f.name
        if ext in {".lua", ".luau"}:
            data[name] = f.read_text(encoding="utf-8-sig")
        elif ext in EXT:
            for key, src in scripts(f).items():
                data[name + "/" + key] = src
    if not data:
        raise ValueError("No scripts found. Use .lua, .luau, .rbxlx or .rbxmx.")
    return data


def clean(src):
    return MASK.sub(lambda m: re.sub(r"[^\n]", " ", m[0]), src)


def scan(src):
    code = clean(src)
    words = Counter(re.findall(r"\w+", code))
    for n, line in enumerate(code.splitlines(), 1):
        for rule, (pattern, message) in RULES.items():
            if re.search(pattern, line):
                yield n, rule, message
        local = re.match(r"\s*local\s+(?:function\s+)?(\w+)\b", line)
        if local and not local[1].startswith("_") and words[local[1]] == 1:
            yield n, "D01", f"Possibly unused local: {local[1]}"


def docs(data):
    yield "# Script reference\n"
    for path, src in data.items():
        yield f"## {path}\n"
        notes = []
        count = 0
        for n, (raw, line) in enumerate(zip(src.splitlines(), clean(src).splitlines()), 1):
            if raw.lstrip().startswith("---") and not line.strip():
                notes.append(raw.lstrip()[3:].strip())
                continue
            fn = FUNCTION.match(line)
            if fn:
                count += 1
                yield f"- L{n} " + chr(96) + fn[2] + "(" + fn[3] + ")" + chr(96) + " " + " ".join(notes)
            notes.clear()
        if not count:
            yield "_No named function declarations found._"
        yield ""


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    sub = cli.add_subparsers(dest="command", required=True)
    for name in ("scan", "docs", "diff"):
        parser = sub.add_parser(name)
        parser.add_argument("path", type=Path)
        if name == "diff":
            parser.add_argument("after", type=Path)
            parser.add_argument("--summary", action="store_true")
    args = cli.parse_args()
    try:
        if args.command == "diff":
            lines = list(compare(scripts(args.path), scripts(args.after), args.summary))
            for line in lines:
                print(line.rstrip("\n"))
            return int(bool(lines))
        data = load(args.path)
        if args.command == "docs":
            print("\n".join(docs(data)))
            return 0
        total = 0
        for path, src in data.items():
            for n, rule, message in scan(src):
                print(f"{path}:{n} [{rule}] {message}")
                total += 1
        print(f"{len(data)} scripts | {total} findings")
        return int(bool(total))
    except (OSError, ValueError, ParseError, LookupError) as error:
        cli.error(str(error))


if __name__ == "__main__":
    sys.exit(main())
