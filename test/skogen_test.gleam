import gleam/list
import gleam/string
import gleeunit
import skogen/ghostty
import skogen/kitty
import skogen/palette
import skogen/vscode
import skogen/zed

pub fn main() -> Nil {
  gleeunit.main()
}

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
  let colors =
    list.flatten([
      kitty.report_pairs(palette.kitty, palette.ansi)
        |> list.map(fn(pair) { pair.1 }),
      ghostty.report_pairs(palette.ghostty, palette.ansi)
        |> list.map(fn(pair) { pair.1 }),
      vscode.report_pairs(palette.vscode) |> list.map(fn(pair) { pair.1 }),
      list.flat_map(palette.zed_format, fn(tool) {
        zed.report_pairs(tool.1, palette.ansi) |> list.map(fn(pair) { pair.1 })
      }),
    ])
  assert colors != []
  list.each(colors, fn(color) {
    assert is_hex_color(color)
  })
}
