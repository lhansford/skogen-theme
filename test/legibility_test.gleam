import gleam/list
import skogen/color.{Typical}
import skogen/ghostty
import skogen/kitty
import skogen/legibility.{
  Checks, Contrast, Group, LowContrast, NotChecked, Similar,
}
import skogen/palette
import skogen/vscode
import skogen/zed

const placeholder = "#ff00ff"

const pairs = [
  #("bg", "#000000"),
  #("fg", "#ffffff"),
  #("dim", "#333333"),
  #("dim2", "#343434"),
  #("unset", placeholder),
  #("tint", "#ffffff3d"),
  #("black", "#000000"),
  #("orange", "#d1883d"),
  #("orange2", "#d1883e"),
  #("blue", "#3d88d1"),
]

fn findings(contrasts, groups) {
  legibility.findings(pairs, Checks(canvas: "bg", contrasts:, groups:))
}

pub fn low_contrast_lists_only_failing_pairs_test() {
  let assert [LowContrast(fg: #("dim", "#333333"), ..)] =
    findings(
      legibility.on(["dim", "fg", "unset"], "bg", legibility.text_contrast),
      [],
    )
}

pub fn low_contrast_blends_a_translucent_background_test() {
  let assert [LowContrast(bg: #("tint", "#ffffff3d"), ratio:, ..)] =
    findings(legibility.text_pairs([#("black", "tint")]), [])
  assert ratio <. 4.5
}

pub fn a_missing_key_is_not_checked_test() {
  assert findings(legibility.text_pairs([#("fg", "nope")]), [])
    == [NotChecked("fg on nope", "key not in the theme")]
  assert findings([], [Group("g", ["nope"])])
    == [NotChecked("nope", "key not in the theme")]
}

pub fn a_translucent_canvas_is_not_checked_test() {
  assert legibility.findings(
      pairs,
      Checks(
        canvas: "tint",
        contrasts: legibility.text_pairs([#("fg", "bg")]),
        groups: [],
      ),
    )
    == [NotChecked("fg on bg", "a color cannot be blended")]
}

pub fn similar_finds_near_identical_colors_test() {
  let found = findings([], [Group("g", ["orange", "orange2", "blue", "unset"])])
  assert list.any(found, fn(f) {
    case f {
      Similar(vision: Typical, a: #("orange", _), b: #("orange2", _), ..) ->
        True
      _ -> False
    }
  })
  assert list.all(found, fn(f) {
    case f {
      Similar(a:, b:, ..) -> a.0 != "unset" && b.0 != "unset"
      _ -> False
    }
  })
}

pub fn similar_checks_a_translucent_color_test() {
  assert findings([], [Group("g", ["bg", "tint"])]) == []
}

pub fn lines_name_every_tool_with_the_same_finding_test() {
  let checks =
    Checks(canvas: "bg", contrasts: [Contrast("dim", "bg", 4.5)], groups: [])
  assert legibility.lines([#("Zed", pairs, checks), #("kitty", pairs, checks)])
    == [
      "low contrast: dim #333333 on bg #000000 is 1.66, needs 4.5 (Zed, kitty)",
    ]
}

pub fn lines_round_down_so_a_failure_never_prints_as_its_minimum_test() {
  let checks =
    Checks(canvas: "bg", contrasts: [Contrast("dim2", "bg", 1.69)], groups: [])
  assert legibility.lines([#("kitty", pairs, checks)])
    == ["low contrast: dim2 #343434 on bg #000000 is 1.68, needs 1.69 (kitty)"]
}

pub fn every_check_on_the_real_palette_is_checked_test() {
  let a = palette.ansi
  let tools = [
    #(vscode.report_pairs(palette.vscode), vscode.checks(palette.vscode)),
    #(zed.report_pairs(palette.zed, a), zed.checks(palette.zed, a)),
    #(kitty.report_pairs(palette.kitty, a), kitty.checks(a)),
    #(ghostty.report_pairs(palette.ghostty, a), ghostty.checks(a)),
  ]
  list.each(tools, fn(tool) {
    let #(pairs, checks) = tool
    let unchecked =
      legibility.findings(pairs, checks)
      |> list.filter(fn(f) {
        case f {
          NotChecked(..) -> True
          _ -> False
        }
      })
    assert unchecked == []
  })
}
