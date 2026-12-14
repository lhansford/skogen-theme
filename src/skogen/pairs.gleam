import gleam/list

pub fn prefixed(
  pairs: List(#(String, String)),
  prefix: String,
) -> List(#(String, String)) {
  list.map(pairs, fn(pair) { #(prefix <> pair.0, pair.1) })
}
