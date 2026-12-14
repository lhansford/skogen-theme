import gleam/json.{type Json}
import gleam/list
import skogen/legibility
import skogen/meta
import skogen/pairs
import skogen/types.{type VscodeRoles}

type Rule {
  Rule(name: String, scopes: List(String), color: String, italic: Bool)
}

pub fn report_pairs(r: VscodeRoles) -> List(#(String, String)) {
  list.append(
    ui_colors(r),
    token_rules(r)
      |> list.map(fn(rule) { #(rule.name, rule.color) })
      |> pairs.prefixed("tokenColors."),
  )
}

pub fn checks(r: VscodeRoles) -> legibility.Checks {
  let tokens = legibility.keys_with_prefix(report_pairs(r), "tokenColors.")
  legibility.Checks(
    canvas: "editor.background",
    contrasts: legibility.on(
      ["editor.foreground", ..tokens],
      "editor.background",
      legibility.text_contrast,
    ),
    groups: [legibility.Group("syntax", tokens)],
  )
}

pub fn theme(r: VscodeRoles) -> Json {
  json.object([
    #("name", json.string(meta.name)),
    #("type", json.string("dark")),
    #(
      "colors",
      json.object(
        list.map(ui_colors(r), fn(pair) { #(pair.0, json.string(pair.1)) }),
      ),
    ),
    #("tokenColors", json.array(token_rules(r), rule_json)),
  ])
}

fn ui_colors(r: VscodeRoles) -> List(#(String, String)) {
  [
    #("editor.background", r.bg),
    #("editor.foreground", r.fg),
    #("activityBarBadge.background", r.badge),
    #("sideBarTitle.foreground", r.fg),
  ]
}

fn token_rules(r: VscodeRoles) -> List(Rule) {
  [
    Rule(
      "Comment",
      ["comment", "punctuation.definition.comment"],
      r.syntax.comment,
      italic: True,
    ),
    Rule(
      "Constant",
      [
        "constant", "entity.name.function", "entity.name.tag.tsx",
        "entity.name.tag", "punctuation.definition.heading.markdown",
        "punctuation.definition.list.begin.markdown",
        "punctuation.definition.markdown",
        "punctuation.definition.metadata.markdown",
        "punctuation.definition.raw.markdown", "text.html.markdown",
      ],
      r.syntax.constant,
      italic: False,
    ),
    Rule(
      "String",
      [
        "entity.other.attribute-name.class.css",
        "punctuation.definition.string.begin",
        "punctuation.definition.string.end", "storage.type", "string.other",
        "string.quoted", "string.template", "string.unquoted",
      ],
      r.syntax.string,
      italic: False,
    ),
    Rule("Number", ["constant.numeric"], r.syntax.number, italic: False),
    Rule(
      "Punctuation",
      ["meta.brace", "meta.jsx.children.tsx", "punctuation"],
      r.syntax.punctuation,
      italic: False,
    ),
    Rule(
      "Keyword",
      [
        "keyword.control", "keyword.operator", "keyword.other.unit",
        "punctuation.support.type.property-name",
        "source.json meta.structure.dictionary.json support.type.property-name.json",
        "storage.modifier", "punctuation.definition.keyword",
      ],
      r.syntax.keyword,
      italic: False,
    ),
    Rule(
      "Variable",
      [
        "constant.other.timestamp", "meta.enum.declaration.ts",
        "meta.tag.attributes.tsx", "punctuation.definition.variable", "variable",
      ],
      r.syntax.variable,
      italic: False,
    ),
    Rule(
      "Type",
      [
        "entity.name.type", "entity.other.inherited-class",
        "meta.object-literal.key", "meta.object.member", "source.ignore",
      ],
      r.syntax.type_,
      italic: False,
    ),
    Rule(
      "Primitive",
      [
        "support.class.component.tsx", "support.class.error.ts",
        "support.constant.property-value", "support.type.object.module",
        "support.type.primitive", "support.type.property-name",
        "support.function",
      ],
      r.syntax.primitive,
      italic: False,
    ),
  ]
}

fn rule_json(rule: Rule) -> Json {
  let font_style = case rule.italic {
    True -> [#("fontStyle", json.string("italic"))]
    False -> []
  }
  json.object([
    #("name", json.string(rule.name)),
    #("scope", json.array(rule.scopes, json.string)),
    #(
      "settings",
      json.object(
        list.append(font_style, [#("foreground", json.string(rule.color))]),
      ),
    ),
  ])
}
