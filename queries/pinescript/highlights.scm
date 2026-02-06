; Keywords
[
  "if"
  "else"
  "for"
  "to"
  "by"
  "in"
  "return"
  "import"
  "export"
  "as"
  "var"
  "varip"
  "method"
  "type"
] @keyword

(break_statement) @keyword
(continue_statement) @keyword

["true" "false"] @boolean

; Types
[
  "int"
  "float"
  "bool"
  "string"
  "color"
  "line"
  "label"
  "box"
  "table"
  "linefill"
  "polyline"
  "chart.point"
] @type.builtin

(type) @type

; Qualifiers
[
  "const"
  "input"
  "simple"
  "series"
] @keyword.modifier

(qualifier) @keyword.modifier

; Functions
(function_definition
  name: (identifier) @function)

(function_call
  function: (identifier) @function.call)

(function_call
  function: (member_access
    member: (identifier) @function.method.call))

(method_definition
  name: (identifier) @function.method)

; Parameters
(parameter
  (identifier) @variable.parameter)

; Variables
(variable_declaration
  name: (identifier) @variable)

(simple_declaration
  name: (identifier) @variable)

(tuple_declaration
  (identifier) @variable)

(identifier) @variable

; Member access
(member_access
  object: (identifier) @variable)

(member_access
  member: (identifier) @property)

; Literals
(number) @number
(string) @string
(bool_literal) @boolean

; Comments
(comment) @comment

; Operators
[
  "+"
  "-"
  "*"
  "/"
  "%"
  "=="
  "!="
  "<"
  ">"
  "<="
  ">="
  "and"
  "or"
  "not"
  "?"
  ":"
  "=>"
  "="
  ":="
  "+="
  "-="
  "*="
  "/="
  "%="
] @operator

; Punctuation
["(" ")"] @punctuation.bracket
["[" "]"] @punctuation.bracket
["," "."] @punctuation.delimiter

; Version directive
(version_directive) @keyword.directive

; History reference (e.g., close[1])
(history_reference
  (_) @number)
