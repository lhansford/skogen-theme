import gleam/json.{type Json}
import gleam/list
import skogen/ansi
import skogen/captures
import skogen/legibility
import skogen/meta
import skogen/pairs
import skogen/types.{type Ansi, type Status, type ZedRoles}

pub fn style_pairs(r: ZedRoles, a: Ansi) -> List(#(String, String)) {
  let terminal = ansi.pairs(a, terminal_key)
  let dim = pairs.prefixed(ansi.dims(a), "terminal.ansi.dim_")
  list.flatten([
    [
      #("background", r.bg),
      #("editor.background", r.bg),
      #("editor.gutter.background", r.bg),
      #("terminal.background", r.bg),
      #("terminal.ansi.background", r.bg),
      #("text", r.fg),
      #("editor.foreground", r.fg),
      #("terminal.foreground", r.fg),
      #("surface.background", r.surface_bg),
      #("panel.background", r.surface_bg),
      #("status_bar.background", r.surface_bg),
      #("toolbar.background", r.surface_bg),
      #("elevated_surface.background", r.elevated_surface_bg),
      #("title_bar.background", r.titlebar_bg),
      #("title_bar.inactive_background", r.titlebar_inactive_bg),
      #("tab_bar.background", r.tab_bar_bg),
      #("tab.active_background", r.tab_active_bg),
      #("tab.inactive_background", r.tab_inactive_bg),
      #("border", r.border),
      #("pane_group.border", r.border),
      #("border.focused", r.border_focused),
      #("pane.focused_border", r.border_focused),
      #("panel.focused_border", r.border_focused),
      #("border.variant", r.border_variant),
      #("border.selected", r.border_selected),
      #("border.disabled", r.border_disabled),
      #("border.transparent", r.border_transparent),
      #("text.muted", r.text_muted),
      #("icon.muted", r.text_muted),
      #("text.placeholder", r.text_placeholder),
      #("icon.placeholder", r.text_placeholder),
      #("text.disabled", r.text_disabled),
      #("icon.disabled", r.text_disabled),
      #("text.accent", r.text_accent),
      #("icon.accent", r.text_accent),
      #("link_text.hover", r.text_accent),
      #("icon", r.icon),
      #("element.background", r.element_bg),
      #("ghost_element.background", r.ghost_element_bg),
      #("element.hover", r.element_hover),
      #("ghost_element.hover", r.element_hover),
      #("element.active", r.element_active),
      #("ghost_element.active", r.element_active),
      #("element.selected", r.element_selected),
      #("ghost_element.selected", r.element_selected),
      #("element.disabled", r.element_disabled),
      #("ghost_element.disabled", r.element_disabled),
      #("drop_target.background", r.drop_target_bg),
      #("editor.active_line.background", r.active_line_bg),
      #("editor.highlighted_line.background", r.highlighted_line_bg),
      #("editor.subheader.background", r.subheader_bg),
      #("editor.line_number", r.line_number),
      #("editor.active_line_number", r.active_line_number),
      #("editor.invisible", r.invisible),
      #("editor.wrap_guide", r.wrap_guide),
      #("editor.active_wrap_guide", r.active_wrap_guide),
      #("editor.indent_guide", r.indent_guide),
      #("panel.indent_guide", r.indent_guide),
      #("editor.indent_guide_active", r.indent_guide_active),
      #("panel.indent_guide_active", r.indent_guide_active),
      #("panel.indent_guide_hover", r.indent_guide_active),
      #("editor.document_highlight.bracket_background", r.bracket_highlight_bg),
      #("editor.document_highlight.read_background", r.read_highlight_bg),
      #("editor.document_highlight.write_background", r.write_highlight_bg),
      #("search.match_background", r.search_match_bg),
      #("scrollbar.thumb.background", r.scrollbar_thumb_bg),
      #("scrollbar.thumb.hover_background", r.scrollbar_thumb_hover_bg),
      #("scrollbar.thumb.border", r.scrollbar_thumb_border),
      #("scrollbar.track.background", r.scrollbar_track_bg),
      #("scrollbar.track.border", r.scrollbar_track_border),
      #("terminal.bright_foreground", r.terminal_bright_fg),
      #("terminal.dim_foreground", r.terminal_dim_fg),
    ],
    terminal,
    dim,
    list.flat_map(statuses(r), fn(pair) {
      let #(name, s) = pair
      [
        #(name, s.color),
        #(name <> ".background", s.background),
        #(name <> ".border", s.border),
      ]
    }),
  ])
}

