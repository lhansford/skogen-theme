import skogen/harmony.{
  ChromaPeak, CloseHues, ClosestTemplate, FarFromMedian, HighChroma, HueGaps,
  Lch, LightnessRange, SurfaceLadder, SurfaceStep,
}

fn lch(name: String, l: Float, c: Float, h: Float) -> harmony.Lch {
  Lch(name:, hex: "#000000", l:, c:, h:)
}

pub fn colors_skip_placeholders_and_translucent_colors_test() {
  let assert [Lch(name: "white", ..)] =
    harmony.colors([
      #("white", "#ffffff"),
      #("unset", "#ff00ff"),
      #("tint", "#ffffff3d"),
    ])
}

pub fn lightness_flags_colors_far_from_the_median_test() {
  let dark = lch("dark", 0.5, 0.1, 0.0)
  let mid = lch("mid", 0.6, 0.1, 0.0)
  let light = lch("light", 0.9, 0.1, 0.0)
  assert harmony.lightness([light, dark, mid])
    == [LightnessRange(dark, light, 0.6), FarFromMedian(light, 0.6)]
}

pub fn lightness_median_of_an_even_count_is_the_mean_of_the_middle_two_test() {
  let a = lch("a", 0.4, 0.1, 0.0)
  let b = lch("b", 0.6, 0.1, 0.0)
  assert harmony.lightness([a, b]) == [LightnessRange(a, b, 0.5)]
}

pub fn chroma_flags_colors_above_the_limit_test() {
  let calm = lch("calm", 0.5, 0.1, 0.0)
  let vivid = lch("vivid", 0.5, 0.2, 0.0)
  assert harmony.chroma([calm, vivid]) == [ChromaPeak(vivid), HighChroma(vivid)]
}

pub fn hues_wrap_at_360_and_skip_grays_test() {
  let red = lch("red", 0.5, 0.1, 350.0)
  let orange = lch("orange", 0.5, 0.1, 5.0)
  let gray = lch("gray", 0.5, 0.01, 180.0)
  assert harmony.hues([red, orange, gray])
    == [HueGaps([#(orange, red, 345.0), #(red, orange, 15.0)])]
}

pub fn hues_flag_close_pairs_test() {
  let a = lch("a", 0.5, 0.1, 358.0)
  let b = lch("b", 0.5, 0.1, 2.0)
  let assert [HueGaps(_), CloseHues(a: found_a, b: found_b, gap:)] =
    harmony.hues([a, b])
  assert [found_a.name, found_b.name] == ["b", "a"]
  assert gap <. 4.001 && gap >. 3.999
}

pub fn ladder_flags_steps_that_are_too_small_or_go_down_test() {
  let bg = lch("bg", 0.2, 0.0, 0.0)
  let panel = lch("panel", 0.21, 0.0, 0.0)
  let raised = lch("raised", 0.3, 0.0, 0.0)
  let selection = lch("selection", 0.25, 0.0, 0.0)
  assert harmony.ladder([bg, panel, raised, selection])
    == [
      SurfaceLadder([bg, panel, raised, selection]),
      SurfaceStep(bg, panel),
      SurfaceStep(raised, selection),
    ]
}

pub fn template_finds_a_single_narrow_sector_test() {
  let assert [ClosestTemplate(name: "i", distance: 0.0, ..)] =
    harmony.template([lch("a", 0.5, 0.1, 95.0), lch("b", 0.5, 0.1, 105.0)])
}

pub fn template_finds_complementary_hues_test() {
  let assert [ClosestTemplate(name: "I", distance: 0.0, ..)] =
    harmony.template([lch("a", 0.5, 0.1, 10.0), lch("b", 0.5, 0.1, 190.0)])
}

pub fn template_skips_a_palette_of_grays_test() {
  assert harmony.template([lch("gray", 0.5, 0.0, 0.0)]) == []
}
