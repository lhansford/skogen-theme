import gleam/int
import gleam/list
import gleam/string
import skogen/ansi
import skogen/legibility
import skogen/meta
import skogen/types.{type Ansi, type GhosttyRoles}

pub fn report_pairs(r: GhosttyRoles, a: Ansi) -> List(#(String, String)) {
  list.append(settings(r), ansi_pairs(a))
}

pub fn theme(r: GhosttyRoles, a: Ansi) -> String {
  let settings = list.map(settings(r), fn(pair) { pair.0 <> " = " <> pair.1 })
  let palette =
    list.map(ansi.slots(a), fn(slot) {
      "palette = " <> int.to_string(slot.index) <> "=" <> slot.value
    })
  ["# " <> meta.generated_note, "", ..list.append(settings, palette)]
  |> string.join("\n")
  <> "\n"
}

fn settings(r: GhosttyRoles) -> List(#(String, String)) {
  [
    #("background", r.bg),
    #("foreground", r.fg),
    #("selection-background", r.selection_bg),
    #("selection-foreground", r.selection_fg),
    #("cursor-color", r.cursor),
    #("cursor-text", r.cursor_text),
    #("bold-color", r.bold),
    #("split-divider-color", r.split_divider),
    #("unfocused-split-fill", r.unfocused_split_fill),
    #("search-background", r.search_match_bg),
    #("search-foreground", r.search_match_fg),
    #("search-selected-background", r.search_selected_bg),
    #("search-selected-foreground", r.search_selected_fg),
    #("window-titlebar-background", r.titlebar_bg),
    #("window-titlebar-foreground", r.titlebar_fg),
  ]
}

pub fn checks(a: Ansi) -> legibility.Checks {
  legibility.Checks(
    canvas: "background",
    contrasts: list.flatten([
      legibility.on(
        ["foreground", "bold-color"],
        "background",
        legibility.text_contrast,
      ),
      legibility.ansi_contrasts(a, ansi_key, "background"),
      legibility.on(["cursor-color"], "background", legibility.ui_contrast),
      legibility.text_pairs([
        #("selection-foreground", "selection-background"),
        #("cursor-text", "cursor-color"),
        #("search-foreground", "search-background"),
        #("search-selected-foreground", "search-selected-background"),
        #("window-titlebar-foreground", "window-titlebar-background"),
      ]),
    ]),
    groups: legibility.ansi_groups(a, ansi_key),
  )
}

fn ansi_pairs(a: Ansi) -> List(#(String, String)) {
  ansi.pairs(a, ansi_key)
}

fn ansi_key(slot: ansi.Slot) -> String {
  "palette " <> int.to_string(slot.index)
}
