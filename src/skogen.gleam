import gleam/io
import gleam/json.{type Json}
import gleam/list
import gleam/string
import simplifile
import skogen/colors
import skogen/credits
import skogen/demo
import skogen/ghostty
import skogen/kitty
import skogen/palette
import skogen/report
import skogen/vscode
import skogen/zed

type Output {
  Output(
    name: String,
    path: String,
    text: String,
    report_pairs: List(#(String, String)),
  )
}

pub fn main() -> Nil {
  let vscode_theme = json_text(vscode.theme(palette.vscode))
  let outputs = outputs(vscode_theme)
  list.each(outputs, fn(output) { write_file(output.path, output.text) })
  write_file(
    "demo/palette.css",
    demo.css(palette.vscode, palette.kitty, palette.ansi),
  )
  write_file("source-photos/CREDITS.md", credits.markdown())
  outputs
  |> list.map(fn(output) { #(output.name, output.report_pairs) })
  |> report.lines(colors.placeholder)
  |> list.each(io.println)

  let assert Ok(template) = simplifile.read("demo/template.html")
  use code_blocks <- highlight_samples(vscode_theme, demo.samples_json())
  demo.page(
    template,
    code_blocks,
    palette.vscode,
    palette.kitty,
    palette.ghostty,
    palette.ansi,
    source_photos(),
  )
  |> write_file("demo/index.html", _)
}

fn source_photos() -> List(String) {
  let assert Ok(names) = simplifile.read_directory("docs/images")
  names
  |> list.filter(string.ends_with(_, ".webp"))
  |> list.sort(string.compare)
}

fn outputs(vscode_theme: String) -> List(Output) {
  let a = palette.ansi
  let zed_outputs =
    list.map(palette.zed_format, fn(tool) {
      let #(name, roles) = tool
      Output(
        name:,
        path: "themes/" <> string.lowercase(name) <> "/skogen.json",
        text: json_text(zed.theme(roles, a)),
        report_pairs: zed.report_pairs(roles, a),
      )
    })
  list.flatten([
    [
      Output(
        name: "VS Code",
        path: "themes/vscode/skogen-color-theme.json",
        text: vscode_theme,
        report_pairs: vscode.report_pairs(palette.vscode),
      ),
    ],
    zed_outputs,
    [
      Output(
        name: "kitty",
        path: "themes/kitty/skogen.conf",
        text: kitty.theme(palette.kitty, a),
        report_pairs: kitty.report_pairs(palette.kitty, a),
      ),
      Output(
        name: "Ghostty",
        path: "themes/ghostty/Skogen",
        text: ghostty.theme(palette.ghostty, a),
        report_pairs: ghostty.report_pairs(palette.ghostty, a),
      ),
    ],
  ])
}

@external(javascript, "./skogen/ffi.mjs", "prettyJson")
fn pretty_json(json: String) -> String

@external(javascript, "./skogen/ffi.mjs", "highlightSamples")
fn highlight_samples(
  theme_json: String,
  samples_json: String,
  done: fn(String) -> Nil,
) -> Nil

fn json_text(value: Json) -> String {
  value |> json.to_string |> pretty_json
}

fn write_file(path: String, contents: String) -> Nil {
  let assert Ok(Nil) = simplifile.write(to: path, contents: contents)
  io.println("wrote " <> path)
}
