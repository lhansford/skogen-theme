import fixtures.{ansi, syntax}
import gleam/dict.{type Dict}
import gleam/dynamic/decode
import gleam/json
import gleam/list
import simplifile
import skogen/palette
import skogen/types.{ZedRoles}
import skogen/zed

const roles = ZedRoles(bg: "#000001", fg: "#000002", syntax:)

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
  let keys = [
    "syntax",
    ..list.map(zed.style_pairs(palette.zed, palette.ansi), fn(pair) { pair.0 })
  ]
  list.each(keys, fn(key) {
    assert list.contains(known, key)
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

pub fn syntax_uses_the_capture_map_test() {
  assert syntax_style("keyword") == #("#000007", "")
  assert syntax_style("string.escape") == #("#000004", "")
  assert syntax_style("type.builtin") == #("#000008", "")
}

pub fn comments_are_italic_test() {
  assert syntax_style("comment") == #("#000003", "italic")
}
