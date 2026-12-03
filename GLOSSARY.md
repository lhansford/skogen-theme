# Skogen

One dark color palette, applied to several tools (editor, terminals, shell prompt).

## Language

**Palette color**:
A named hex value chosen for Skogen, such as `green` or `cream`.
_Avoid_: Constant, swatch

**Role**:
The purpose a color serves in a tool, such as background, comment, or split divider. Each role takes one palette color.
_Avoid_: Slot, token color

**ANSI color**:
One of the 16 numbered terminal colors (0 to 15) that terminal programs ask for by number.
_Avoid_: Terminal palette, color index

**Placeholder**:
A deliberately wrong color given to a role that has no chosen palette color yet, so it is easy to see.
_Avoid_: Default, TODO color

**Theme**:
The generated file that one tool reads to show Skogen.
_Avoid_: Color scheme, config
