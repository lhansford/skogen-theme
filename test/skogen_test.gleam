import fixtures.{ansi, syntax}
import gleam/dict.{type Dict}
import gleam/dynamic/decode
import gleam/json
import gleam/list
import gleam/string
import gleeunit
import skogen
import skogen/captures
import skogen/flow
import skogen/palette
import skogen/types.{type VscodeRoles, GhosttyRoles, KittyRoles, VscodeRoles}
import skogen/zed

pub fn main() -> Nil {
  gleeunit.main()
}

const vscode_roles =
  VscodeRoles(bg: "#000001", fg: "#000002", syntax:, badge: "#000011")

fn is_hex_color(color: String) -> Bool {
  case string.pop_grapheme(color) {
    Ok(#("#", digits)) ->
      list.contains([6, 8], string.length(digits))
      && list.all(string.to_graphemes(digits), string.contains(
        "0123456789abcdef",
        _,
      ))
    _ -> False
  }
}

pub fn every_palette_color_a_tool_gets_is_hex_test() {
  let ghostty_values =
    string.split(skogen.ghostty(palette.ghostty, palette.ansi), "\n")
    |> list.filter_map(fn(line) {
      case string.split(line, " = ") {
        ["palette", value] -> string.split_once(value, "=") |> result_second
        [_, value] -> Ok(value)
        _ -> Error(Nil)
      }
    })
  let colors =
    list.flatten([
      kitty_pairs(skogen.kitty(palette.kitty, palette.ansi))
        |> list.map(fn(pair) { pair.1 }),
      ghostty_values,
      dict.values(vscode_colors(palette.vscode)),
      vscode_scope_colors(palette.vscode) |> list.map(fn(pair) { pair.1 }),
      list.flat_map(palette.zed_format, fn(tool) {
        zed.style_pairs(tool.1, palette.ansi)
        |> list.map(fn(pair) { pair.1 })
      }),
      flow.report_pairs(palette.flow, palette.ansi)
        |> list.map(fn(pair) { pair.1 }),
      captures.colors(palette.syntax)
        |> list.map(fn(pair) { { pair.1 }.color }),
    ])
  assert colors != []
  list.each(colors, fn(color) {
    assert is_hex_color(color)
  })
}

fn result_second(split: Result(#(String, String), Nil)) -> Result(String, Nil) {
  case split {
    Ok(#(_, value)) -> Ok(value)
    Error(Nil) -> Error(Nil)
  }
}

const kitty_roles =
  KittyRoles(
    bg: "#000001",
    fg: "#000002",
    selection_bg: "#00000c",
    selection_fg: "#00000d",
    cursor: "#00000e",
    cursor_text: "#00000f",
    url: "#000010",
    titlebar_bg: "#000019",
    border_active: "#00001b",
    border_inactive: "#00001c",
    border_bell: "#00001d",
    tab_active_bg: "#00001e",
    tab_active_fg: "#00001f",
    tab_inactive_bg: "#000020",
    tab_inactive_fg: "#000021",
    tab_bar_bg: "#000022",
    tab_bar_margin: "#000023",
    mark1_bg: "#000024",
    mark1_fg: "#000025",
    mark2_bg: "#000026",
    mark2_fg: "#000027",
    mark3_bg: "#000028",
    mark3_fg: "#000029",
    visual_bell: "#00002a",
    cursor_trail: "#00002b",
  )

const ghostty_roles =
  GhosttyRoles(
    bg: "#000001",
    fg: "#000002",
    selection_bg: "#00000c",
    selection_fg: "#00000d",
    cursor: "#00000e",
    cursor_text: "#00000f",
    bold: "#000012",
    split_divider: "#000013",
    unfocused_split_fill: "#000014",
    search_match_bg: "#000015",
    search_match_fg: "#000016",
    search_selected_bg: "#000017",
    search_selected_fg: "#000018",
    titlebar_bg: "#000019",
    titlebar_fg: "#00001a",
  )

fn kitty_pairs(text: String) -> List(#(String, String)) {
  text
  |> string.split("\n")
  |> list.filter_map(fn(line) {
    case string.starts_with(line, "#") {
      True -> Error(Nil)
      False ->
        case string.split(line, " ") |> list.filter(fn(word) { word != "" }) {
          [key, value] -> Ok(#(key, value))
          _ -> Error(Nil)
        }
    }
  })
}

pub fn kitty_writes_each_setting_test() {
  let pairs = kitty_pairs(skogen.kitty(kitty_roles, ansi))
  let expected = [
    #("foreground", "#000002"),
    #("background", "#000001"),
    #("selection_foreground", "#00000d"),
    #("selection_background", "#00000c"),
    #("cursor", "#00000e"),
    #("cursor_text_color", "#00000f"),
    #("url_color", "#000010"),
    #("cursor_trail_color", "#00002b"),
    #("visual_bell_color", "#00002a"),
    #("active_border_color", "#00001b"),
    #("inactive_border_color", "#00001c"),
    #("bell_border_color", "#00001d"),
    #("wayland_titlebar_color", "#000019"),
    #("macos_titlebar_color", "#000019"),
    #("active_tab_foreground", "#00001f"),
    #("active_tab_background", "#00001e"),
    #("inactive_tab_foreground", "#000021"),
    #("inactive_tab_background", "#000020"),
    #("tab_bar_background", "#000022"),
    #("tab_bar_margin_color", "#000023"),
    #("mark1_foreground", "#000025"),
    #("mark1_background", "#000024"),
    #("mark2_foreground", "#000027"),
    #("mark2_background", "#000026"),
    #("mark3_foreground", "#000029"),
    #("mark3_background", "#000028"),
  ]
  list.each(expected, fn(pair) {
    assert list.contains(pairs, pair)
  })
}

pub fn kitty_writes_ansi_colors_in_order_test() {
  let pairs = kitty_pairs(skogen.kitty(kitty_roles, ansi))
  let expected = [
    #("color0", "#a00000"),
    #("color1", "#a00001"),
    #("color2", "#a00002"),
    #("color3", "#a00003"),
    #("color4", "#a00004"),
    #("color5", "#a00005"),
    #("color6", "#a00006"),
    #("color7", "#a00007"),
    #("color8", "#a00008"),
    #("color9", "#a00009"),
    #("color10", "#a0000a"),
    #("color11", "#a0000b"),
    #("color12", "#a0000c"),
    #("color13", "#a0000d"),
    #("color14", "#a0000e"),
    #("color15", "#a0000f"),
  ]
  list.each(expected, fn(pair) {
    assert list.contains(pairs, pair)
  })
}

const dim_colors = [
  "#a00010", "#a00011", "#a00012", "#a00013", "#a00014", "#a00015", "#a00016",
  "#a00017",
]

pub fn kitty_and_ghostty_write_no_dim_colors_test() {
  let outputs = [
    skogen.kitty(kitty_roles, ansi),
    skogen.ghostty(ghostty_roles, ansi),
  ]
  list.each(outputs, fn(output) {
    list.each(dim_colors, fn(color) {
      assert !string.contains(output, color)
    })
  })
}

fn vscode_colors(r: VscodeRoles) -> Dict(String, String) {
  let decoder = decode.at(["colors"], decode.dict(decode.string, decode.string))
  let assert Ok(colors) =
    json.parse(from: json.to_string(skogen.vscode_theme(r)), using: decoder)
  colors
}

fn vscode_scope_colors(r: VscodeRoles) -> List(#(String, String)) {
  let rule = {
    use scopes <- decode.field("scope", decode.list(decode.string))
    use color <- decode.subfield(["settings", "foreground"], decode.string)
    decode.success(list.map(scopes, fn(scope) { #(scope, color) }))
  }
  let decoder = decode.at(["tokenColors"], decode.list(rule))
  let assert Ok(rules) =
    json.parse(from: json.to_string(skogen.vscode_theme(r)), using: decoder)
  list.flatten(rules)
}

pub fn vscode_writes_each_ui_color_test() {
  assert vscode_colors(vscode_roles)
    == dict.from_list([
      #("editor.background", "#000001"),
      #("editor.foreground", "#000002"),
      #("activityBarBadge.background", "#000011"),
      #("sideBarTitle.foreground", "#000002"),
    ])
}

pub fn vscode_gives_each_token_rule_its_role_color_test() {
  let pairs = vscode_scope_colors(vscode_roles)
  let expected = [
    #("comment", "#000003"),
    #("constant", "#000004"),
    #("string.quoted", "#000005"),
    #("constant.numeric", "#00000a"),
    #("punctuation", "#00000b"),
    #("keyword.control", "#000007"),
    #("variable", "#000006"),
    #("entity.name.type", "#000009"),
    #("support.type.primitive", "#000008"),
  ]
  list.each(expected, fn(pair) {
    assert list.contains(pairs, pair)
  })
}

pub fn ghostty_writes_each_setting_test() {
  let lines = string.split(skogen.ghostty(ghostty_roles, ansi), "\n")
  let expected = [
    "background = #000001",
    "foreground = #000002",
    "selection-background = #00000c",
    "selection-foreground = #00000d",
    "cursor-color = #00000e",
    "cursor-text = #00000f",
    "bold-color = #000012",
    "split-divider-color = #000013",
    "unfocused-split-fill = #000014",
    "search-background = #000015",
    "search-foreground = #000016",
    "search-selected-background = #000017",
    "search-selected-foreground = #000018",
    "window-titlebar-background = #000019",
    "window-titlebar-foreground = #00001a",
  ]
  list.each(expected, fn(line) {
    assert list.contains(lines, line)
  })
}

pub fn ghostty_writes_ansi_palette_test() {
  let lines = string.split(skogen.ghostty(ghostty_roles, ansi), "\n")
  let expected = [
    "palette = 0=#a00000",
    "palette = 1=#a00001",
    "palette = 2=#a00002",
    "palette = 3=#a00003",
    "palette = 4=#a00004",
    "palette = 5=#a00005",
    "palette = 6=#a00006",
    "palette = 7=#a00007",
    "palette = 8=#a00008",
    "palette = 9=#a00009",
    "palette = 10=#a0000a",
    "palette = 11=#a0000b",
    "palette = 12=#a0000c",
    "palette = 13=#a0000d",
    "palette = 14=#a0000e",
    "palette = 15=#a0000f",
  ]
  list.each(expected, fn(line) {
    assert list.contains(lines, line)
  })
}
