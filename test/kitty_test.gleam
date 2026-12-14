import fixtures.{ansi, dim_colors}
import gleam/list
import gleam/string
import skogen/kitty
import skogen/meta

const roles = fixtures.kitty

pub fn pairs_list_each_setting_test() {
  let pairs = kitty.report_pairs(roles, ansi)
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

pub fn pairs_list_ansi_colors_in_order_test() {
  let pairs = kitty.report_pairs(roles, ansi)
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

pub fn theme_writes_no_dim_colors_test() {
  let theme = kitty.theme(roles, ansi)
  list.each(dim_colors, fn(color) {
    assert !string.contains(theme, color)
  })
}

pub fn theme_starts_with_the_kitty_header_test() {
  let lines = string.split(kitty.theme(roles, ansi), "\n")
  assert list.take(lines, 5)
    == [
      "# vim:ft=kitty",
      "# " <> meta.generated_note,
      "",
      "## name: Skogen",
      "## author: Luke Hansford",
    ]
}

pub fn theme_pads_each_key_to_32_columns_test() {
  let lines = string.split(kitty.theme(roles, ansi), "\n")
  assert list.contains(lines, "foreground                      #000002")
  assert list.contains(lines, "color3                          #a00003")
}
