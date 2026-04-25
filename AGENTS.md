# Skogen Theme

A dark color theme distributed as three independent targets from a single repo:

| Target | File | Format |
|--------|------|--------|
| VS Code extension | `themes/skogen-color-theme.json` | VS Code theme JSON (TextMate scopes) |
| Kitty terminal | `themes/skogen.conf` | Kitty color config (`vim:ft=kitty`) |
| Zsh (oh-my-zsh) | `themes/skogen.zsh-theme` | Zsh prompt script |

There is no build step — each file is consumed directly by its target application.

## Color Palette

Colors are not centralized; they are manually synced across the three files. Key colors used throughout:

- **Background**: `#2a2a26`
- **Foreground / punctuation**: `#D0D0D2`
- **Green (strings, cursor)**: `#4E683E` / `#7D9863`
- **Orange (keywords, URL)**: `#D0883E` / `#FF8445`
- **Yellow (types, selection bg)**: `#FFF7D0`
- **Red (numbers, ANSI red)**: `#ff7a7a` / `#E25E3E`
- **Comment**: `#515b62`

When adding or changing a color, update it in all three target files to keep them consistent.

## VS Code Theme (`themes/skogen-color-theme.json`)

- Base theme is `vs-dark` (set in `package.json` → `contributes.themes[].uiTheme`).
- Token colors use TextMate scopes. Test scope assignments with **Developer: Inspect Editor Tokens and Scopes** (`Ctrl+Shift+P`).
- Hot-reload: pressing F5 opens an Extension Development Host; edits to the theme JSON apply automatically.

## Zsh Theme (`themes/skogen.zsh-theme`)

- Designed for **oh-my-zsh** — install by copying/symlinking into `$ZSH_CUSTOM/themes/`.
- Requires a **Powerline-patched font** (the `SEGMENT_SEPARATOR` uses ``).
- `prompt_env` reads the local runtime version via `mise ls --local --no-header` and displays it in the prompt segment.
- Adapted from oh-my-zsh's `fino` theme and Cobalt2.

## Testing

- `scripts/test_colors.sh` — prints ANSI 16-color grid to terminal for visual verification. Not automated.
- No automated test suite exists.

## Publishing (VS Code)

Package with `vsce` (VS Code Extension Manager):
```
npx @vscode/vsce package
```
The `.vscodeignore` file excludes `.vscode/`, `.vscode-test/`, `.gitignore`, and `vsc-extension-quickstart.md` from the packaged `.vsix`.
