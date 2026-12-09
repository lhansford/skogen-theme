# Skogen Theme

A dark color theme for VS Code, Zed, Gram, Flow Control, kitty, Ghostty, and zsh (oh-my-zsh), built from one palette.

## Single source of truth

`src/skogen/palette.gleam` holds every hex value. `src/skogen.gleam` maps those colors to VS Code scopes, Zed keys, kitty keys, Ghostty keys, and demo CSS variables, then writes the generated files. `mise run build` (`gleam run`, JavaScript target) regenerates them all.

| File | Kind |
|------|------|
| `src/skogen/palette.gleam` | source: palette colors, shared roles, one role record per tool (`vscode`, `zed`, `gram`, `flow`, `kitty`, `ghostty`), `zed_format` (the tools that take a Zed theme file: Zed, and Gram, a fork of Zed), the shared `syntax` record, `ansi` |
| `src/skogen/types.gleam` | source: per-tool role record types, the `Syntax` and `Ansi` record types |
| `src/skogen/captures.gleam` | source: Tree-sitter capture → syntax role color and italic, with Zed's prefix fallback for lookups. `flow_colors` is Flow's list: Zed's, minus the Zed-only names, plus the `markup.*` and `text.*` names that Flow's highlight queries (`neurocyte/flow-syntax`) emit |
| `src/skogen/ansi.gleam` | source: the 16 ANSI colors as numbered slots, shared by every writer |
| `src/skogen/zed.gleam` | source: Zed writer |
| `src/skogen/flow.gleam` | source: Flow writer. `flow.keys` is the only list of Flow's 44 UI keys in `src/`: it maps each key's fg and bg to Flow roles. Also writes tokens from `captures.flow_colors` and the ANSI colors |
| `src/skogen/report.gleam` | source: finds the keys whose color is the placeholder |
| `schemas/zed-theme-v0.2.0.json` | copy of Zed's theme schema, read by the Zed tests |
| `src/skogen.gleam` | source: scope → role map, output writers |
| `src/skogen/ffi.mjs` | source: Shiki call, JSON pretty-print |
| `demo/template.html`, `demo/styles.css`, `demo/samples/*` | source |
| `themes/vscode/skogen-color-theme.json` | generated |
| `themes/zed/skogen.json` | generated |
| `themes/gram/skogen.json` | generated |
| `themes/flow/skogen.json` | generated |
| `themes/kitty/skogen.conf` | generated |
| `themes/ghostty/Skogen` | generated |
| `demo/palette.css`, `demo/index.html` | generated |
| `themes/skogen.zsh-theme` | hand-written |

Each tool has a role record that lists all of its roles. A role takes a palette color or a shared role; a shared role is a top-level constant in `palette.gleam` for a purpose that more than one tool has (see `docs/adr/0001-shared-and-per-tool-roles.md`). Change a color or a scope in the source, then run `mise run build`. Each tool's theme lives in `themes/<tool>/`. A role with no chosen color uses `palette.placeholder` (magenta). `mise run build` prints, for each tool, the keys that still use the placeholder; this does not fail the build. Generated files are committed because VS Code, Zed, kitty, and Ghostty read them directly; a hand edit to one is lost on the next build.

The zsh theme uses named ANSI colors (`black`, `blue`, `red`, `green`, `yellow`), so it takes its colors from the kitty palette.

## Checking a change

- `mise run test` runs the unit tests in `test/`. Each test gives a writer a role record with known colors and checks the key and color pairs in its output.
- `mise run demo` opens `demo/index.html`. Shiki renders `demo/samples/*` with VS Code's own grammars and the generated theme, so the code blocks show the real token colors.
- The tests also fail if a Zed style key is not in the property list of `schemas/zed-theme-v0.2.0.json`, or if any tool gets a palette color that is not `#rrggbb` or `#rrggbbaa`. Zed's own schema accepts unknown keys and any color string, so a schema validator would catch neither. Test fixtures shared by several test files are in `test/fixtures.gleam`.
- In Zed, copy or link `themes/zed/skogen.json` into `~/.config/zed/themes/` and pick Skogen in **theme selector: toggle**. For Gram, do the same with `themes/gram/skogen.json` and `~/.config/gram/themes/`.
- In Flow, link `themes/flow/skogen.json` into `~/.config/flow/themes/`, restart Flow, and pick `skogen` in **Change color theme** (ctrl+t). Flow rejects the whole file on an unknown key, a missing required key, or a color that is not `#rrggbb` (alpha goes in its own field). `test/flow_test.gleam` checks the output against a copy of the key list in `src/tui/CustomTheme.zig` in `neurocyte/flow`. When Flow adds or removes a key, update that copy by hand.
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
