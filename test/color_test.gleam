import gleam/float
import gleam/list
import skogen/color.{Deuteranopia, Typical}

fn parse(hex: String) -> color.Rgb {
  let assert Ok(c) = color.parse(hex)
  c
}

fn close(a: Float, b: Float) -> Bool {
  float.loosely_equals(a, b, tolerating: 0.005)
}

pub fn black_on_white_is_21_to_1_test() {
  assert close(color.contrast_ratio(parse("#000000"), parse("#ffffff")), 21.0)
}

pub fn contrast_ratio_is_symmetric_test() {
  let a = parse("#767676")
  let b = parse("#ffffff")
  assert close(color.contrast_ratio(a, b), 4.54)
  assert color.contrast_ratio(a, b) == color.contrast_ratio(b, a)
}

pub fn parse_refuses_bad_hex_test() {
  list.each(["#12345", "123456", "#12345g", "#1234567"], fn(hex) {
    assert color.parse(hex) == Error(Nil)
  })
}

pub fn parse_refuses_a_color_with_alpha_test() {
  assert color.parse("#ffffff80") == Error(Nil)
}

pub fn layers_blend_alpha_over_the_layer_below_test() {
  assert color.layers(["#000000", "#ffffff80"]) == color.layers(["#808080"])
}

pub fn layers_need_an_opaque_bottom_test() {
  assert color.layers(["#ffffff80", "#000000"]) == Error(Nil)
}

pub fn typical_vision_changes_nothing_test() {
  let c = parse("#d1883d")
  assert color.simulate(c, Typical) == c
}

pub fn difference_of_a_color_with_itself_is_zero_test() {
  let c = parse("#7d9862")
  list.each(color.visions, fn(vision) {
    assert color.difference(c, c, vision) == 0.0
  })
}

pub fn black_and_white_differ_by_one_test() {
  assert close(
    color.difference(parse("#000000"), parse("#ffffff"), Typical),
    1.0,
  )
}

pub fn deuteranopia_brings_red_and_green_closer_test() {
  let red = parse("#ff0000")
  let green = parse("#00ff00")
  assert color.difference(red, green, Deuteranopia)
    <. color.difference(red, green, Typical) /. 2.0
}

pub fn oklch_of_white_is_full_lightness_and_no_chroma_test() {
  let #(l, c, _) = color.oklch(parse("#ffffff"))
  assert close(l, 1.0)
  assert close(c, 0.0)
}

pub fn oklch_of_red_matches_known_values_test() {
  let #(l, c, h) = color.oklch(parse("#ff0000"))
  assert close(l, 0.628)
  assert close(c, 0.258)
  assert float.loosely_equals(h, 29.23, tolerating: 0.1)
}
