import gleam/float
import gleam/int
import gleam/list
import gleam/result
import gleam/string

pub type Rgb {
  Rgb(r: Float, g: Float, b: Float)
}

pub type Vision {
  Typical
  Protanopia
  Deuteranopia
  Tritanopia
}

pub const visions = [Typical, Protanopia, Deuteranopia, Tritanopia]

type Encoded {
  Encoded(r: Float, g: Float, b: Float, alpha: Float)
}

pub fn parse(hex: String) -> Result(Rgb, Nil) {
  layers([hex])
}

pub fn layers(stack: List(String)) -> Result(Rgb, Nil) {
  use colors <- result.try(list.try_map(stack, encoded))
  case colors {
    [bottom, ..rest] if bottom.alpha == 1.0 ->
      Ok(list.fold(rest, bottom, blend) |> linear)
    _ -> Error(Nil)
  }
}

pub fn contrast_ratio(a: Rgb, b: Rgb) -> Float {
  let la = luminance(a) +. 0.05
  let lb = luminance(b) +. 0.05
  float.max(la, lb) /. float.min(la, lb)
}

pub fn difference(a: Rgb, b: Rgb, vision: Vision) -> Float {
  let #(l1, a1, b1) = oklab(simulate(a, vision))
  let #(l2, a2, b2) = oklab(simulate(b, vision))
  let sum = square(l1 -. l2) +. square(a1 -. a2) +. square(b1 -. b2)
  float.square_root(sum) |> result.unwrap(0.0)
}

pub fn simulate(c: Rgb, vision: Vision) -> Rgb {
  case vision {
    Typical -> c
    Protanopia ->
      transform(
        c,
        #(0.152286, 1.052583, -0.204868),
        #(0.114503, 0.786281, 0.099216),
        #(-0.003882, -0.048116, 1.051998),
      )
    Deuteranopia ->
      transform(
        c,
        #(0.367322, 0.860646, -0.227968),
        #(0.280085, 0.672501, 0.047413),
        #(-0.01182, 0.04294, 0.968881),
      )
    Tritanopia ->
      transform(
        c,
        #(1.255528, -0.076749, -0.178779),
        #(-0.078411, 0.930809, 0.147602),
        #(0.004733, 0.691367, 0.3039),
      )
  }
}

pub fn vision_name(vision: Vision) -> String {
  case vision {
    Typical -> "typical vision"
    Protanopia -> "protanopia"
    Deuteranopia -> "deuteranopia"
    Tritanopia -> "tritanopia"
  }
}

fn encoded(hex: String) -> Result(Encoded, Nil) {
  use digits <- result.try(case hex {
    "#" <> digits -> Ok(string.to_graphemes(digits))
    _ -> Error(Nil)
  })
  use values <- result.try(case list.length(digits) {
    6 | 8 ->
      list.sized_chunk(digits, 2)
      |> list.try_map(fn(pair) { int.base_parse(string.concat(pair), 16) })
    _ -> Error(Nil)
  })
  case list.map(values, fn(v) { int.to_float(v) /. 255.0 }) {
    [r, g, b] -> Ok(Encoded(r, g, b, 1.0))
    [r, g, b, alpha] -> Ok(Encoded(r, g, b, alpha))
    _ -> Error(Nil)
  }
}

fn blend(below: Encoded, above: Encoded) -> Encoded {
  let mix = fn(b, a) { a *. above.alpha +. b *. { 1.0 -. above.alpha } }
  Encoded(
    r: mix(below.r, above.r),
    g: mix(below.g, above.g),
    b: mix(below.b, above.b),
    alpha: 1.0,
  )
}

fn linear(e: Encoded) -> Rgb {
  Rgb(r: linear_channel(e.r), g: linear_channel(e.g), b: linear_channel(e.b))
}

fn linear_channel(c: Float) -> Float {
  case c <=. 0.04045 {
    True -> c /. 12.92
    False ->
      float.power({ c +. 0.055 } /. 1.055, 2.4)
      |> result.unwrap(0.0)
  }
}

fn luminance(c: Rgb) -> Float {
  0.2126 *. c.r +. 0.7152 *. c.g +. 0.0722 *. c.b
}

fn transform(
  c: Rgb,
  row_r: #(Float, Float, Float),
  row_g: #(Float, Float, Float),
  row_b: #(Float, Float, Float),
) -> Rgb {
  let apply = fn(row: #(Float, Float, Float)) {
    { row.0 *. c.r +. row.1 *. c.g +. row.2 *. c.b }
    |> float.clamp(min: 0.0, max: 1.0)
  }
  Rgb(r: apply(row_r), g: apply(row_g), b: apply(row_b))
}

pub fn oklch(c: Rgb) -> #(Float, Float, Float) {
  let #(l, a, b) = oklab(c)
  let chroma = float.square_root(square(a) +. square(b)) |> result.unwrap(0.0)
  let degrees = atan2(b, a) *. 180.0 /. pi
  let hue = case degrees <. 0.0 {
    True -> degrees +. 360.0
    False -> degrees
  }
  #(l, chroma, hue)
}

const pi = 3.141592653589793

@external(javascript, "./ffi.mjs", "atan2")
fn atan2(y: Float, x: Float) -> Float

fn oklab(c: Rgb) -> #(Float, Float, Float) {
  let l =
    cube_root(0.4122214708 *. c.r +. 0.5363325363 *. c.g +. 0.0514459929 *. c.b)
  let m =
    cube_root(0.2119034982 *. c.r +. 0.6806995451 *. c.g +. 0.1073969566 *. c.b)
  let s =
    cube_root(0.0883024619 *. c.r +. 0.2817188376 *. c.g +. 0.6299787005 *. c.b)
  #(
    0.2104542553 *. l +. 0.793617785 *. m -. 0.0040720468 *. s,
    1.9779984951 *. l -. 2.428592205 *. m +. 0.4505937099 *. s,
    0.0259040371 *. l +. 0.7827717662 *. m -. 0.808675766 *. s,
  )
}

fn cube_root(x: Float) -> Float {
  float.power(x, 1.0 /. 3.0) |> result.unwrap(0.0)
}

fn square(x: Float) -> Float {
  x *. x
}
