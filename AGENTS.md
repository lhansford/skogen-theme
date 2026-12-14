# Skogen Theme

A dark color theme for VS Code, Zed, Gram, kitty, Ghostty, and zsh (oh-my-zsh), built from one palette.

## Single source of truth

`src/skogen/palette.gleam` holds every hex value. Each tool has its own writer module (`src/skogen/vscode.gleam`, `src/skogen/zed.gleam`, `src/skogen/kitty.gleam`, `src/skogen/ghostty.gleam`) that maps those colors to that tool's keys. Every writer exposes a formatter (`theme`) that builds the tool's theme file from the role record, and one public `report_pairs` function: the key → color list that the placeholder report and the tests read. A `report_pairs` key can be a label that is not in the theme file (for example `tokenColors.Comment` for VS Code). `zed.style_pairs` and `zed.statuses` are public only so that the tests can read them. `src/skogen.gleam` orchestrates the build and prints the placeholder report; `src/skogen/demo.gleam` generates the demo page. To add a tool, add one `Output` to `outputs` in `src/skogen.gleam`. `mise run build` (`gleam run`, JavaScript target) regenerates them all.

| File | Kind |
|------|------|
| `src/skogen/palette.gleam` | source: palette colors, shared roles, one role record per tool (`vscode`, `zed`, `gram`, `kitty`, `ghostty`), `zed_format` (the tools that take a Zed theme file: Zed, and Gram, a fork of Zed), the shared `syntax` record, `ansi` |
| `src/skogen/types.gleam` | source: per-tool role record types, the `Syntax` and `Ansi` record types |
| `src/skogen/meta.gleam` | source: theme name, author, and the generated-file note, shared by every writer |
| `src/skogen/pairs.gleam` | source: `prefixed`, which adds a prefix to each key of a key → color list |
| `src/skogen/captures.gleam` | source: Tree-sitter capture → syntax role color and italic, with Zed's prefix fallback for lookups |
| `src/skogen/ansi.gleam` | source: the 16 ANSI colors as numbered slots, shared by every writer |
| `src/skogen/zed.gleam` | source: Zed writer |
| `src/skogen/vscode.gleam` | source: VS Code writer |
| `src/skogen/kitty.gleam` | source: kitty writer |
| `src/skogen/ghostty.gleam` | source: Ghostty writer |
| `src/skogen/syntax.gleam` | source: the syntax roles as a name → color list, read by the demo |
| `src/skogen/demo.gleam` | source: demo page generator (`palette.css`, swatches, code samples) |
| `src/skogen/report.gleam` | source: finds the keys whose color is the placeholder |
| `schemas/zed-theme-v0.2.0.json` | copy of Zed's theme schema, read by the Zed tests |
| `src/skogen.gleam` | source: build orchestration: one list of outputs that is written to disk and given to the placeholder report |
| `src/skogen/ffi.mjs` | source: Shiki call, JSON pretty-print |
| `demo/template.html`, `demo/styles.css`, `demo/samples/*` | source |
| `themes/vscode/skogen-color-theme.json` | generated |
| `themes/zed/skogen.json` | generated |
| `themes/gram/skogen.json` | generated |
| `themes/kitty/skogen.conf` | generated |
| `themes/ghostty/Skogen` | generated |
| `demo/palette.css`, `demo/index.html` | generated |
| `themes/skogen.zsh-theme` | hand-written |

Each tool's writer module lists all of that tool's roles in a role record. A role takes a palette color or a shared role; a shared role is a top-level constant in `palette.gleam` for a purpose that more than one tool has (see `docs/adr/0001-shared-and-per-tool-roles.md`). Change a color or a scope in the source, then run `mise run build`. Each tool's theme lives in `themes/<tool>/`. A role with no chosen color uses `palette.placeholder` (magenta). `mise run build` prints, for each tool, the keys that still use the placeholder; this does not fail the build. Generated files are committed because VS Code, Zed, kitty, and Ghostty read them directly; a hand edit to one is lost on the next build.

The zsh theme uses named ANSI colors (`black`, `blue`, `red`, `green`, `yellow`), so it takes its colors from the kitty palette.

## Checking a change

- `mise run test` runs the unit tests in `test/`. Content tests assert on each writer's `report_pairs` list. Format tests check single lines or entries of each formatter's output, such as one Ghostty `palette = N=#hex` line; do not add tests that compare a formatter's full output to a stored copy. To review a change to the real output, run `mise run build`, then `git diff themes/`.
- `mise run demo` opens `demo/index.html`. Shiki renders `demo/samples/*` with VS Code's own grammars and the generated theme, so the code blocks show the real token colors.
- The tests also fail if a Zed style key is not in the property list of `schemas/zed-theme-v0.2.0.json`, or if any tool gets a palette color that is not `#rrggbb` or `#rrggbbaa`. Zed's own schema accepts unknown keys and any color string, so a schema validator would catch neither. Test fixtures shared by several test files are in `test/fixtures.gleam`.
- In Zed, copy or link `themes/zed/skogen.json` into `~/.config/zed/themes/` and pick Skogen in **theme selector: toggle**. For Gram, do the same with `themes/gram/skogen.json` and `~/.config/gram/themes/`.
- In VS Code, F5 opens an Extension Development Host with the theme. **Developer: Inspect Editor Tokens and Scopes** shows the scope of any token.
- `scripts/test_colors.sh` prints the ANSI 16-color grid in the current terminal.

## Zsh theme

- Needs oh-my-zsh (`parse_git_dirty`) and a Powerline-patched font (the `` segment separator).
- `prompt_env` shows the local runtime version from `mise ls --local --no-header`.

## Publishing (VS Code)

`mise run package` runs `build`, then writes the `.vsix` to `dist/`. `.vscodeignore` is an allowlist: add a `!path` line for each new file the `.vsix` needs.

## Agent skills

### Issue tracker

Issues live in the Linear team Skogen (`SKO`). See `docs/agents/issue-tracker.md`.

### Domain docs

Single-context: one `GLOSSARY.md` and `docs/adr/` at the repo root. See `docs/agents/domain.md`.
