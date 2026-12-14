import fixtures
import gleam/json
import gleam/string
import skogen/vscode

const roles = fixtures.vscode

pub fn pairs_list_each_ui_color_and_token_rule_test() {
  assert vscode.report_pairs(roles)
    == [
      #("editor.background", "#000001"),
      #("editor.foreground", "#000002"),
      #("activityBarBadge.background", "#000011"),
      #("sideBarTitle.foreground", "#000002"),
      #("tokenColors.Comment", "#000003"),
      #("tokenColors.Constant", "#000004"),
      #("tokenColors.String", "#000005"),
      #("tokenColors.Number", "#00000a"),
      #("tokenColors.Punctuation", "#00000b"),
      #("tokenColors.Keyword", "#000007"),
      #("tokenColors.Variable", "#000006"),
      #("tokenColors.Type", "#000009"),
      #("tokenColors.Primitive", "#000008"),
    ]
}

pub fn theme_writes_ui_colors_test() {
  let text = json.to_string(vscode.theme(roles))
  assert string.contains(text, "\"colors\":{\"editor.background\":\"#000001\",")
}

pub fn comment_rule_is_italic_test() {
  let text = json.to_string(vscode.theme(roles))
  assert string.contains(
    text,
    "\"settings\":{\"fontStyle\":\"italic\",\"foreground\":\"#000003\"}",
  )
  assert string.contains(text, "\"settings\":{\"foreground\":\"#000004\"}")
}
