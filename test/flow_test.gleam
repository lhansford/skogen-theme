import fixtures.{ansi}
import gleam/dict
import gleam/dynamic/decode
import gleam/int
import gleam/json
import gleam/list
import gleam/string
import skogen/flow

fn theme_text() -> String {
  json.to_string(flow.theme(fixtures.flow, ansi))
}

fn field(path: List(String), inner: decode.Decoder(a)) -> a {
  let assert Ok(value) =
    json.parse(from: theme_text(), using: decode.at(path, inner))
  value
}

const ui_keys = [
  "editor", "editor_cursor", "editor_cursor_primary", "editor_cursor_secondary",
  "editor_line_highlight", "editor_error", "editor_warning",
  "editor_information", "editor_hint", "editor_match", "editor_selection",
  "terminal_selection", "editor_whitespace", "editor_gutter",
  "editor_gutter_active", "editor_gutter_modified", "editor_gutter_added",
  "editor_gutter_deleted", "diff_editor_inserted_line",
  "diff_editor_removed_line", "diff_editor_inserted_text",
  "diff_editor_removed_text", "diff_editor_gutter_inserted_line",
  "diff_editor_gutter_removed_line", "editor_widget", "editor_widget_border",
  "statusbar", "statusbar_hover", "scrollbar", "scrollbar_hover",
  "scrollbar_active", "sidebar", "panel", "input", "input_border",
  "input_placeholder", "input_option_active", "input_option_hover", "tab_active",
  "tab_inactive", "tab_selected", "tab_unfocused_active",
  "tab_unfocused_inactive", "tab_bar",
]

const ansi_keys = [
  "ansi_black", "ansi_red", "ansi_green", "ansi_yellow", "ansi_blue",
  "ansi_magenta", "ansi_cyan", "ansi_white", "ansi_bright_black",
  "ansi_bright_red", "ansi_bright_green", "ansi_bright_yellow",
  "ansi_bright_blue", "ansi_bright_magenta", "ansi_bright_cyan",
  "ansi_bright_white",
]

pub fn theme_has_exactly_the_keys_flow_reads_test() {
  let keys =
    field([], decode.dict(decode.string, decode.dynamic))
    |> dict.keys
    |> list.sort(string.compare)
  let expected =
    list.flatten([
      ["name", "description", "type", "scope_type", "tokens", "ansi_palette"],
      ui_keys,
      ansi_keys,
    ])
    |> list.sort(string.compare)
  assert keys == expected
}

pub fn theme_name_matches_the_file_name_test() {
  assert field(["name"], decode.string) == "skogen"
}

pub fn theme_is_dark_and_uses_tree_sitter_scopes_test() {
  assert field(["type"], decode.string) == "dark"
  assert field(["scope_type"], decode.string) == "tree_sitter"
}

fn key_color(key: String, part: String) -> #(String, Int) {
  let decoder = {
    use color <- decode.field("color", decode.string)
    use alpha <- decode.optional_field("alpha", 255, decode.int)
    decode.success(#(color, alpha))
  }
  field([key, part], decoder)
}

fn key_parts(key: String) -> List(String) {
  field([key], decode.dict(decode.string, decode.dynamic))
  |> dict.keys
  |> list.sort(string.compare)
}

pub fn each_key_gets_its_role_colors_test() {
  assert key_color("editor", "fg") == #("#f00002", 255)
  assert key_color("editor", "bg") == #("#f00001", 255)
  assert key_color("editor_cursor", "fg") == #("#f00006", 255)
  assert key_color("editor_cursor", "bg") == #("#f00005", 255)
  assert key_color("tab_bar", "fg") == #("#f00003", 255)
  assert key_color("tab_bar", "bg") == #("#f00021", 255)
}

pub fn keys_with_the_same_purpose_share_roles_test() {
  assert key_color("editor_cursor_secondary", "bg") == #("#f00005", 255)
  assert key_color("terminal_selection", "fg") == #("#f0000a", 255)
  assert key_color("terminal_selection", "bg") == #("#f00009", 255)
}

