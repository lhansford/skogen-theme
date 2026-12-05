import skogen/report

pub fn lists_placeholder_keys_per_tool_test() {
  let tools = [
    #("kitty", [#("a", "#ff00ff"), #("b", "#000001"), #("c", "#ff00ff")]),
    #("Ghostty", [#("d", "#000001")]),
  ]
  assert report.lines(tools, "#ff00ff") == ["placeholder in kitty (2): a, c"]
}

pub fn no_lines_when_nothing_uses_the_placeholder_test() {
  assert report.lines([#("VS Code", [#("a", "#000001")])], "#ff00ff") == []
}
