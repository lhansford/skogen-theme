# Skogen

One dark color palette, applied to several tools (editor, terminals, shell prompt).

## Language

**Palette color**:
A named hex value chosen for Skogen, such as `green` or `cream`.
_Avoid_: Constant, swatch

**Role**:
The purpose a color serves in one tool, such as Zed's panel background or kitty's active tab background. Each tool lists all of its roles. Each role takes one palette color or one shared role.
_Avoid_: Slot, token color

**Shared role**:
A purpose that more than one tool has, such as comment or active tab background. Roles in different tools that refer to the same shared role change together.
_Avoid_: Common role, global role

**Syntax role**:
One of the 9 shared roles that color code tokens: comment, constant, string, variable, keyword, primitive, type, number, and punctuation. Every editor's role record holds the same set of syntax roles.
_Avoid_: Token color, scope color

**ANSI color**:
One of the 16 numbered terminal colors (0 to 15) that terminal programs ask for by number.
_Avoid_: Terminal palette, color index

**Dim color**:
The faint form of one of the 8 normal ANSI colors (0 to 7), used for text that a terminal program marks as dim. A tool with no dim color fades the normal color.
_Avoid_: Faint color, muted color

**Placeholder**:
A deliberately wrong color given to a role that has no chosen palette color yet, so it is easy to see.
_Avoid_: Default, TODO color

**Source photo**:
A photo that palette colors were picked from.
_Avoid_: Colour source, reference image, sample

**Source pixel**:
A pixel in a source photo whose value is exactly a palette color.
_Avoid_: Sample point, pick

**Theme**:
The generated file that one tool reads to show Skogen.
_Avoid_: Color scheme, config
