import gleam/list
import skogen/types.{type Ansi}

pub type Slot {
  Slot(index: Int, name: String, value: String)
}

pub fn slots(a: Ansi) -> List(Slot) {
  [
    Slot(0, "black", a.black),
    Slot(1, "red", a.red),
    Slot(2, "green", a.green),
    Slot(3, "yellow", a.yellow),
    Slot(4, "blue", a.blue),
    Slot(5, "magenta", a.magenta),
    Slot(6, "cyan", a.cyan),
    Slot(7, "white", a.white),
    Slot(8, "black", a.bright_black),
    Slot(9, "red", a.bright_red),
    Slot(10, "green", a.bright_green),
    Slot(11, "yellow", a.bright_yellow),
    Slot(12, "blue", a.bright_blue),
    Slot(13, "magenta", a.bright_magenta),
    Slot(14, "cyan", a.bright_cyan),
    Slot(15, "white", a.bright_white),
  ]
}

pub fn dims(a: Ansi) -> List(#(String, String)) {
  [
    #("black", a.dim_black),
    #("red", a.dim_red),
    #("green", a.dim_green),
    #("yellow", a.dim_yellow),
    #("blue", a.dim_blue),
    #("magenta", a.dim_magenta),
    #("cyan", a.dim_cyan),
    #("white", a.dim_white),
  ]
}

pub fn is_bright(slot: Slot) -> Bool {
  slot.index >= 8
}

pub fn is_chromatic(slot: Slot) -> Bool {
  slot.name != "black" && slot.name != "white"
}

pub fn is_text(slot: Slot) -> Bool {
  slot.index != 0
}

pub fn pairs(a: Ansi, key: fn(Slot) -> String) -> List(#(String, String)) {
  list.map(slots(a), fn(slot) { #(key(slot), slot.value) })
}
