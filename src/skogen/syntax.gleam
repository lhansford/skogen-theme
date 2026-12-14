import skogen/types.{type Syntax}

pub fn pairs(s: Syntax) -> List(#(String, String)) {
  [
    #("comment", s.comment),
    #("constant", s.constant),
    #("string", s.string),
    #("variable", s.variable),
    #("keyword", s.keyword),
    #("primitive", s.primitive),
    #("type", s.type_),
    #("number", s.number),
    #("punctuation", s.punctuation),
  ]
}
