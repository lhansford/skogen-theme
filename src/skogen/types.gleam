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

pub type Status {
  Status(color: String, background: String, border: String)
}

pub type Player {
  Player(cursor: String, background: String, selection: String)
}

pub type ZedRoles {
  ZedRoles(
    bg: String,
    fg: String,
    syntax: Syntax,
    surface_bg: String,
    elevated_surface_bg: String,
    titlebar_bg: String,
    titlebar_inactive_bg: String,
    tab_bar_bg: String,
    tab_active_bg: String,
    tab_inactive_bg: String,
    border: String,
    border_focused: String,
    border_variant: String,
    border_selected: String,
    border_disabled: String,
    border_transparent: String,
    text_muted: String,
    text_placeholder: String,
    text_disabled: String,
    text_accent: String,
    icon: String,
    element_bg: String,
    ghost_element_bg: String,
    element_hover: String,
    element_active: String,
    element_selected: String,
    element_disabled: String,
    drop_target_bg: String,
    active_line_bg: String,
    highlighted_line_bg: String,
    subheader_bg: String,
    line_number: String,
    active_line_number: String,
    invisible: String,
    wrap_guide: String,
    active_wrap_guide: String,
    indent_guide: String,
    indent_guide_active: String,
    bracket_highlight_bg: String,
    read_highlight_bg: String,
    write_highlight_bg: String,
    search_match_bg: String,
    scrollbar_thumb_bg: String,
    scrollbar_thumb_hover_bg: String,
    scrollbar_thumb_border: String,
    scrollbar_track_bg: String,
    scrollbar_track_border: String,
    terminal_bright_fg: String,
    terminal_dim_fg: String,
    error: Status,
    warning: Status,
    info: Status,
    hint: Status,
    success: Status,
    created: Status,
    deleted: Status,
    modified: Status,
    conflict: Status,
    ignored: Status,
    renamed: Status,
    hidden: Status,
    predictive: Status,
    unreachable: Status,
    player: Player,
    accent: String,
  )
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

pub type FlowRoles {
  FlowRoles(
    syntax: Syntax,
    bg: String,
    fg: String,
    text_muted: String,
    border: String,
    cursor: String,
    cursor_text: String,
    active_line_bg: String,
    search_match_bg: String,
    selection_bg: String,
    selection_fg: String,
    invisible: String,
    error: String,
    warning: String,
    info: String,
    hint: String,
    line_number: String,
    active_line_number: String,
    created: String,
    modified: String,
    deleted: String,
    diff_inserted_bg: String,
    diff_removed_bg: String,
    diff_inserted_text_bg: String,
    diff_removed_text_bg: String,
    surface_bg: String,
    elevated_surface_bg: String,
    element_hover: String,
    element_active: String,
    scrollbar_thumb_bg: String,
    scrollbar_thumb_hover_bg: String,
    scrollbar_track_bg: String,
    input_bg: String,
    tab_bar_bg: String,
    tab_active_bg: String,
    tab_inactive_bg: String,
    tab_selected_bg: String,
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
    dim_black: String,
    dim_red: String,
    dim_green: String,
    dim_yellow: String,
    dim_blue: String,
    dim_magenta: String,
    dim_cyan: String,
    dim_white: String,
  )
}
