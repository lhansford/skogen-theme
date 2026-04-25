# Skogen Theme TODO

## VS Code Theme — `skogen-color-theme.json`

### UI Colours (only 4 of ~80+ defined)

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

### Potential Bug

- [ ] `editor.foreground` is `#f200fa` (hot pink/magenta) — this is the default text colour for all code. Likely should be `#D0D0D2`.

---

## Kitty Theme — `skogen.conf`

### Missing 16-Colour Palette (commented out / using defaults)

- [ ] `color0` (black) — currently default `#000000`
- [ ] `color8` (bright black) — currently default `#767676`
- [ ] `color6` (cyan) — unset
- [ ] `color14` (bright cyan) — unset
- [ ] `color7` (white) — currently default `#dddddd`
- [ ] `color15` (bright white) — currently default `#ffffff`

### Other Commented-Out Sections

- [ ] `active_border_color`
- [ ] `inactive_border_color`
- [ ] `bell_border_color`
- [ ] All tab bar colours (6 keys)
- [ ] All mark colours (6 keys)
- [ ] OS titlebar colours (wayland/macos)

---

## ZSH Theme — `skogen.zsh-theme`

- [ ] Uses named terminal colours (black, red, green, yellow, blue) instead of hex values from the Skogen palette. Should be updated to reference the Skogen palette intentionally.
