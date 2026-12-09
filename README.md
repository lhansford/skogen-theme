# Skogen theme

A dark color theme for VS Code, Zed, Gram, kitty, Ghostty, and zsh.

## Install

- **VS Code**: run `mise run package`, then `code --install-extension dist/skogen-0.0.1.vsix`. Pick "Skogen" in **Preferences: Color Theme**.
- **Zed**: run `ln -s /path/to/skogen-theme/themes/zed/skogen.json ~/.config/zed/themes/`, then pick "Skogen" in **theme selector: toggle**.
- **Gram**: run `ln -s /path/to/skogen-theme/themes/gram/skogen.json ~/.config/gram/themes/`, then pick "Skogen" in **theme selector: toggle**.
- **Kitty**: add `include /path/to/skogen-theme/themes/kitty/skogen.conf` to `~/.config/kitty/kitty.conf`.
- **Ghostty**: run `ln -s /path/to/skogen-theme/themes/ghostty/Skogen ~/.config/ghostty/themes/`, then add `theme = Skogen` to `~/.config/ghostty/config`.
- **Zsh (oh-my-zsh)**: run `ln -s /path/to/skogen-theme/themes/skogen.zsh-theme "$ZSH_CUSTOM/themes/"`, then set `ZSH_THEME="skogen"` in `~/.zshrc`. Needs a Powerline-patched font.

## Development

Needs [mise](https://mise.jdx.dev) and Node.

1. Run `mise install && npm install`
2. Edit colors in `src/skogen/palette.gleam`
3. Run `mise run build` to regenerate the themes and the demo
4. Run `mise run demo` to check the result, or press F5 in VS Code for a live editor
