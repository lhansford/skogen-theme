import fixtures.{ansi}
import gleam/dict.{type Dict}
import gleam/dynamic/decode
import gleam/int
import gleam/json
import gleam/list
import gleam/string
import simplifile
import skogen/palette
import skogen/zed

const roles = fixtures.zed

fn theme_text() -> String {
  json.to_string(zed.theme(roles, ansi))
}

fn first_theme(field: String, inner: decode.Decoder(a)) -> a {
  let decoder = decode.at(["themes"], decode.list(decode.at([field], inner)))
  let assert Ok([value]) = json.parse(from: theme_text(), using: decoder)
  value
}

fn style_colors() -> Dict(String, String) {
  dict.from_list(zed.style_pairs(roles, ansi))
}

fn schema_style_keys() -> List(String) {
  let assert Ok(schema) = simplifile.read("schemas/zed-theme-v0.2.0.json")
  let properties =
    decode.at(
      ["definitions", "ThemeStyleContent", "properties"],
      decode.dict(decode.string, decode.dynamic),
    )
  let assert Ok(keys) = json.parse(from: schema, using: properties)
  dict.keys(keys)
}

pub fn every_style_key_is_in_the_zed_schema_test() {
  let known = schema_style_keys()
  list.each(palette.zed_format, fn(tool) {
    let #(_, roles) = tool
    let keys = [
      "syntax",
      "players",
      "accents",
      ..list.map(zed.style_pairs(roles, palette.ansi), fn(pair) { pair.0 })
    ]
    list.each(keys, fn(key) {
      assert list.contains(known, key)
    })
  })
}

pub fn theme_writes_each_style_pair_test() {
  list.each(zed.style_pairs(roles, ansi), fn(pair) {
    assert first_theme("style", decode.at([pair.0], decode.string)) == pair.1
  })
}

fn syntax_style(capture: String) -> #(String, String) {
  let decoder = {
    use color <- decode.field("color", decode.string)
    use font_style <- decode.optional_field("font_style", "", decode.string)
    decode.success(#(color, font_style))
  }
  first_theme("style", decode.at(["syntax", capture], decoder))
}

