import gleam/int
import gleam/list
import gleam/string

pub fn lines(
  tools: List(#(String, List(#(String, String)))),
  placeholder: String,
) -> List(String) {
  list.filter_map(tools, fn(tool) {
    let #(name, pairs) = tool
    let keys =
      pairs
      |> list.filter(fn(pair) { pair.1 == placeholder })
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
