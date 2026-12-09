import gleam/int
import gleam/string

pub fn channels(hex: String) -> #(Int, Int, Int) {
  #(channel(hex, 1), channel(hex, 3), channel(hex, 5))
}

fn channel(hex: String, start: Int) -> Int {
  let assert Ok(value) = int.base_parse(string.slice(hex, start, 2), 16)
  value
}
