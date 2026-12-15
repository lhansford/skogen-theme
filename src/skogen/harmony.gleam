import gleam/bool
import gleam/float
import gleam/int
import gleam/list
import gleam/result
import gleam/string
import skogen/color
import skogen/report

pub const max_lightness_offset = 0.25

pub const max_chroma = 0.15

pub const min_hue_chroma = 0.02

pub const min_hue_gap = 10.0

pub const min_surface_step = 0.02

pub type Lch {
  Lch(name: String, hex: String, l: Float, c: Float, h: Float)
}

pub type Template {
  Template(name: String, sectors: List(#(Float, Float)))
}

pub const templates = [
  Template("i", [#(0.0, 18.0)]),
  Template("I", [#(0.0, 18.0), #(180.0, 18.0)]),
  Template("V", [#(0.0, 93.6)]),
  Template("L", [#(0.0, 18.0), #(90.0, 79.2)]),
  Template("Y", [#(0.0, 93.6), #(180.0, 18.0)]),
  Template("T", [#(0.0, 180.0)]),
  Template("X", [#(0.0, 93.6), #(180.0, 93.6)]),
]

pub type Finding {
  LightnessRange(darkest: Lch, lightest: Lch, median: Float)
  FarFromMedian(color: Lch, median: Float)
  ChromaPeak(color: Lch)
  HighChroma(color: Lch)
  HueGaps(gaps: List(#(Lch, Lch, Float)))
  CloseHues(a: Lch, b: Lch, gap: Float)
  SurfaceLadder(steps: List(Lch))
  SurfaceStep(below: Lch, above: Lch)
  ClosestTemplate(name: String, rotation: Int, distance: Float)
}

pub fn colors(pairs: List(#(String, String))) -> List(Lch) {
  use #(name, hex) <- list.filter_map(pairs)
  use <- bool.guard(report.is_placeholder(hex), Error(Nil))
  use rgb <- result.map(color.parse(hex))
  let #(l, c, h) = color.oklch(rgb)
  Lch(name:, hex:, l:, c:, h:)
}

pub fn lightness(syntax: List(Lch)) -> List(Finding) {
  let sorted = list.sort(syntax, fn(a, b) { float.compare(a.l, b.l) })
  case sorted, list.last(sorted) {
    [darkest, ..], Ok(lightest) -> {
      let median = median(list.map(sorted, fn(c) { c.l }))
      let far =
        list.filter(syntax, fn(c) {
          float.absolute_value(c.l -. median) >. max_lightness_offset
        })
        |> list.map(FarFromMedian(_, median))
      [LightnessRange(darkest, lightest, median), ..far]
    }
    _, _ -> []
  }
}

fn median(sorted: List(Float)) -> Float {
  let n = list.length(sorted)
  case list.drop(sorted, { n - 1 } / 2) {
    [a, b, ..] if n % 2 == 0 -> { a +. b } /. 2.0
    [a, ..] -> a
    [] -> 0.0
  }
}

pub fn chroma(colors: List(Lch)) -> List(Finding) {
  case list.max(colors, fn(a, b) { float.compare(a.c, b.c) }) {
    Error(Nil) -> []
    Ok(peak) -> [
      ChromaPeak(peak),
      ..list.filter(colors, fn(c) { c.c >. max_chroma })
      |> list.map(HighChroma)
    ]
  }
}

pub fn hues(syntax: List(Lch)) -> List(Finding) {
  let chromatic =
    syntax
    |> list.filter(fn(c) { c.c >=. min_hue_chroma })
    |> list.sort(fn(a, b) { float.compare(a.h, b.h) })
  case chromatic {
    [] | [_] -> []
    [first, ..rest] -> {
      let gaps =
        list.zip(chromatic, list.append(rest, [first]))
        |> list.map(fn(pair) {
          #(pair.0, pair.1, positive_angle(pair.1.h -. pair.0.h))
        })
      let close =
        list.combination_pairs(chromatic)
        |> list.filter_map(fn(pair) {
          let gap = hue_distance(pair.0.h, pair.1.h)
          case gap <. min_hue_gap {
            True -> Ok(CloseHues(pair.0, pair.1, gap))
            False -> Error(Nil)
          }
        })
      [HueGaps(gaps), ..close]
    }
  }
}

pub fn ladder(surfaces: List(Lch)) -> List(Finding) {
  case surfaces {
    [] -> []
    [_, ..rest] -> [
      SurfaceLadder(surfaces),
      ..list.zip(surfaces, rest)
      |> list.filter(fn(step) { step.1.l -. step.0.l <. min_surface_step })
      |> list.map(fn(step) { SurfaceStep(step.0, step.1) })
    ]
  }
}

pub fn template(syntax: List(Lch)) -> List(Finding) {
  let chromatic = list.filter(syntax, fn(c) { c.c >=. min_hue_chroma })
  let weight = list.fold(chromatic, 0.0, fn(sum, c) { sum +. c.c })
  use <- bool.guard(weight == 0.0, [])
  let fits =
    list.map(templates, fn(t) {
      int.range(from: 359, to: -1, with: [], run: list.prepend)
      |> list.map(fn(rotation) {
        let distance =
          list.fold(chromatic, 0.0, fn(sum, c) {
            sum +. c.c *. sector_distance(c.h, int.to_float(rotation), t)
          })
        ClosestTemplate(t.name, rotation, distance /. weight)
      })
      |> best
    })
  [best(fits)]
}

fn best(fits: List(Finding)) -> Finding {
  let assert [first, ..rest] = fits
  list.fold(rest, first, fn(best, fit) {
    case fit, best {
      ClosestTemplate(distance: d, ..), ClosestTemplate(distance: b, ..)
        if d <. b
      -> fit
      _, _ -> best
    }
  })
}

fn sector_distance(hue: Float, rotation: Float, t: Template) -> Float {
  t.sectors
  |> list.map(fn(sector) {
    let #(center, width) = sector
    float.max(0.0, hue_distance(hue, rotation +. center) -. width /. 2.0)
  })
  |> list.fold(360.0, float.min)
}

fn positive_angle(degrees: Float) -> Float {
  degrees -. 360.0 *. float.floor(degrees /. 360.0)
}

fn hue_distance(a: Float, b: Float) -> Float {
  let d = positive_angle(a -. b)
  float.min(d, 360.0 -. d)
}

pub fn findings(
  syntax: List(#(String, String)),
  vivid: List(#(String, String)),
  surfaces: List(#(String, String)),
) -> List(Finding) {
  let syntax = colors(syntax)
  list.flatten([
    lightness(syntax),
    chroma(colors(vivid)),
    hues(syntax),
    ladder(colors(surfaces)),
    template(syntax),
  ])
}

pub fn lines(findings: List(Finding)) -> List(String) {
  list.map(findings, fn(finding) { "harmony: " <> line(finding) })
}

fn line(finding: Finding) -> String {
  case finding {
    LightnessRange(darkest, lightest, median) ->
      "syntax lightness "
      <> fixed(darkest.l)
      <> " ("
      <> darkest.name
      <> ") to "
      <> fixed(lightest.l)
      <> " ("
      <> lightest.name
      <> "), median "
      <> fixed(median)
    FarFromMedian(c, median) ->
      "far from median lightness: "
      <> named(c)
      <> " L "
      <> fixed(c.l)
      <> ", needs within "
      <> float.to_string(max_lightness_offset)
      <> " of "
      <> fixed(median)
    ChromaPeak(c) -> "highest chroma: " <> named(c) <> " C " <> fixed(c.c)
    HighChroma(c) ->
      "high chroma: "
      <> named(c)
      <> " C "
      <> fixed(c.c)
      <> ", limit "
      <> float.to_string(max_chroma)
    HueGaps(gaps) ->
      "syntax hue gaps: "
      <> gaps
      |> list.map(fn(gap) {
        gap.0.name
        <> " "
        <> degrees(gap.0.h)
        <> " to "
        <> gap.1.name
        <> " "
        <> degrees(gap.1.h)
        <> " is "
        <> degrees(gap.2)
      })
      |> string.join(", ")
    CloseHues(a, b, gap) ->
      "close hues: "
      <> named(a)
      <> " "
      <> degrees(a.h)
      <> " and "
      <> named(b)
      <> " "
      <> degrees(b.h)
      <> " differ by "
      <> degrees(gap)
      <> ", needs "
      <> degrees(min_hue_gap)
    SurfaceLadder(steps) ->
      "surface lightness: "
      <> steps
      |> list.map(fn(c) { c.name <> " " <> fixed(c.l) })
      |> string.join(" → ")
    SurfaceStep(below, above) ->
      "surface step: "
      <> named(below)
      <> " L "
      <> fixed(below.l)
      <> " to "
      <> named(above)
      <> " L "
      <> fixed(above.l)
      <> ", needs a rise of "
      <> float.to_string(min_surface_step)
    ClosestTemplate(name, rotation, distance) ->
      "closest hue template: "
      <> name
      <> " at "
      <> int.to_string(rotation)
      <> "°, chroma-weighted distance "
      <> degrees(distance)
  }
}

fn named(c: Lch) -> String {
  c.name <> " " <> c.hex
}

fn fixed(x: Float) -> String {
  float.to_string(float.to_precision(x, 3))
}

fn degrees(x: Float) -> String {
  int.to_string(float.round(x)) <> "°"
}
