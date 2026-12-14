import gleam/bool
import gleam/dict
import gleam/float
import gleam/list
import gleam/option
import gleam/result
import gleam/string
import skogen/ansi.{type Slot}
import skogen/color.{type Rgb, type Vision}
import skogen/report
import skogen/types.{type Ansi}

pub const text_contrast = 4.5

pub const ui_contrast = 3.0

pub const min_difference = 0.05

pub type Contrast {
  Contrast(fg: String, bg: String, minimum: Float)
}

pub type Group {
  Group(name: String, keys: List(String))
}

pub type Checks {
  Checks(canvas: String, contrasts: List(Contrast), groups: List(Group))
}

pub type Finding {
  LowContrast(
    fg: #(String, String),
    bg: #(String, String),
    ratio: Float,
    minimum: Float,
  )
  Similar(
    group: String,
    vision: Vision,
    a: #(String, String),
    b: #(String, String),
    difference: Float,
  )
  NotChecked(subject: String, reason: String)
}

pub fn on(fgs: List(String), bg: String, minimum: Float) -> List(Contrast) {
  list.map(fgs, fn(fg) { Contrast(fg, bg, minimum) })
}

pub fn text_pairs(pairs: List(#(String, String))) -> List(Contrast) {
  list.map(pairs, fn(pair) { Contrast(pair.0, pair.1, text_contrast) })
}

pub fn keys_with_prefix(
  pairs: List(#(String, String)),
  prefix: String,
) -> List(String) {
  pairs
  |> list.map(fn(pair) { pair.0 })
  |> list.filter(string.starts_with(_, prefix))
}

pub fn ansi_contrasts(
  a: Ansi,
  key: fn(Slot) -> String,
  bg: String,
) -> List(Contrast) {
  ansi.slots(a)
  |> list.filter(ansi.is_text)
  |> list.map(key)
  |> on(bg, text_contrast)
}

pub fn ansi_groups(a: Ansi, key: fn(Slot) -> String) -> List(Group) {
  let chromatic = fn(bright) {
    ansi.slots(a)
    |> list.filter(fn(slot) {
      ansi.is_chromatic(slot) && ansi.is_bright(slot) == bright
    })
    |> list.map(key)
  }
  [Group("ansi", chromatic(False)), Group("ansi bright", chromatic(True))]
}

pub fn findings(
  pairs: List(#(String, String)),
  checks: Checks,
) -> List(Finding) {
  case list.key_find(pairs, checks.canvas) {
    Error(Nil) -> [NotChecked(checks.canvas, "key not in the theme")]
    Ok(canvas) -> {
      use <- bool.guard(report.is_placeholder(canvas), [])
      list.append(
        list.flat_map(checks.contrasts, contrast_findings(pairs, canvas, _)),
        list.flat_map(checks.groups, group_findings(pairs, canvas, _)),
      )
    }
  }
}

pub fn lines(
  tools: List(#(String, List(#(String, String)), Checks)),
) -> List(String) {
  let entries =
    list.flat_map(tools, fn(tool) {
      let #(name, pairs, checks) = tool
      findings(pairs, checks) |> list.map(fn(finding) { #(finding, name) })
    })
  let tool_names =
    list.fold(entries, dict.new(), fn(names, entry) {
      dict.upsert(names, entry.0, fn(found) {
        [entry.1, ..option.unwrap(found, [])]
      })
    })
  entries
  |> list.map(fn(entry) { entry.0 })
  |> list.unique
  |> list.map(fn(finding) {
    let names = dict.get(tool_names, finding) |> result.unwrap([])
    line(finding) <> " (" <> string.join(list.reverse(names), ", ") <> ")"
  })
}

fn contrast_findings(
  pairs: List(#(String, String)),
  canvas: String,
  c: Contrast,
) -> List(Finding) {
  let subject = c.fg <> " on " <> c.bg
  case list.key_find(pairs, c.fg), list.key_find(pairs, c.bg) {
    Ok(fg_hex), Ok(bg_hex) -> {
      use <- bool.guard(list.any([fg_hex, bg_hex], report.is_placeholder), [])
      case
        color.layers([canvas, bg_hex, fg_hex]),
        color.layers([canvas, bg_hex])
      {
        Ok(fg), Ok(bg) -> {
          let ratio = color.contrast_ratio(fg, bg)
          case ratio <. c.minimum {
            True -> [
              LowContrast(#(c.fg, fg_hex), #(c.bg, bg_hex), ratio, c.minimum),
            ]
            False -> []
          }
        }
        _, _ -> [NotChecked(subject, "a color cannot be blended")]
      }
    }
    _, _ -> [NotChecked(subject, "key not in the theme")]
  }
}

fn group_findings(
  pairs: List(#(String, String)),
  canvas: String,
  group: Group,
) -> List(Finding) {
  let #(colors, problems) =
    group.keys
    |> list.filter_map(fn(key) {
      case list.key_find(pairs, key) {
        Error(Nil) -> Ok(Error(NotChecked(key, "key not in the theme")))
        Ok(hex) ->
          case report.is_placeholder(hex), color.layers([canvas, hex]) {
            True, _ -> Error(Nil)
            False, Ok(rgb) -> Ok(Ok(#(key, hex, rgb)))
            False, Error(Nil) ->
              Ok(Error(NotChecked(key, "the color cannot be blended")))
          }
      }
    })
    |> result.partition
  list.append(
    list.reverse(problems),
    similar_pairs(group.name, list.reverse(colors)),
  )
}

fn similar_pairs(
  group: String,
  colors: List(#(String, String, Rgb)),
) -> List(Finding) {
  use #(a, b) <- list.flat_map(list.combination_pairs(colors))
  use vision <- list.filter_map(color.visions)
  let difference = color.difference(a.2, b.2, vision)
  case difference <. min_difference {
    True -> Ok(Similar(group, vision, #(a.0, a.1), #(b.0, b.1), difference))
    False -> Error(Nil)
  }
}

fn line(finding: Finding) -> String {
  case finding {
    LowContrast(fg, bg, ratio, minimum) ->
      "low contrast: "
      <> named(fg)
      <> " on "
      <> named(bg)
      <> " is "
      <> round_down(ratio, 100.0)
      <> ", needs "
      <> float.to_string(minimum)
    Similar(group, vision, a, b, difference) ->
      "similar in "
      <> group
      <> " with "
      <> color.vision_name(vision)
      <> ": "
      <> named(a)
      <> " and "
      <> named(b)
      <> " differ by "
      <> round_down(difference, 1000.0)
      <> ", needs "
      <> float.to_string(min_difference)
    NotChecked(subject, reason) ->
      "not checked: " <> subject <> " (" <> reason <> ")"
  }
}

fn named(pair: #(String, String)) -> String {
  pair.0 <> " " <> pair.1
}

fn round_down(x: Float, scale: Float) -> String {
  float.to_string(float.floor(x *. scale) /. scale)
}
