import gleam/int
import gleam/json
import gleam/list
import gleam/string
import simplifile
import skogen/ansi
import skogen/credits.{type Credit}
import skogen/meta
import skogen/syntax
import skogen/types.{
  type Ansi, type GhosttyRoles, type KittyRoles, type VscodeRoles,
}

pub fn css(v: VscodeRoles, k: KittyRoles, a: Ansi) -> String {
  let lines =
    list.append(role_vars(v, k), ansi.pairs(a, css_var))
    |> list.map(fn(pair) { "  --" <> pair.0 <> ": " <> pair.1 <> ";" })
  ["/* " <> meta.generated_note <> " */", ":root {", ..lines]
  |> list.append(["}"])
  |> string.join("\n")
  <> "\n"
}

pub fn page(
  template: String,
  code_blocks: String,
  v: VscodeRoles,
  k: KittyRoles,
  g: GhosttyRoles,
  a: Ansi,
  photos: List(String),
) -> String {
  template
  |> string.replace(
    "<!DOCTYPE html>",
    "<!DOCTYPE html>\n<!-- " <> meta.generated_note <> " -->",
  )
  |> string.replace("<!-- swatches -->", swatches(syntax_roles(v)))
  |> string.replace("<!-- ui-swatches -->", swatches(ui_roles(v, k, g)))
  |> string.replace("<!-- ansi-swatches -->", ansi_swatches(a))
  |> string.replace("<!-- code-blocks -->", code_blocks)
  |> string.replace("<!-- source-photos -->", photo_tags(photos))
}

fn photo_tags(names: List(String)) -> String {
  names
  |> list.map(fn(name) {
    let img =
      "<img src=\"../docs/images/"
      <> name
      <> "\" alt=\"Source photo with the palette colors it holds marked\" loading=\"lazy\">"
    let caption = case credits.find(string.replace(name, ".webp", "")) {
      Ok(credit) -> [figcaption(credit)]
      Error(Nil) -> []
    }
    ["      <figure>", "        " <> img, ..caption]
    |> list.append(["      </figure>"])
    |> string.join("\n")
  })
  |> string.join("\n")
}

fn figcaption(credit: Credit) -> String {
  "        <figcaption>Photo by "
  <> link(credit.author_url, credit.author)
  <> " on "
  <> link(credit.photo_url, credit.site)
  <> "</figcaption>"
}

fn link(url: String, text: String) -> String {
  "<a href=\"" <> string.replace(url, "&", "&amp;") <> "\">" <> text <> "</a>"
}

pub fn samples_json() -> String {
  let dir = "demo/samples/"
  let assert Ok(names) = simplifile.read_directory(at: dir)
  names
  |> list.sort(string.compare)
  |> list.map(fn(name) {
    let assert Ok(lang) = list.last(string.split(name, "."))
    let assert Ok(code) = simplifile.read(dir <> name)
    json.object([#("lang", json.string(lang)), #("code", json.string(code))])
  })
  |> json.preprocessed_array
  |> json.to_string
}

fn css_var(slot: ansi.Slot) -> String {
  case ansi.is_bright(slot) {
    True -> "ansi-" <> slot.name <> "-bright"
    False -> "ansi-" <> slot.name
  }
}

fn slot_label(slot: ansi.Slot) -> String {
  case ansi.is_bright(slot) {
    True -> "Bright " <> string.capitalise(slot.name)
    False -> string.capitalise(slot.name)
  }
}

fn role_vars(v: VscodeRoles, k: KittyRoles) -> List(#(String, String)) {
  list.flatten([
    [#("bg", v.bg), #("fg", v.fg)],
    syntax.pairs(v.syntax),
    [
      #("selection-bg", k.selection_bg),
      #("selection-fg", k.selection_fg),
      #("cursor", k.cursor),
      #("cursor-text", k.cursor_text),
      #("url", k.url),
    ],
  ])
}

fn syntax_roles(r: VscodeRoles) -> List(#(String, String)) {
  let syntax_swatches =
    syntax.pairs(r.syntax)
    |> list.filter(fn(pair) { pair.0 != "punctuation" })
    |> list.map(fn(pair) { #(string.capitalise(pair.0), pair.1) })
  [#("Background", r.bg), #("Foreground", r.fg), ..syntax_swatches]
}

fn ui_roles(
  v: VscodeRoles,
  k: KittyRoles,
  g: GhosttyRoles,
) -> List(#(String, String)) {
  [
    #("Selection background", k.selection_bg),
    #("Selection foreground", k.selection_fg),
    #("Cursor", k.cursor),
    #("Cursor text", k.cursor_text),
    #("Cursor trail", k.cursor_trail),
    #("URL", k.url),
    #("Badge", v.badge),
    #("Bold", g.bold),
    #("Split divider", g.split_divider),
    #("Unfocused split fill", g.unfocused_split_fill),
    #("Search match background", g.search_match_bg),
    #("Search match foreground", g.search_match_fg),
    #("Search selected background", g.search_selected_bg),
    #("Search selected foreground", g.search_selected_fg),
    #("Titlebar background", g.titlebar_bg),
    #("Titlebar foreground", g.titlebar_fg),
    #("Border active", k.border_active),
    #("Border inactive", k.border_inactive),
    #("Border bell", k.border_bell),
    #("Visual bell", k.visual_bell),
    #("Tab active background", k.tab_active_bg),
    #("Tab active foreground", k.tab_active_fg),
    #("Tab inactive background", k.tab_inactive_bg),
    #("Tab inactive foreground", k.tab_inactive_fg),
    #("Tab bar background", k.tab_bar_bg),
    #("Tab bar margin", k.tab_bar_margin),
    #("Mark 1 background", k.mark1_bg),
    #("Mark 1 foreground", k.mark1_fg),
    #("Mark 2 background", k.mark2_bg),
    #("Mark 2 foreground", k.mark2_fg),
    #("Mark 3 background", k.mark3_bg),
    #("Mark 3 foreground", k.mark3_fg),
  ]
}

fn swatches(roles: List(#(String, String))) -> String {
  roles
  |> list.map(fn(swatch) {
    let #(label, hex) = swatch
    "      <div class=\"swatch\">\n"
    <> "        <div class=\"swatch-color\" style=\"background:"
    <> hex
    <> "\"></div>\n"
    <> "        <div class=\"swatch-info\"><span class=\"swatch-name\">"
    <> label
    <> "</span><span class=\"swatch-hex\">"
    <> hex
    <> "</span></div>\n"
    <> "      </div>"
  })
  |> string.join("\n")
}

fn ansi_swatches(a: Ansi) -> String {
  ansi.slots(a)
  |> list.map(fn(slot) {
    "      <div class=\"ansi-swatch\" style=\"background:var(--"
    <> css_var(slot)
    <> ");color:"
    <> text_on(slot.value)
    <> "\">"
    <> slot_label(slot)
    <> "<br>"
    <> slot.value
    <> "</div>"
  })
  |> string.join("\n")
}

fn text_on(hex: String) -> String {
  let channel = fn(start) {
    let assert Ok(value) = int.base_parse(string.slice(hex, start, 2), 16)
    value
  }
  case channel(1) * 299 + channel(3) * 587 + channel(5) * 114 < 128_000 {
    True -> "var(--fg)"
    False -> "var(--bg)"
  }
}
