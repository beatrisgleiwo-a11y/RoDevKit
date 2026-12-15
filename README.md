![RoDevKit — Local code review for Roblox projects](banner.svg)

[Português](LEIAME.md) · [Contributing](CONTRIBUTING.md) · [MIT](LICENSE)

Review Luau files and Roblox XML exports locally. Compare embedded scripts without reading unrelated XML changes, find code worth checking, and generate a Markdown function index. No account, external packages or network access required.

## Try it in a minute

From the repository root with Python 3.10+ run

~~~sh
python rodevkit.py scan examples
python rodevkit.py diff examples/antes.rbxmx examples/depois.rbxmx
python rodevkit.py docs examples/Review.luau > reference.md
~~~

The first command deliberately reports three findings. The second shows a speed change from 8 to 16. Both return 1 by design. The third writes a Markdown file.

~~~text
Review.luau:2 [D01] Possibly unused local: oldSpeed
Review.luau:6 [P01] Review legacy wait(). Consider task.wait().
Review.luau:7 [P02] Review traversal cost if called frequently.
3 scripts | 3 findings
~~~

## Commands

| Command | Input | Result |
|---|---|---|
| `scan PATH` | File or directory | Line numbers and review suggestions |
| `docs PATH` | File or directory | Named, single-line function declarations with adjacent `---` comments |
| `diff BEFORE AFTER [--summary]` | Two Roblox XML files | Added, deleted or modified scripts (A/D/M). Summary hides source lines |

Scan and docs accept .lua, .luau, .rbxlx and .rbxmx. Export binary places or models to XML first. Use trusted files. Review reports before sharing, since they can contain private paths, comments or code. Exit codes are 0 for success without findings, 1 for findings or differences and 2 for input errors. The original `placediff.py` command remains available.

## How to read the results

- **R01** flags a possible assignment in a simple condition. Verify whether equality was intended.
- **R02** checks expressions like `not a == b`. Use parentheses to make the intended grouping clear.
- **R03** flags a standalone empty `while true do end` on one line.
- **P03** suggests reviewing unqualified spawn and delay calls. Check timing before migrating.
- **D01** checks whether a local name appears only once. It ignores names starting with an underscore. Check scope and interpolated strings before removing anything.
- **P01** flags unqualified wait calls. Check timing assumptions before changing them.
- **P02** flags descendant traversal. Check call frequency and tree size before optimizing.

These are text heuristics. They can miss multiline constructs or confuse scopes and strings. They do not measure runtime or establish that code is safe to delete. PlaceDiff matches scripts by hierarchy, class and sibling order among identical names. Moves can appear as deletion plus addition. Duplicate names can make comparisons ambiguous.

## Studio panel (experimental)

Copy [the plugin](plugin/RoDevKit.luau) into the local Studio plugins folder as RoDevKit.lua and restart Studio. Open Plugins → RoDevKit. The panel uses Portuguese labels.

- Projeto scans accessible project scripts. Seleção scans selected objects and descendants.
- Demo shows three synthetic results. Expect two warnings under Avisos and one suggestion under Dicas.
- Click a real result to navigate to the source line. Rescan after edits.

The panel supports R01–R03 and P01–P03. Its text rules can miss multiline expressions. D01, diffs and docs remain CLI features.

## Roadmap

- [x] Offline CLI, XML comparison and Markdown index
- [x] Studio panel with filters and demo data
- [x] Verify docking and editor navigation with a temporary script in Studio
- [ ] Add scope-aware Luau analysis and move detection

Independent community project. No affiliation with Roblox.
