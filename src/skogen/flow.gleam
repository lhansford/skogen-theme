import gleam/int
import gleam/json.{type Json}
import gleam/list
import gleam/string
import skogen/ansi
import skogen/captures
import skogen/hex
import skogen/types.{type Ansi, type FlowRoles}

pub fn keys(r: FlowRoles) -> List(#(String, List(#(String, String)))) {
  let both = fn(fg, bg) { [#("fg", fg), #("bg", bg)] }
  let fg_only = fn(fg) { [#("fg", fg)] }
  let bg_only = fn(bg) { [#("bg", bg)] }
  let cursor = both(r.cursor_text, r.cursor)
  let selection = both(r.selection_fg, r.selection_bg)
  let scrollbar_hover = both(r.scrollbar_thumb_hover_bg, r.scrollbar_track_bg)
  [
    #("editor", both(r.fg, r.bg)),
    #("editor_cursor", cursor),
    #("editor_cursor_primary", cursor),
    #("editor_cursor_secondary", cursor),
    #("editor_line_highlight", bg_only(r.active_line_bg)),
    #("editor_error", fg_only(r.error)),
    #("editor_warning", fg_only(r.warning)),
    #("editor_information", fg_only(r.info)),
    #("editor_hint", fg_only(r.hint)),
    #("editor_match", bg_only(r.search_match_bg)),
    #("editor_selection", selection),
    #("terminal_selection", selection),
    #("editor_whitespace", fg_only(r.invisible)),
    #("editor_gutter", both(r.line_number, r.bg)),
    #("editor_gutter_active", both(r.active_line_number, r.active_line_bg)),
    #("editor_gutter_modified", fg_only(r.modified)),
    #("editor_gutter_added", fg_only(r.created)),
    #("editor_gutter_deleted", fg_only(r.deleted)),
    #("diff_editor_inserted_line", bg_only(r.diff_inserted_bg)),
    #("diff_editor_removed_line", bg_only(r.diff_removed_bg)),
    #("diff_editor_inserted_text", bg_only(r.diff_inserted_text_bg)),
    #("diff_editor_removed_text", bg_only(r.diff_removed_text_bg)),
    #("diff_editor_gutter_inserted_line", bg_only(r.diff_inserted_bg)),
    #("diff_editor_gutter_removed_line", bg_only(r.diff_removed_bg)),
    #("editor_widget", both(r.fg, r.elevated_surface_bg)),
    #("editor_widget_border", both(r.border, r.elevated_surface_bg)),
    #("statusbar", both(r.fg, r.surface_bg)),
    #("statusbar_hover", both(r.fg, r.element_hover)),
    #("scrollbar", both(r.scrollbar_thumb_bg, r.scrollbar_track_bg)),
    #("scrollbar_hover", scrollbar_hover),
    #("scrollbar_active", scrollbar_hover),
    #("sidebar", both(r.fg, r.surface_bg)),
    #("panel", both(r.fg, r.surface_bg)),
    #("input", both(r.fg, r.input_bg)),
    #("input_border", both(r.border, r.input_bg)),
    #("input_placeholder", both(r.text_muted, r.input_bg)),
    #("input_option_active", both(r.fg, r.element_active)),
    #("input_option_hover", both(r.fg, r.element_hover)),
    #("tab_active", both(r.fg, r.tab_active_bg)),
    #("tab_inactive", both(r.text_muted, r.tab_inactive_bg)),
    #("tab_selected", both(r.fg, r.tab_selected_bg)),
    #("tab_unfocused_active", both(r.text_muted, r.tab_active_bg)),
    #("tab_unfocused_inactive", both(r.text_muted, r.tab_inactive_bg)),
    #("tab_bar", both(r.text_muted, r.tab_bar_bg)),
  ]
}

pub fn ansi_pairs(a: Ansi) -> List(#(String, String)) {
  ansi.pairs(a, fn(slot) {
    case ansi.is_bright(slot) {
      True -> "ansi_bright_" <> slot.name
      False -> "ansi_" <> slot.name
    }
  })
}

pub fn theme(r: FlowRoles, a: Ansi) -> Json {
  json.object(
    list.flatten([
      [
        #("name", json.string("skogen")),
        #("description", json.string("Skogen, a dark theme")),
        #("type", json.string("dark")),
        #("scope_type", json.string("tree_sitter")),
      ],
      list.map(keys(r), fn(key) { #(key.0, style(key.1)) }),
      list.map(ansi_pairs(a), fn(pair) { #(pair.0, color(pair.1)) }),
      [
        #("ansi_palette", json.preprocessed_array(ansi_palette(a))),
        #("tokens", json.preprocessed_array(tokens(r))),
      ],
    ]),
  )
}

fn style(parts: List(#(String, String))) -> Json {
  json.object(list.map(parts, fn(part) { #(part.0, color(part.1)) }))
}

fn color(hex: String) -> Json {
  let rgb = string.slice(hex, 0, 7)
  case int.base_parse(string.drop_start(hex, 7), 16) {
    Ok(alpha) ->
      json.object([#("color", json.string(rgb)), #("alpha", json.int(alpha))])
    Error(Nil) -> json.object([#("color", json.string(rgb))])
  }
}

fn tokens(r: FlowRoles) -> List(Json) {
  list.map(captures.flow_colors(r.syntax), fn(capture) {
    let #(scope, highlight) = capture
    let font_style = case highlight.italic {
      True -> [#("fs", json.string("italic"))]
      False -> []
    }
    json.object([
      #("scope", json.string(scope)),
      #("style", json.object([#("fg", color(highlight.color)), ..font_style])),
    ])
  })
}

fn ansi_palette(a: Ansi) -> List(Json) {
  list.map(ansi.slots(a), fn(slot) {
    let #(red, green, blue) = hex.channels(slot.value)
    json.array([red, green, blue], json.int)
  })
}

pub fn report_pairs(r: FlowRoles, a: Ansi) -> List(#(String, String)) {
  list.flatten([
    list.flat_map(keys(r), fn(key) {
      list.map(key.1, fn(part) { #(key.0 <> "." <> part.0, part.1) })
    }),
    list.map(captures.flow_colors(r.syntax), fn(capture) {
      #("tokens." <> capture.0, { capture.1 }.color)
    }),
    ansi_pairs(a),
  ])
}
