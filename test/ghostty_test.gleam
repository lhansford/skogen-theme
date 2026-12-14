import fixtures.{ansi, dim_colors}
import gleam/list
import gleam/string
import skogen/ghostty
import skogen/meta

const roles = fixtures.ghostty

pub fn pairs_list_each_setting_test() {
  let pairs = ghostty.report_pairs(roles, ansi)
  let expected = [
    #("background", "#000001"),
    #("foreground", "#000002"),
    #("selection-background", "#00000c"),
    #("selection-foreground", "#00000d"),
    #("cursor-color", "#00000e"),
    #("cursor-text", "#00000f"),
    #("bold-color", "#000012"),
    #("split-divider-color", "#000013"),
    #("unfocused-split-fill", "#000014"),
    #("search-background", "#000015"),
    #("search-foreground", "#000016"),
    #("search-selected-background", "#000017"),
    #("search-selected-foreground", "#000018"),
    #("window-titlebar-background", "#000019"),
    #("window-titlebar-foreground", "#00001a"),
  ]
  list.each(expected, fn(pair) {
    assert list.contains(pairs, pair)
  })
}

pub fn pairs_list_ansi_palette_test() {
  let pairs = ghostty.report_pairs(roles, ansi)
  let expected = [
    #("palette 0", "#a00000"),
    #("palette 1", "#a00001"),
    #("palette 2", "#a00002"),
    #("palette 3", "#a00003"),
    #("palette 4", "#a00004"),
    #("palette 5", "#a00005"),
    #("palette 6", "#a00006"),
    #("palette 7", "#a00007"),
    #("palette 8", "#a00008"),
    #("palette 9", "#a00009"),
    #("palette 10", "#a0000a"),
    #("palette 11", "#a0000b"),
    #("palette 12", "#a0000c"),
    #("palette 13", "#a0000d"),
    #("palette 14", "#a0000e"),
    #("palette 15", "#a0000f"),
  ]
  list.each(expected, fn(pair) {
    assert list.contains(pairs, pair)
  })
}

pub fn theme_writes_no_dim_colors_test() {
  let theme = ghostty.theme(roles, ansi)
  list.each(dim_colors, fn(color) {
    assert !string.contains(theme, color)
  })
}

pub fn theme_writes_settings_and_palette_lines_test() {
  let lines = string.split(ghostty.theme(roles, ansi), "\n")
  assert list.first(lines) == Ok("# " <> meta.generated_note)
  assert list.contains(lines, "background = #000001")
  assert list.contains(lines, "palette = 3=#a00003")
  assert list.contains(lines, "palette = 15=#a0000f")
}