pub fn theme_family_has_one_dark_theme_named_skogen_test() {
  let family = {
    use name <- decode.field("name", decode.string)
    use author <- decode.field("author", decode.string)
    decode.success(#(name, author))
  }
  let assert Ok(#("Skogen", "Luke Hansford")) =
    json.parse(from: theme_text(), using: family)
  assert first_theme("name", decode.string) == "Skogen"
  assert first_theme("appearance", decode.string) == "dark"
}

pub fn background_and_foreground_go_to_each_surface_test() {
  let colors = style_colors()
  let expected = [
    #("background", "#000001"),
    #("editor.background", "#000001"),
    #("terminal.background", "#000001"),
    #("text", "#000002"),
    #("editor.foreground", "#000002"),
    #("terminal.foreground", "#000002"),
  ]
  list.each(expected, fn(pair) {
    assert dict.get(colors, pair.0) == Ok(pair.1)
  })
}

pub fn terminal_gets_the_16_ansi_colors_test() {
  let colors = style_colors()
  let expected = [
    #("terminal.ansi.black", "#a00000"),
    #("terminal.ansi.red", "#a00001"),
    #("terminal.ansi.green", "#a00002"),
    #("terminal.ansi.yellow", "#a00003"),
    #("terminal.ansi.blue", "#a00004"),
    #("terminal.ansi.magenta", "#a00005"),
    #("terminal.ansi.cyan", "#a00006"),
    #("terminal.ansi.white", "#a00007"),
    #("terminal.ansi.bright_black", "#a00008"),
    #("terminal.ansi.bright_red", "#a00009"),
    #("terminal.ansi.bright_green", "#a0000a"),
    #("terminal.ansi.bright_yellow", "#a0000b"),
    #("terminal.ansi.bright_blue", "#a0000c"),
    #("terminal.ansi.bright_magenta", "#a0000d"),
    #("terminal.ansi.bright_cyan", "#a0000e"),
    #("terminal.ansi.bright_white", "#a0000f"),
  ]
  list.each(expected, fn(pair) {
    assert dict.get(colors, pair.0) == Ok(pair.1)
  })
}

pub fn terminal_gets_the_8_dim_colors_test() {
  let colors = style_colors()
  let expected = [
    #("terminal.ansi.dim_black", "#a00010"),
    #("terminal.ansi.dim_red", "#a00011"),
    #("terminal.ansi.dim_green", "#a00012"),
    #("terminal.ansi.dim_yellow", "#a00013"),
    #("terminal.ansi.dim_blue", "#a00014"),
    #("terminal.ansi.dim_magenta", "#a00015"),
    #("terminal.ansi.dim_cyan", "#a00016"),
    #("terminal.ansi.dim_white", "#a00017"),
  ]
  list.each(expected, fn(pair) {
    assert dict.get(colors, pair.0) == Ok(pair.1)
  })
}

pub fn syntax_uses_the_capture_map_test() {
  assert syntax_style("keyword") == #("#000007", "")
  assert syntax_style("string.escape") == #("#000004", "")
  assert syntax_style("type.builtin") == #("#000008", "")
}

pub fn comments_are_italic_test() {
  assert syntax_style("comment") == #("#000003", "italic")
}

pub fn ui_keys_get_their_role_colors_test() {
  let colors = style_colors()
  let expected = [
    #("editor.gutter.background", "#000001"),
    #("terminal.ansi.background", "#000001"),
    #("surface.background", "#b00001"),
    #("panel.background", "#b00001"),
    #("status_bar.background", "#b00001"),
    #("toolbar.background", "#b00001"),
    #("elevated_surface.background", "#b00002"),
    #("title_bar.background", "#b00003"),
    #("title_bar.inactive_background", "#b00004"),
    #("tab_bar.background", "#b00005"),
    #("tab.active_background", "#b00006"),
    #("tab.inactive_background", "#b00007"),
    #("border", "#b00008"),
    #("pane_group.border", "#b00008"),
    #("border.focused", "#b00009"),
    #("pane.focused_border", "#b00009"),
    #("panel.focused_border", "#b00009"),
    #("border.transparent", "#b0000d"),
    #("icon.muted", "#b0000e"),
    #("icon.placeholder", "#b0000f"),
    #("text.disabled", "#b00010"),
    #("link_text.hover", "#b00011"),
    #("icon", "#b00012"),
    #("ghost_element.background", "#b00014"),
    #("element.hover", "#b00015"),
    #("ghost_element.hover", "#b00015"),
    #("ghost_element.disabled", "#b00018"),
    #("drop_target.background", "#b00019"),
    #("editor.active_line.background", "#b0001a"),
    #("editor.line_number", "#b0001d"),
    #("editor.active_line_number", "#b0001e"),
    #("editor.invisible", "#b0001f"),
    #("editor.active_wrap_guide", "#b00021"),
    #("panel.indent_guide", "#b00022"),
    #("panel.indent_guide_hover", "#b00023"),
    #("editor.document_highlight.write_background", "#b00026"),
    #("search.match_background", "#b00027"),
    #("scrollbar.thumb.hover_background", "#b00029"),
    #("scrollbar.track.border", "#b0002c"),
    #("terminal.bright_foreground", "#b0002d"),
    #("terminal.dim_foreground", "#b0002e"),
  ]
  list.each(expected, fn(pair) {
    assert dict.get(colors, pair.0) == Ok(pair.1)
  })
}

pub fn each_status_gets_color_background_and_border_test() {
  let colors = style_colors()
  let expected = [
    #("error", "#c00101"),
    #("error.background", "#c00102"),
    #("error.border", "#c00103"),
    #("modified.background", "#c00802"),
    #("unreachable.border", "#c00e03"),
  ]
  list.each(expected, fn(pair) {
    assert dict.get(colors, pair.0) == Ok(pair.1)
  })
}

pub fn theme_writes_one_player_and_one_accent_test() {
  let player = {
    use cursor <- decode.field("cursor", decode.string)
    use background <- decode.field("background", decode.string)
    use selection <- decode.field("selection", decode.string)
    decode.success(#(cursor, background, selection))
  }
  assert first_theme("style", decode.at(["players"], decode.list(player)))
    == [#("#d00001", "#d00002", "#d00003")]
  assert first_theme(
      "style",
      decode.at(["accents"], decode.list(decode.string)),
    )
    == ["#b0002f"]
}

pub fn every_status_writes_its_three_colors_test() {
  let colors = style_colors()
  assert list.length(zed.statuses(roles)) == 14
  list.each(zed.statuses(roles), fn(pair) {
    let #(name, status) = pair
    assert dict.get(colors, name) == Ok(status.color)
    assert dict.get(colors, name <> ".background") == Ok(status.background)
    assert dict.get(colors, name <> ".border") == Ok(status.border)
  })
}

pub fn every_ui_role_fills_at_least_one_key_test() {
  let written = dict.values(style_colors())
  numbers(1, 0x2e)
  |> list.each(fn(i) {
    let color =
      "#b000" <> string.pad_start(string.lowercase(int.to_base16(i)), 2, "0")
    assert list.contains(written, color)
  })
}

pub fn report_pairs_cover_players_accent_and_syntax_test() {
  let pairs = zed.report_pairs(roles, ansi)
  assert list.contains(pairs, #("players.selection", "#d00003"))
  assert list.contains(pairs, #("accents", "#b0002f"))
  assert list.contains(pairs, #("syntax.keyword", "#000007"))
}

fn numbers(from: Int, to: Int) -> List(Int) {
  case from > to {
    True -> []
    False -> [from, ..numbers(from + 1, to)]
  }
}
