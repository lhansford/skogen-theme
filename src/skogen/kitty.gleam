import gleam/int
import gleam/list
import gleam/string
import skogen/ansi
import skogen/legibility
import skogen/meta
import skogen/types.{type Ansi, type KittyRoles}

pub fn report_pairs(r: KittyRoles, a: Ansi) -> List(#(String, String)) {
  list.append(settings(r), ansi_colors(a))
}

pub fn theme(r: KittyRoles, a: Ansi) -> String {
  let lines =
    list.map(report_pairs(r, a), fn(pair) {
      string.pad_end(pair.0, to: 32, with: " ") <> pair.1
    })
  [
    "# vim:ft=kitty",
    "# " <> meta.generated_note,
    "",
    "## name: " <> meta.name,
    "## author: " <> meta.author,
    "",
    ..lines
  ]
  |> string.join("\n")
  <> "\n"
}

fn settings(r: KittyRoles) -> List(#(String, String)) {
  [
    #("foreground", r.fg),
    #("background", r.bg),
    #("selection_foreground", r.selection_fg),
    #("selection_background", r.selection_bg),
    #("cursor", r.cursor),
    #("cursor_text_color", r.cursor_text),
    #("url_color", r.url),
    #("cursor_trail_color", r.cursor_trail),
    #("visual_bell_color", r.visual_bell),
    #("active_border_color", r.border_active),
    #("inactive_border_color", r.border_inactive),
    #("bell_border_color", r.border_bell),
    #("wayland_titlebar_color", r.titlebar_bg),
    #("macos_titlebar_color", r.titlebar_bg),
    #("active_tab_foreground", r.tab_active_fg),
    #("active_tab_background", r.tab_active_bg),
    #("inactive_tab_foreground", r.tab_inactive_fg),
    #("inactive_tab_background", r.tab_inactive_bg),
    #("tab_bar_background", r.tab_bar_bg),
    #("tab_bar_margin_color", r.tab_bar_margin),
    #("mark1_foreground", r.mark1_fg),
    #("mark1_background", r.mark1_bg),
    #("mark2_foreground", r.mark2_fg),
    #("mark2_background", r.mark2_bg),
    #("mark3_foreground", r.mark3_fg),
    #("mark3_background", r.mark3_bg),
  ]
}

pub fn checks(a: Ansi) -> legibility.Checks {
  legibility.Checks(
    canvas: "background",
    contrasts: list.flatten([
      legibility.on(
        ["foreground", "url_color"],
        "background",
        legibility.text_contrast,
      ),
      legibility.ansi_contrasts(a, ansi_key, "background"),
      legibility.on(["cursor"], "background", legibility.ui_contrast),
      legibility.text_pairs([
        #("selection_foreground", "selection_background"),
        #("cursor_text_color", "cursor"),
        #("active_tab_foreground", "active_tab_background"),
        #("inactive_tab_foreground", "inactive_tab_background"),
        #("mark1_foreground", "mark1_background"),
        #("mark2_foreground", "mark2_background"),
        #("mark3_foreground", "mark3_background"),
      ]),
    ]),
    groups: legibility.ansi_groups(a, ansi_key),
  )
}

fn ansi_colors(a: Ansi) -> List(#(String, String)) {
  ansi.pairs(a, ansi_key)
}

fn ansi_key(slot: ansi.Slot) -> String {
  "color" <> int.to_string(slot.index)
}
