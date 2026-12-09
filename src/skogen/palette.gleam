import skogen/types.{
  Ansi, FlowRoles, GhosttyRoles, KittyRoles, Player, Status, Syntax, VscodeRoles,
  ZedRoles,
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

pub const tab_bar_bg = placeholder

pub const tab_active_bg = placeholder

pub const tab_inactive_bg = placeholder

pub const search_match_bg = placeholder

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
    terminal_dim_fg: placeholder,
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

pub const flow =
  FlowRoles(
    syntax: syntax,
    bg: bg,
    fg: fg,
    text_muted: placeholder,
    border: placeholder,
    cursor: cursor,
    cursor_text: cursor_text,
    active_line_bg: placeholder,
    search_match_bg: search_match_bg,
    selection_bg: selection_bg,
    selection_fg: selection_fg,
    invisible: placeholder,
    error: placeholder,
    warning: placeholder,
    info: placeholder,
    hint: placeholder,
    line_number: placeholder,
    active_line_number: placeholder,
    created: placeholder,
    modified: placeholder,
    deleted: placeholder,
    diff_inserted_bg: placeholder,
    diff_removed_bg: placeholder,
    diff_inserted_text_bg: placeholder,
    diff_removed_text_bg: placeholder,
    surface_bg: placeholder,
    elevated_surface_bg: placeholder,
    element_hover: placeholder,
    element_active: placeholder,
    scrollbar_thumb_bg: placeholder,
    scrollbar_thumb_hover_bg: placeholder,
    scrollbar_track_bg: placeholder,
    input_bg: placeholder,
    tab_bar_bg: tab_bar_bg,
    tab_active_bg: tab_active_bg,
    tab_inactive_bg: tab_inactive_bg,
    tab_selected_bg: placeholder,
  )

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
    bright_black: bright_black,
    bright_red: bright_red,
    bright_green: dark_green,
    bright_yellow: bright_orange,
    bright_blue: bright_blue,
    bright_magenta: bright_magenta,
    bright_cyan: bright_cyan,
    bright_white: bright_white,
    dim_black: placeholder,
    dim_red: placeholder,
    dim_green: placeholder,
    dim_yellow: placeholder,
    dim_blue: placeholder,
    dim_magenta: placeholder,
    dim_cyan: placeholder,
    dim_white: placeholder,
  )
