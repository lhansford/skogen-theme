import skogen/types.{Ansi, Syntax}

pub const syntax =
  Syntax(
    comment: "#000003",
    constant: "#000004",
    string: "#000005",
    variable: "#000006",
    keyword: "#000007",
    primitive: "#000008",
    type_: "#000009",
    number: "#00000a",
    punctuation: "#00000b",
  )

pub const ansi =
  Ansi(
    black: "#a00000",
    red: "#a00001",
    green: "#a00002",
    yellow: "#a00003",
    blue: "#a00004",
    magenta: "#a00005",
    cyan: "#a00006",
    white: "#a00007",
    bright_black: "#a00008",
    bright_red: "#a00009",
    bright_green: "#a0000a",
    bright_yellow: "#a0000b",
    bright_blue: "#a0000c",
    bright_magenta: "#a0000d",
    bright_cyan: "#a0000e",
    bright_white: "#a0000f",
  )
