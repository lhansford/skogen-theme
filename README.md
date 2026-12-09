# Skogen theme

A dark color theme for VS Code, Zed, Gram, Flow Control, kitty, Ghostty, and zsh.

## Install

Run each command from the root of this repository.

- **VS Code**: run `mise run package`, then `code --install-extension dist/skogen-0.0.1.vsix`. Pick "Skogen" in **Preferences: Color Theme**.
- **Zed**: run `mkdir -p ~/.config/zed/themes && ln -s "$PWD/themes/zed/skogen.json" ~/.config/zed/themes/`, then pick "Skogen" in **theme selector: toggle**.
- **Gram**: run `mkdir -p ~/.config/gram/themes && ln -s "$PWD/themes/gram/skogen.json" ~/.config/gram/themes/`, restart Gram, then pick "Skogen" in **theme selector: toggle**.
- **Flow Control**: run `mkdir -p ~/.config/flow/themes && ln -s "$PWD/themes/flow/skogen.json" ~/.config/flow/themes/`, restart Flow, then pick "skogen" in **Change color theme** (ctrl+t).
- **Kitty**: run `echo "include $PWD/themes/kitty/skogen.conf" >> ~/.config/kitty/kitty.conf`.
- **Ghostty**: run `mkdir -p ~/.config/ghostty/themes && ln -s "$PWD/themes/ghostty/Skogen" ~/.config/ghostty/themes/`, then add `theme = Skogen` to `~/.config/ghostty/config`.
- **Zsh (oh-my-zsh)**: run `ln -s "$PWD/themes/skogen.zsh-theme" "$ZSH_CUSTOM/themes/"`, then set `ZSH_THEME="skogen"` in `~/.zshrc`. Needs a Powerline-patched font.

## Development

Needs [mise](https://mise.jdx.dev) and Node.

1. Run `mise install && npm install`
2. Edit colors in `src/skogen/palette.gleam`
3. Run `mise run build` to regenerate the themes and the demo
4. Run `mise run demo` to check the result, or press F5 in VS Code for a live editor