fn terminal_key(slot: ansi.Slot) -> String {
  case ansi.is_bright(slot) {
    True -> "terminal.ansi.bright_" <> slot.name
    False -> "terminal.ansi." <> slot.name
  }
}

pub fn checks(r: ZedRoles, a: Ansi) -> legibility.Checks {
  let diagnostics = ["error", "warning", "info", "hint", "success"]
  let git = ["created", "deleted", "modified", "conflict", "renamed"]
  let text = [
    "editor.foreground",
    "text.muted",
    "text.placeholder",
    "text.accent",
    "editor.line_number",
    "editor.active_line_number",
    ..legibility.keys_with_prefix(report_pairs(r, a), "syntax.")
  ]
  legibility.Checks(
    canvas: "editor.background",
    contrasts: list.flatten([
      legibility.on(text, "editor.background", legibility.text_contrast),
      legibility.on(
        ["editor.foreground"],
        "players.selection",
        legibility.text_contrast,
      ),
      legibility.on(
        ["players.cursor", ..list.append(diagnostics, git)],
        "editor.background",
        legibility.ui_contrast,
      ),
      legibility.ansi_contrasts(a, terminal_key, "terminal.background"),
    ]),
    groups: [
      legibility.Group("syntax", [
        "syntax.comment", "syntax.constant", "syntax.string", "syntax.variable",
        "syntax.keyword", "syntax.type.builtin", "syntax.type", "syntax.number",
        "syntax.punctuation",
      ]),
      legibility.Group("diagnostics", diagnostics),
      legibility.Group("git", git),
      ..legibility.ansi_groups(a, terminal_key)
    ],
  )
}

pub fn statuses(r: ZedRoles) -> List(#(String, Status)) {
  [
    #("error", r.error),
    #("warning", r.warning),
    #("info", r.info),
    #("hint", r.hint),
    #("success", r.success),
    #("created", r.created),
    #("deleted", r.deleted),
    #("modified", r.modified),
    #("conflict", r.conflict),
    #("ignored", r.ignored),
    #("renamed", r.renamed),
    #("hidden", r.hidden),
    #("predictive", r.predictive),
    #("unreachable", r.unreachable),
  ]
}

fn player_pairs(r: ZedRoles) -> List(#(String, String)) {
  [
    #("cursor", r.player.cursor),
    #("background", r.player.background),
    #("selection", r.player.selection),
  ]
}

pub fn report_pairs(r: ZedRoles, a: Ansi) -> List(#(String, String)) {
  list.flatten([
    style_pairs(r, a),
    pairs.prefixed(player_pairs(r), "players."),
    [#("accents", r.accent)],
    captures.colors(r.syntax)
      |> list.map(fn(pair) { #(pair.0, { pair.1 }.color) })
      |> pairs.prefixed("syntax."),
  ])
}

pub fn theme(r: ZedRoles, a: Ansi) -> Json {
  let player =
    player_pairs(r)
    |> list.map(fn(pair) { #(pair.0, json.string(pair.1)) })
    |> json.object
  let style =
    style_pairs(r, a)
    |> list.map(fn(pair) { #(pair.0, json.string(pair.1)) })
    |> list.append([
      #("players", json.preprocessed_array([player])),
      #("accents", json.array([r.accent], json.string)),
      #("syntax", syntax(r)),
    ])
  json.object([
    #("$schema", json.string("https://zed.dev/schema/themes/v0.2.0.json")),
    #("name", json.string(meta.name)),
    #("author", json.string(meta.author)),
    #(
      "themes",
      json.preprocessed_array([
        json.object([
          #("name", json.string(meta.name)),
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
