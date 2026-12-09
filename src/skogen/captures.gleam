import gleam/list
import gleam/string
import skogen/types.{type Highlight, type Syntax, Highlight}

pub fn colors(s: Syntax) -> List(#(String, Highlight)) {
  [
    #("attribute", plain(s.variable)),
    #("boolean", plain(s.constant)),
    #("comment", Highlight(color: s.comment, italic: True)),
    #("constant", plain(s.constant)),
    #("constructor", plain(s.type_)),
    #("emphasis", plain(s.constant)),
    #("enum", plain(s.type_)),
    #("function", plain(s.constant)),
    #("function.builtin", plain(s.primitive)),
    #("keyword", plain(s.keyword)),
    #("link_text", plain(s.constant)),
    #("link_uri", plain(s.constant)),
    #("number", plain(s.number)),
    #("operator", plain(s.keyword)),
    #("property", plain(s.type_)),
    #("punctuation", plain(s.punctuation)),
    #("selector", plain(s.string)),
    #("string", plain(s.string)),
    #("string.escape", plain(s.constant)),
    #("tag", plain(s.constant)),
    #("text.literal", plain(s.constant)),
    #("title", plain(s.constant)),
    #("type", plain(s.type_)),
    #("type.builtin", plain(s.primitive)),
    #("variable", plain(s.variable)),
  ]
}

const zed_only = ["emphasis", "enum", "link_text", "link_uri", "title"]

pub fn flow_colors(s: Syntax) -> List(#(String, Highlight)) {
  colors(s)
  |> list.filter(fn(capture) { !list.contains(zed_only, capture.0) })
  |> list.append([
    #("markup.heading", plain(s.constant)),
    #("markup.italic", plain(s.constant)),
    #("markup.link.label", plain(s.constant)),
    #("markup.link.url", plain(s.constant)),
    #("markup.raw", plain(s.constant)),
    #("text.emphasis", plain(s.constant)),
    #("text.reference", plain(s.constant)),
    #("text.title", plain(s.constant)),
    #("text.uri", plain(s.constant)),
  ])
}

fn plain(color: String) -> Highlight {
  Highlight(color:, italic: False)
}

pub fn color(s: Syntax, capture: String) -> Result(Highlight, Nil) {
  case list.key_find(colors(s), capture) {
    Ok(found) -> Ok(found)
    Error(Nil) ->
      case string.split(capture, ".") |> list.reverse {
        [_, ..rest] if rest != [] ->
          color(s, rest |> list.reverse |> string.join("."))
        _ -> Error(Nil)
      }
  }
}
