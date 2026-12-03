import skogen/types.{Ansi, Roles}

pub const background = "#2a2a26"

pub const light_grey = "#d0d0d2"

pub const grey = "#a1a1a3"

pub const slate = "#515b62"

pub const dark_green = "#4e683e"

pub const green = "#7d9863"

pub const orange = "#d0883e"

pub const bright_orange = "#ff8445"

pub const cream = "#fff7d0"

pub const salmon = "#ff7a7a"

// random pick
pub const red = "#e25e3e"

// random pick
pub const bright_red = "#df7861"

pub const blue = "#176b87"

pub const bright_blue = "#72d8fd"

// random pick
pub const magenta = "#b0578d"

// TODO: CLANKER-COMMENT: Random pick.
pub const cyan = "#3f8a82"

// TODO: CLANKER-COMMENT: Random pick.
pub const bright_cyan = "#7cc4b8"

// unchanged from default
pub const bright_magenta = "#fd28ff"

// TODO: CLANKER-COMMENT: Kitty default value, not chosen for Skogen yet.
pub const black = "#000000"

// TODO: CLANKER-COMMENT: Kitty default value, not chosen for Skogen yet.
pub const bright_black = "#767676"

// TODO: CLANKER-COMMENT: Kitty default value, not chosen for Skogen yet.
pub const white = "#dddddd"

// TODO: CLANKER-COMMENT: Kitty default value, not chosen for Skogen yet.
pub const bright_white = "#ffffff"

pub const roles =
  Roles(
    bg: background,
    fg: light_grey,
    comment: slate,
    constant: grey,
    string: dark_green,
    variable: green,
    keyword: orange,
    primitive: bright_orange,
    type_: cream,
    number: salmon,
    punctuation: light_grey,
    selection_bg: cream,
    selection_fg: background,
    cursor: dark_green,
    cursor_text: light_grey,
    url: orange,
    badge: bright_orange,
  )

pub const ansi =
  Ansi(
    black: black,
    red: red,
    green: green,
    yellow: orange,
    blue: blue,
    magenta: magenta,
    cyan: cyan,
    white: white,
    bright_black: bright_black,
    bright_red: bright_red,
    bright_green: dark_green,
    bright_yellow: bright_orange,
    bright_blue: bright_blue,
    bright_magenta: bright_magenta,
    bright_cyan: bright_cyan,
    bright_white: bright_white,
  )
