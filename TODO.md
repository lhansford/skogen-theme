# Skogen Theme TODO

## VS Code Theme — `src/skogen.gleam`

### UI Colours (only 4 of ~80+ defined)

- [ ] Simplify this list to about 12 base surfaces (`foreground`, `focusBorder`, activity bar, side bar, panel, status bar, title bar, tabs, `editorGroupHeader.tabsBackground`, widget, input); leave the rest to `vs-dark`
- [ ] Add the 16 `terminal.ansi*` colours from `palette.ansi`

#### Activity Bar
- [ ] `activityBar.background`
- [ ] `activityBar.foreground`
- [ ] `activityBar.inactiveForeground`

#### Side Bar
- [ ] `sideBar.background`
- [ ] `sideBar.foreground`

#### Status Bar
- [ ] `statusBar.background`
- [ ] `statusBar.foreground`
- [ ] `statusBar.noFolderBackground`

#### Title Bar
- [ ] `titleBar.activeBackground`
- [ ] `titleBar.activeForeground`

#### Editor
- [ ] `editor.selectionBackground`
- [ ] `editor.lineHighlightBackground`
- [ ] `editorCursor.foreground`
- [ ] `editorLineNumber.foreground`
- [ ] `editor.findMatchBackground`
- [ ] `editorIndentGuide.background`
- [ ] `editorGutter.background`

#### Tabs
- [ ] `tab.activeBackground`
- [ ] `tab.activeForeground`
- [ ] `tab.inactiveBackground`
- [ ] `tab.inactiveForeground`

#### Inputs/Buttons
- [ ] `input.background`
- [ ] `input.foreground`
- [ ] `input.border`
- [ ] `button.background`
- [ ] `button.foreground`

#### Lists
- [ ] `list.activeSelectionBackground`
- [ ] `list.focusBackground`
- [ ] `list.hoverBackground`

#### Panels
- [ ] `panel.background`
- [ ] `panel.border`
- [ ] `terminal.background`

#### Scrollbar/Minimap
- [ ] `scrollbarSlider.background`
- [ ] `minimap.background`

#### Notifications
- [ ] `notificationToast.border`
- [ ] `progressBar.background`

#### Widgets
- [ ] `editorWidget.background`
- [ ] `editorSuggestWidget.background`
- [ ] `editorBracketMatch.background`

### Token Colour Gaps

- [ ] `keyword` (base) — catch-all keyword fallback
- [ ] `entity.name.class` — class declarations
- [ ] `variable.other.object` — object references (e.g. `this`)
- [ ] `constant.language` — `true`, `false`, `null`
- [ ] `invalid`, `invalid.deprecated` — error/strikethrough highlighting
- [ ] `markup.*` — Markdown rendering (bold, italic, links)
- [ ] `string.regexp` — regex patterns
- [ ] `entity.other.attribute-name` (HTML) — HTML attributes
- [ ] `meta.tag` — HTML/XML tags
- [ ] `support.class` — built-in classes

### Token Rule Cleanup

- [ ] Change TSX/TS-specific scopes (`entity.name.tag.tsx`, `support.class.error.ts`, `meta.enum.declaration.ts`) to their generic parents
- [ ] Remove `text.html.markdown` (makes all Markdown body text grey)
- [ ] Optional: strings (`#4E683E` on `#2a2a26`) have about 2.3:1 contrast; brighten if not intentional

---

## Kitty Theme — `src/skogen/palette.gleam` (`ansi`), `src/skogen.gleam` (`kitty`)

### 16-Colour Palette Placeholders

- [ ] `color0` (black) — currently default `#000000`
- [ ] `color8` (bright black) — currently default `#767676`
- [ ] `color6` (cyan) — placeholder `#3f8a82` (random pick)
- [ ] `color14` (bright cyan) — placeholder `#7cc4b8` (random pick)
- [ ] `color7` (white) — currently default `#dddddd`
- [ ] `color15` (bright white) — currently default `#ffffff`
- [ ] `color13` (bright magenta) — uses the `#fd28ff` placeholder
- [ ] `color10` (bright green, `#4E683E`) is darker than `color2` (`#7D9863`); swap them

### Unset Keys

- [ ] `active_border_color`
- [ ] `inactive_border_color`
- [ ] `bell_border_color`
- [ ] All tab bar colours (6 keys)
- [ ] All mark colours (6 keys)
- [ ] OS titlebar colours (wayland/macos)

---

## ZSH Theme — `skogen.zsh-theme`

- [ ] `prompt_git`: change `if $(git rev-parse …)` to `if git rev-parse --is-inside-work-tree &>/dev/null`
- [ ] `prompt_env`: make `version` and `version_array` `local`
- [ ] `prompt_env`: add `(( $+commands[mise] )) || return` so prompts do not print "command not found" without mise

---

## Repo

- [ ] `package.json`: add `publisher` (`vsce package` fails without it), `repository`, `license`, `description`
- [ ] Add a `LICENSE` file
