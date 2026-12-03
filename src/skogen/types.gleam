pub type Roles {
  Roles(
    bg: String,
    fg: String,
    comment: String,
    constant: String,
    string: String,
    variable: String,
    keyword: String,
    primitive: String,
    type_: String,
    number: String,
    punctuation: String,
    selection_bg: String,
    selection_fg: String,
    cursor: String,
    cursor_text: String,
    url: String,
    badge: String,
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
