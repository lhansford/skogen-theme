import skogen/colors.{
  background, black, blue, bright_blue, bright_cyan, bright_green,
  bright_magenta, bright_orange, bright_red, bright_white, cream, cyan,
  dark_green, dark_grey, green, grey, light_grey, magenta, orange, placeholder,
  red, slate, white,
}
import skogen/types.{
  Ansi, GhosttyRoles, KittyRoles, Player, Status, Syntax, VscodeRoles, ZedRoles,
}

pub const bg = background

pub const fg = light_grey

pub const comment = slate

pub const constant = grey

pub const string = dark_green

pub const variable = green

pub const keyword = orange

pub const primitive = bright_orange

pub const type_ = cream

pub const number = bright_red

pub const punctuation = light_grey

pub const selection_bg = cream

pub const selection_fg = background

pub const cursor = dark_green

pub const cursor_text = light_grey

pub const titlebar_bg = placeholder

pub const tab_bar_bg = placeholder

pub const tab_active_bg = placeholder

pub const tab_inactive_bg = placeholder

pub const search_match_bg = placeholder

pub const dim_alpha = "99"

const unset_status = Status(placeholder, placeholder, placeholder)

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

pub const zed =
  ZedRoles(
    bg: bg,
    fg: fg,
    syntax: syntax,
    surface_bg: placeholder,
    elevated_surface_bg: placeholder,
    titlebar_bg: titlebar_bg,
    titlebar_inactive_bg: placeholder,
    tab_bar_bg: tab_bar_bg,
    tab_active_bg: tab_active_bg,
    tab_inactive_bg: tab_inactive_bg,
    border: placeholder,
    border_focused: placeholder,
    border_variant: placeholder,
    border_selected: placeholder,
    border_disabled: placeholder,
    border_transparent: placeholder,
    text_muted: placeholder,
    text_placeholder: placeholder,
    text_disabled: placeholder,
    text_accent: placeholder,
    icon: placeholder,
    element_bg: placeholder,
    ghost_element_bg: placeholder,
    element_hover: placeholder,
    element_active: placeholder,
    element_selected: placeholder,
    element_disabled: placeholder,
    drop_target_bg: placeholder,
    active_line_bg: placeholder,
    highlighted_line_bg: placeholder,
    subheader_bg: placeholder,
    line_number: placeholder,
    active_line_number: placeholder,
    invisible: placeholder,
    wrap_guide: placeholder,
    active_wrap_guide: placeholder,
    indent_guide: placeholder,
    indent_guide_active: placeholder,
    bracket_highlight_bg: placeholder,
    read_highlight_bg: placeholder,
    write_highlight_bg: placeholder,
    search_match_bg: search_match_bg,
    scrollbar_thumb_bg: placeholder,
    scrollbar_thumb_hover_bg: placeholder,
    scrollbar_thumb_border: placeholder,
    scrollbar_track_bg: placeholder,
    scrollbar_track_border: placeholder,
    terminal_bright_fg: placeholder,
    terminal_dim_fg: fg
    <> dim_alpha,
    error: unset_status,
    warning: unset_status,
    info: unset_status,
    hint: unset_status,
    success: unset_status,
    created: unset_status,
    deleted: unset_status,
    modified: unset_status,
    conflict: unset_status,
    ignored: unset_status,
    renamed: unset_status,
    hidden: unset_status,
    predictive: unset_status,
    unreachable: unset_status,
    player: Player(
      cursor: cursor,
      background: placeholder,
      selection: cream
      <> "3d",
    ),
    accent: placeholder,
  )

pub const vscode =
  VscodeRoles(bg: bg, fg: fg, syntax: syntax, badge: bright_orange)

pub const gram = zed

pub const zed_format = [#("Zed", zed), #("Gram", gram)]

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
    tab_active_bg: tab_active_bg,
    tab_active_fg: placeholder,
    tab_inactive_bg: tab_inactive_bg,
    tab_inactive_fg: placeholder,
    tab_bar_bg: tab_bar_bg,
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
    search_match_bg: search_match_bg,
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
    bright_black: dark_grey,
    bright_red: bright_red,
    bright_green: bright_green,
    bright_yellow: bright_orange,
    bright_blue: bright_blue,
    bright_magenta: bright_magenta,
    bright_cyan: bright_cyan,
    bright_white: bright_white,
    dim_black: black
    <> dim_alpha,
    dim_red: red
    <> dim_alpha,
    dim_green: green
    <> dim_alpha,
    dim_yellow: orange
    <> dim_alpha,
    dim_blue: blue
    <> dim_alpha,
    dim_magenta: magenta
    <> dim_alpha,
    dim_cyan: cyan
    <> dim_alpha,
    dim_white: white
    <> dim_alpha,
  )
