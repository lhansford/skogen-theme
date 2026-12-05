import skogen/types.{
  Ansi, GhosttyRoles, KittyRoles, Syntax, VscodeRoles, ZedRoles,
}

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

// TODO: CLANKER-COMMENT: Deliberately wrong color for roles that have no chosen palette color yet.
pub const placeholder = "#ff00ff"

pub const bg = background

pub const fg = light_grey

pub const comment = slate

pub const constant = grey

pub const string = dark_green

pub const variable = green

pub const keyword = orange

pub const primitive = bright_orange

pub const type_ = cream

pub const number = salmon

pub const punctuation = light_grey

pub const selection_bg = cream

pub const selection_fg = background

pub const cursor = dark_green

pub const cursor_text = light_grey

pub const titlebar_bg = placeholder

pub const syntax =
  Syntax(
    comment: comment,
    constant: constant,
    string: string,
    variable: variable,
    keyword: keyword,
    primitive: primitive,
    type_: type_,
    number: number,
    punctuation: punctuation,
  )

pub const zed = ZedRoles(bg: bg, fg: fg, syntax: syntax)

pub const vscode =
  VscodeRoles(bg: bg, fg: fg, syntax: syntax, badge: bright_orange)

pub const kitty =
  KittyRoles(
    bg: bg,
    fg: fg,
    selection_bg: selection_bg,
    selection_fg: selection_fg,
    cursor: cursor,
    cursor_text: cursor_text,
    url: orange,
    titlebar_bg: titlebar_bg,
    border_active: placeholder,
    border_inactive: placeholder,
    border_bell: placeholder,
    tab_active_bg: placeholder,
    tab_active_fg: placeholder,
    tab_inactive_bg: placeholder,
    tab_inactive_fg: placeholder,
    tab_bar_bg: placeholder,
    tab_bar_margin: placeholder,
    mark1_bg: placeholder,
    mark1_fg: placeholder,
    mark2_bg: placeholder,
    mark2_fg: placeholder,
    mark3_bg: placeholder,
    mark3_fg: placeholder,
    visual_bell: placeholder,
    cursor_trail: placeholder,
  )

pub const ghostty =
  GhosttyRoles(
    bg: bg,
    fg: fg,
    selection_bg: selection_bg,
    selection_fg: selection_fg,
    cursor: cursor,
    cursor_text: cursor_text,
    bold: placeholder,
    split_divider: placeholder,
    unfocused_split_fill: placeholder,
    search_match_bg: placeholder,
    search_match_fg: placeholder,
    search_selected_bg: placeholder,
    search_selected_fg: placeholder,
    titlebar_bg: titlebar_bg,
    titlebar_fg: placeholder,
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