pub fn a_key_writes_only_the_parts_it_uses_test() {
  assert key_parts("editor") == ["bg", "fg"]
  assert key_parts("editor_line_highlight") == ["bg"]
  assert key_parts("editor_whitespace") == ["fg"]
}

pub fn an_rrggbbaa_color_splits_into_color_and_alpha_test() {
  assert key_color("editor_match", "bg") == #("#f00008", 128)
}

fn tokens() -> List(#(String, #(String, String))) {
  let token = {
    use scope <- decode.field("scope", decode.string)
    use color <- decode.subfield(["style", "fg", "color"], decode.string)
    use fs <- decode.then(decode.optionally_at(
      ["style", "fs"],
      "",
      decode.string,
    ))
    decode.success(#(scope, #(color, fs)))
  }
  field(["tokens"], decode.list(token))
}

pub fn tokens_use_the_capture_map_test() {
  let found = tokens()
  assert list.key_find(found, "keyword") == Ok(#("#000007", ""))
  assert list.key_find(found, "string.escape") == Ok(#("#000004", ""))
  assert list.key_find(found, "type.builtin") == Ok(#("#000008", ""))
}

pub fn markup_tokens_use_the_names_flow_queries_emit_test() {
  let found = tokens()
  list.each(
    [
      "text.title", "markup.heading", "text.emphasis", "markup.italic",
      "text.reference", "markup.link.label", "text.uri", "markup.link.url",
      "text.literal", "markup.raw",
    ],
    fn(scope) {
      assert list.key_find(found, scope) == Ok(#("#000004", ""))
    },
  )
  list.each(["title", "emphasis", "link_text", "link_uri", "enum"], fn(scope) {
    assert list.key_find(found, scope) == Error(Nil)
  })
}

pub fn comment_tokens_are_italic_test() {
  assert list.key_find(tokens(), "comment") == Ok(#("#000003", "italic"))
}

pub fn theme_writes_the_16_ansi_colors_test() {
  assert field(["ansi_black", "color"], decode.string) == "#a00000"
  assert field(["ansi_white", "color"], decode.string) == "#a00007"
  assert field(["ansi_bright_black", "color"], decode.string) == "#a00008"
  assert field(["ansi_bright_white", "color"], decode.string) == "#a0000f"
}

pub fn ansi_palette_holds_the_16_ansi_colors_as_rgb_test() {
  let palette = field(["ansi_palette"], decode.list(decode.list(decode.int)))
  assert list.length(palette) == 16
  assert list.first(palette) == Ok([160, 0, 0])
  assert list.last(palette) == Ok([160, 0, 15])
}

pub fn theme_writes_no_dim_colors_test() {
  let text = theme_text()
  list.each(
    [
      "#a00010", "#a00011", "#a00012", "#a00013", "#a00014", "#a00015",
      "#a00016", "#a00017",
    ],
    fn(color) {
      assert !string.contains(text, color)
    },
  )
}

pub fn report_pairs_name_each_key_part_token_and_ansi_color_test() {
  let pairs = flow.report_pairs(fixtures.flow, ansi)
  assert list.contains(pairs, #("editor.fg", "#f00002"))
  assert list.contains(pairs, #("tab_bar.bg", "#f00021"))
  assert list.contains(pairs, #("tokens.keyword", "#000007"))
  assert list.contains(pairs, #("ansi_bright_white", "#a0000f"))
  assert !list.any(pairs, fn(pair) { pair.0 == "editor_line_highlight.fg" })
}

pub fn every_ui_role_fills_at_least_one_key_test() {
  let written =
    flow.report_pairs(fixtures.flow, ansi) |> list.map(fn(pair) { pair.1 })
  list.each(numbers(1, 0x24), fn(i) {
    let suffix = string.pad_start(string.lowercase(int.to_base16(i)), 2, "0")
    let color = case i {
      8 -> "#f0000880"
      _ -> "#f000" <> suffix
    }
    assert list.contains(written, color)
  })
}

fn numbers(from: Int, to: Int) -> List(Int) {
  case from > to {
    True -> []
    False -> [from, ..numbers(from + 1, to)]
  }
}
