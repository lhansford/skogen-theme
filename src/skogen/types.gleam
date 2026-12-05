pub type VscodeRoles {
  VscodeRoles(bg: String, fg: String, syntax: Syntax, badge: String)
}

pub type Highlight {
  Highlight(color: String, italic: Bool)
}

pub type Syntax {
  Syntax(
    comment: String,
    constant: String,
    string: String,
    variable: String,
    keyword: String,
    primitive: String,
    type_: String,
    number: String,
    punctuation: String,
  )
}

pub type ZedRoles {
  ZedRoles(bg: String, fg: String, syntax: Syntax)
}

pub type KittyRoles {
  KittyRoles(
    bg: String,
    fg: String,
    selection_bg: String,
    selection_fg: String,
    cursor: String,
    cursor_text: String,
    url: String,
    titlebar_bg: String,
    border_active: String,
    border_inactive: String,
    border_bell: String,
    tab_active_bg: String,
    tab_active_fg: String,
    tab_inactive_bg: String,
    tab_inactive_fg: String,
    tab_bar_bg: String,
    tab_bar_margin: String,
    mark1_bg: String,
    mark1_fg: String,
    mark2_bg: String,
    mark2_fg: String,
    mark3_bg: String,
    mark3_fg: String,
    visual_bell: String,
    cursor_trail: String,
  )
}

pub type GhosttyRoles {
  GhosttyRoles(
    bg: String,
    fg: String,
    selection_bg: String,
    selection_fg: String,
    cursor: String,
    cursor_text: String,
    bold: String,
    split_divider: String,
    unfocused_split_fill: String,
    search_match_bg: String,
    search_match_fg: String,
    search_selected_bg: String,
    search_selected_fg: String,
    titlebar_bg: String,
    titlebar_fg: String,
  )
}

pub type Ansi {
  Ansi(
    black: String,
    red: String,
    green: String,
    yellow: String,
    blue: String,
    magenta: String,
    cyan: String,
    white: String,
    bright_black: String,
    bright_red: String,
    bright_green: String,
    bright_yellow: String,
    bright_blue: String,
    bright_magenta: String,
    bright_cyan: String,
    bright_white: String,
  )
}
