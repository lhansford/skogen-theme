import gleam/int
import gleam/list
import gleam/string
import skogen/colors

pub fn is_placeholder(hex: String) -> Bool {
  string.starts_with(hex, colors.placeholder)
}

pub fn lines(tools: List(#(String, List(#(String, String))))) -> List(String) {
  list.filter_map(tools, fn(tool) {
    let #(name, pairs) = tool
    let keys =
      pairs
      |> list.filter(fn(pair) { is_placeholder(pair.1) })
      |> list.map(fn(pair) { pair.0 })
    case keys {
      [] -> Error(Nil)
      _ ->
        Ok(
          "placeholder in "
          <> name
          <> " ("
          <> int.to_string(list.length(keys))
          <> "): "
          <> string.join(keys, ", "),
        )
    }
  })
}
