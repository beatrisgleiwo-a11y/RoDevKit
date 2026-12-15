"""Compare embedded scripts in two Roblox XML exports."""
import argparse
import difflib
import pathlib
import sys
import xml.etree.ElementTree as ET
from urllib.parse import quote


def scripts(file):
    result = {}

    def visit(parent, prefix):
        counts = {}
        for item in parent.findall("Item"):
            kind = item.get("class", "Item")
            props = item.find("Properties")
            name = item.findtext("./Properties/*[@name='Name']") or kind
            key = quote(name, safe="") + "@" + quote(kind, safe="")
            counts[key] = counts.get(key, 0) + 1
            path = prefix + key + f"#{counts[key]}"
            if kind in {"Script", "LocalScript", "ModuleScript"}:
                source = props.find("*[@name='Source']") if props is not None else None
                if source is None:
                    raise ValueError(f"Source ausente em {path}")
                result[path] = source.text or ""
            visit(item, path + "/")

    root = ET.parse(file).getroot()
    if root.tag != "roblox":
        raise ValueError("Esperado XML do Roblox (.rbxlx ou .rbxmx)")
    visit(root, "")
    return result


def compare(before, after, summary=False):
    for path in sorted(before.keys() | after.keys()):
        if before.get(path) == after.get(path):
            continue
        status = "A" if path not in before else "D" if path not in after else "M"
        yield f"{status} {path}"
        if not summary:
            yield from difflib.unified_diff(
                before.get(path, "").splitlines(keepends=True),
                after.get(path, "").splitlines(keepends=True),
                "a/" + path, "b/" + path, lineterm="")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("before", type=pathlib.Path)
    parser.add_argument("after", type=pathlib.Path)
    parser.add_argument("--summary", action="store_true", help="Hide source code")
    args = parser.parse_args()
    try:
        changes = list(compare(scripts(args.before), scripts(args.after), args.summary))
    except (OSError, ET.ParseError, ValueError, LookupError) as error:
        print(error, file=sys.stderr)
        return 2
    for line in changes:
        print(line.rstrip("\n"))
    return int(bool(changes))


if __name__ == "__main__":
    sys.exit(main())
