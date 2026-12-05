import fixtures.{syntax}
import skogen/captures
import skogen/types.{Highlight}

fn plain(color: String) -> Result(types.Highlight, Nil) {
  Ok(Highlight(color:, italic: False))
}

pub fn capture_gets_its_syntax_role_color_test() {
  assert captures.color(syntax, "keyword") == plain("#000007")
  assert captures.color(syntax, "number") == plain("#00000a")
}

pub fn comments_are_italic_test() {
  assert captures.color(syntax, "comment")
    == Ok(Highlight(color: "#000003", italic: True))
}

pub fn dotted_capture_falls_back_to_its_prefix_test() {
  assert captures.color(syntax, "comment.doc")
    == Ok(Highlight(color: "#000003", italic: True))
  assert captures.color(syntax, "punctuation.bracket") == plain("#00000b")
}

pub fn dotted_capture_with_own_entry_does_not_fall_back_test() {
  assert captures.color(syntax, "string.escape") == plain("#000004")
  assert captures.color(syntax, "type.builtin") == plain("#000008")
}

pub fn captures_follow_the_vscode_scope_map_test() {
  assert captures.color(syntax, "function") == plain("#000004")
  assert captures.color(syntax, "operator") == plain("#000007")
  assert captures.color(syntax, "property") == plain("#000009")
}

pub fn unmapped_capture_has_no_color_test() {
  assert captures.color(syntax, "label") == Error(Nil)
}
