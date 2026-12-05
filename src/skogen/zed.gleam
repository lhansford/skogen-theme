import gleam/json.{type Json}
import gleam/list
import skogen/ansi
import skogen/captures
import skogen/types.{type Ansi, type ZedRoles}

pub fn style_pairs(r: ZedRoles, a: Ansi) -> List(#(String, String)) {
  let terminal =
    ansi.pairs(a, fn(slot) {
      case ansi.is_bright(slot) {
        True -> "terminal.ansi.bright_" <> slot.name
        False -> "terminal.ansi." <> slot.name
      }
    })
  list.append(
    [
      #("background", r.bg),
      #("editor.background", r.bg),
      #("terminal.background", r.bg),
      #("text", r.fg),
      #("editor.foreground", r.fg),
      #("terminal.foreground", r.fg),
    ],
    terminal,
  )
}

pub fn theme(r: ZedRoles, a: Ansi) -> Json {
  let style =
    style_pairs(r, a)
    |> list.map(fn(pair) { #(pair.0, json.string(pair.1)) })
    |> list.append([#("syntax", syntax(r))])
  json.object([
    #("$schema", json.string("https://zed.dev/schema/themes/v0.2.0.json")),
    #("name", json.string("Skogen")),
    #("author", json.string("Luke Hansford")),
    #(
      "themes",
      json.preprocessed_array([
        json.object([
          #("name", json.string("Skogen")),
          #("appearance", json.string("dark")),
          #("style", json.object(style)),
        ]),
      ]),
    ),
  ])
}

fn syntax(r: ZedRoles) -> Json {
  captures.colors(r.syntax)
  |> list.map(fn(pair) {
    let #(capture, highlight) = pair
    let font_style = case highlight.italic {
      True -> [#("font_style", json.string("italic"))]
      False -> []
    }
    #(
      capture,
      json.object([#("color", json.string(highlight.color)), ..font_style]),
    )
  })
  |> json.object
}
