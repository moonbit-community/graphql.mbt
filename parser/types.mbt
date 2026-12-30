///|
/// 1-based source position in a GraphQL document.
#derive(Eq, Debug)
pub(all) struct Pos {
  line : Int32
  column : Int32
}

///|
/// Error raised by tokenizer, query parser, and schema parser.
///
/// Each parse error carries the source position where parsing failed.
#derive(Eq)
pub(all) suberror ParseError {
  GraphQLParseError(String, Pos)
}

///|
/// Render a parse error with line and column context.
pub fn ParseError::to_string(self : ParseError) -> String {
  match self {
    GraphQLParseError(message, { line, column, }) =>
      "graphql parse error at \{line}:\{column}: \{message}"
  }
}

///|
pub impl Show for ParseError with fn output(self : ParseError, logger : &Logger) -> Unit {
  logger.write_string(self.to_string())
}

///|
fn[T] parse_error(message : String, position : Pos) -> T raise ParseError {
  raise GraphQLParseError(message, position)
}

///|
/// Integer literal wrapper.
///
/// GraphQL integer literals are parsed as `Int64` so tooling can preserve the
/// full accepted input range before application-level coercion.
#derive(Eq, Debug)
pub(all) struct Number {
  value : Int64
}

///|
/// Return the parsed integer literal as `Int64`.
pub fn Number::as_int64(self : Number) -> Int64 {
  self.value
}

///|
/// GraphQL type reference used by variable, field, and input definitions.
#derive(Eq, Debug)
pub(all) enum GqlType {
  NamedType(String)
  ListType(GqlType)
  NonNullType(GqlType)
}

///|
/// GraphQL literal or variable value.
///
/// This representation preserves GraphQL-specific distinctions such as enum
/// values versus strings and variables versus their eventual runtime values.
#derive(Eq, Debug)
pub(all) enum Value {
  Variable(String)
  IntValue(Number)
  FloatValue(Double)
  StringValue(String)
  BooleanValue(Bool)
  NullValue
  EnumValue(String)
  ListValue(Array[Value])
  ObjectValue(Array[(String, Value)])
}

///|
/// GraphQL directive use with parsed arguments.
#derive(Eq, Debug)
pub(all) struct Directive {
  position : Pos
  name : String
  arguments : Array[(String, Value)]
}

///|
/// Parsed executable GraphQL document.
#derive(Eq, Debug)
pub(all) struct QueryDocument {
  definitions : Array[QueryDefinition]
}

///|
/// Top-level executable document definition.
#derive(Eq, Debug)
pub(all) enum QueryDefinition {
  OperationDefinition(OperationDefinition)
  FragmentDefinition(FragmentDefinition)
}

///|
/// GraphQL operation definition, including shorthand selection-set operations.
#derive(Eq, Debug)
pub(all) enum OperationDefinition {
  SelectionSetOperation(SelectionSet)
  QueryOperation(Query)
  MutationOperation(Mutation)
  SubscriptionOperation(Subscription)
}

///|
/// Named fragment definition.
#derive(Eq, Debug)
pub(all) struct FragmentDefinition {
  position : Pos
  name : String
  type_condition : TypeCondition
  directives : Array[Directive]
  selection_set : SelectionSet
}

///|
/// Parsed `query` operation.
#derive(Eq, Debug)
pub(all) struct Query {
  position : Pos
  name : String?
  variable_definitions : Array[VariableDefinition]
  directives : Array[Directive]
  selection_set : SelectionSet
}

///|
/// Parsed `mutation` operation.
#derive(Eq, Debug)
pub(all) struct Mutation {
  position : Pos
  name : String?
  variable_definitions : Array[VariableDefinition]
  directives : Array[Directive]
  selection_set : SelectionSet
}

///|
/// Parsed `subscription` operation.
#derive(Eq, Debug)
pub(all) struct Subscription {
  position : Pos
  name : String?
  variable_definitions : Array[VariableDefinition]
  directives : Array[Directive]
  selection_set : SelectionSet
}

///|
/// Non-empty selection set with start and end source positions.
#derive(Eq, Debug)
pub(all) struct SelectionSet {
  span : (Pos, Pos)
  items : Array[Selection]
}

///|
/// Variable declaration from an operation definition.
#derive(Eq, Debug)
pub(all) struct VariableDefinition {
  position : Pos
  name : String
  var_type : GqlType
  default_value : Value?
}

///|
/// GraphQL field, fragment spread, or inline fragment selection.
#derive(Eq, Debug)
pub(all) enum Selection {
  FieldSelection(Field)
  FragmentSpreadSelection(FragmentSpread)
  InlineFragmentSelection(InlineFragment)
}

///|
/// Field selection with optional alias, arguments, directives, and nested
/// selection set.
#derive(Eq, Debug)
pub(all) struct Field {
  position : Pos
  field_alias : String?
  name : String
  arguments : Array[(String, Value)]
  directives : Array[Directive]
  selection_set : SelectionSet
}

///|
/// Reference to a named fragment.
#derive(Eq, Debug)
pub(all) struct FragmentSpread {
  position : Pos
  fragment_name : String
  directives : Array[Directive]
}

///|
/// Fragment type condition.
#derive(Eq, Debug)
pub(all) enum TypeCondition {
  On(String)
}

///|
/// Inline fragment with optional type condition.
#derive(Eq, Debug)
pub(all) struct InlineFragment {
  position : Pos
  type_condition : TypeCondition?
  directives : Array[Directive]
  selection_set : SelectionSet
}

///|
/// Parsed GraphQL schema document.
#derive(Eq, Debug)
pub(all) struct SchemaDocument {
  definitions : Array[SchemaDefinition]
}

///|
/// Top-level SDL definition.
#derive(Eq, Debug)
pub(all) enum SchemaDefinition {
  SchemaDef(SchemaDefinitionData)
  TypeDef(TypeDefinition)
  TypeExt(TypeExtension)
  DirectiveDef(DirectiveDefinition)
}

///|
/// Explicit `schema { ... }` root operation mapping.
#derive(Eq, Debug)
pub(all) struct SchemaDefinitionData {
  position : Pos
  directives : Array[Directive]
  query : String?
  mutation : String?
  subscription : String?
}

///|
/// SDL type definition.
#derive(Eq, Debug)
pub(all) enum TypeDefinition {
  ScalarTypeDef(ScalarType)
  ObjectTypeDef(ObjectType)
  InterfaceTypeDef(InterfaceType)
  UnionTypeDef(UnionType)
  EnumTypeDef(EnumType)
  InputObjectTypeDef(InputObjectType)
}

///|
/// SDL type extension.
#derive(Eq, Debug)
pub(all) enum TypeExtension {
  ScalarTypeExt(ScalarTypeExtension)
  ObjectTypeExt(ObjectTypeExtension)
  InterfaceTypeExt(InterfaceTypeExtension)
  UnionTypeExt(UnionTypeExtension)
  EnumTypeExt(EnumTypeExtension)
  InputObjectTypeExt(InputObjectTypeExtension)
}

///|
/// SDL scalar type definition.
#derive(Eq, Debug)
pub(all) struct ScalarType {
  position : Pos
  description : String?
  name : String
  directives : Array[Directive]
}

///|
/// SDL scalar type extension.
#derive(Eq, Debug)
pub(all) struct ScalarTypeExtension {
  position : Pos
  name : String
  directives : Array[Directive]
}

///|
/// SDL object type definition.
#derive(Eq, Debug)
pub(all) struct ObjectType {
  position : Pos
  description : String?
  name : String
  implements_interfaces : Array[String]
  directives : Array[Directive]
  fields : Array[SchemaField]
}

///|
/// SDL object type extension.
#derive(Eq, Debug)
pub(all) struct ObjectTypeExtension {
  position : Pos
  name : String
  implements_interfaces : Array[String]
  directives : Array[Directive]
  fields : Array[SchemaField]
}

///|
/// SDL object or interface field definition.
#derive(Eq, Debug)
pub(all) struct SchemaField {
  position : Pos
  description : String?
  name : String
  arguments : Array[InputValue]
  field_type : GqlType
  directives : Array[Directive]
}

///|
/// SDL input field or argument definition.
#derive(Eq, Debug)
pub(all) struct InputValue {
  position : Pos
  description : String?
  name : String
  value_type : GqlType
  default_value : Value?
  directives : Array[Directive]
}

///|
/// SDL interface type definition.
#derive(Eq, Debug)
pub(all) struct InterfaceType {
  position : Pos
  description : String?
  name : String
  implements_interfaces : Array[String]
  directives : Array[Directive]
  fields : Array[SchemaField]
}

///|
/// SDL interface type extension.
#derive(Eq, Debug)
pub(all) struct InterfaceTypeExtension {
  position : Pos
  name : String
  implements_interfaces : Array[String]
  directives : Array[Directive]
  fields : Array[SchemaField]
}

///|
/// SDL union type definition.
#derive(Eq, Debug)
pub(all) struct UnionType {
  position : Pos
  description : String?
  name : String
  directives : Array[Directive]
  types : Array[String]
}

///|
/// SDL union type extension.
#derive(Eq, Debug)
pub(all) struct UnionTypeExtension {
  position : Pos
  name : String
  directives : Array[Directive]
  types : Array[String]
}

///|
/// SDL enum type definition.
#derive(Eq, Debug)
pub(all) struct EnumType {
  position : Pos
  description : String?
  name : String
  directives : Array[Directive]
  values : Array[EnumValue]
}

///|
/// SDL enum value definition.
#derive(Eq, Debug)
pub(all) struct EnumValue {
  position : Pos
  description : String?
  name : String
  directives : Array[Directive]
}

///|
/// SDL enum type extension.
#derive(Eq, Debug)
pub(all) struct EnumTypeExtension {
  position : Pos
  name : String
  directives : Array[Directive]
  values : Array[EnumValue]
}

///|
/// SDL input object type definition.
#derive(Eq, Debug)
pub(all) struct InputObjectType {
  position : Pos
  description : String?
  name : String
  directives : Array[Directive]
  fields : Array[InputValue]
}

///|
/// SDL input object type extension.
#derive(Eq, Debug)
pub(all) struct InputObjectTypeExtension {
  position : Pos
  name : String
  directives : Array[Directive]
  fields : Array[InputValue]
}

///|
/// GraphQL directive location.
#derive(Eq, Debug)
pub(all) enum DirectiveLocation {
  LocationQuery
  LocationMutation
  LocationSubscription
  LocationField
  LocationFragmentDefinition
  LocationFragmentSpread
  LocationInlineFragment
  LocationSchema
  LocationScalar
  LocationObject
  LocationFieldDefinition
  LocationArgumentDefinition
  LocationInterface
  LocationUnion
  LocationEnum
  LocationEnumValue
  LocationInputObject
  LocationInputFieldDefinition
  LocationVariableDefinition
}

///|
/// SDL directive definition.
#derive(Eq, Debug)
pub(all) struct DirectiveDefinition {
  position : Pos
  description : String?
  name : String
  arguments : Array[InputValue]
  repeatable : Bool
  locations : Array[DirectiveLocation]
}

///|
/// Return the canonical GraphQL spec name for a directive location.
pub fn DirectiveLocation::as_string(self : DirectiveLocation) -> String {
  match self {
    LocationQuery => "QUERY"
    LocationMutation => "MUTATION"
    LocationSubscription => "SUBSCRIPTION"
    LocationField => "FIELD"
    LocationFragmentDefinition => "FRAGMENT_DEFINITION"
    LocationFragmentSpread => "FRAGMENT_SPREAD"
    LocationInlineFragment => "INLINE_FRAGMENT"
    LocationSchema => "SCHEMA"
    LocationScalar => "SCALAR"
    LocationObject => "OBJECT"
    LocationFieldDefinition => "FIELD_DEFINITION"
    LocationArgumentDefinition => "ARGUMENT_DEFINITION"
    LocationInterface => "INTERFACE"
    LocationUnion => "UNION"
    LocationEnum => "ENUM"
    LocationEnumValue => "ENUM_VALUE"
    LocationInputObject => "INPUT_OBJECT"
    LocationInputFieldDefinition => "INPUT_FIELD_DEFINITION"
    LocationVariableDefinition => "VARIABLE_DEFINITION"
  }
}

///|
/// Return true when this location belongs to executable GraphQL documents.
pub fn DirectiveLocation::is_query(self : DirectiveLocation) -> Bool {
  match self {
    LocationQuery
    | LocationMutation
    | LocationSubscription
    | LocationField
    | LocationFragmentDefinition
    | LocationFragmentSpread
    | LocationInlineFragment => true
    LocationSchema
    | LocationScalar
    | LocationObject
    | LocationFieldDefinition
    | LocationArgumentDefinition
    | LocationInterface
    | LocationUnion
    | LocationEnum
    | LocationEnumValue
    | LocationInputObject
    | LocationInputFieldDefinition
    | LocationVariableDefinition => false
  }
}

///|
/// Return true when this location belongs to GraphQL SDL.
pub fn DirectiveLocation::is_schema(self : DirectiveLocation) -> Bool {
  !self.is_query()
}

///|
fn parse_directive_location(
  value : String,
  position : Pos,
) -> DirectiveLocation raise ParseError {
  match value {
    "QUERY" => LocationQuery
    "MUTATION" => LocationMutation
    "SUBSCRIPTION" => LocationSubscription
    "FIELD" => LocationField
    "FRAGMENT_DEFINITION" => LocationFragmentDefinition
    "FRAGMENT_SPREAD" => LocationFragmentSpread
    "INLINE_FRAGMENT" => LocationInlineFragment
    "SCHEMA" => LocationSchema
    "SCALAR" => LocationScalar
    "OBJECT" => LocationObject
    "FIELD_DEFINITION" => LocationFieldDefinition
    "ARGUMENT_DEFINITION" => LocationArgumentDefinition
    "INTERFACE" => LocationInterface
    "UNION" => LocationUnion
    "ENUM" => LocationEnum
    "ENUM_VALUE" => LocationEnumValue
    "INPUT_OBJECT" => LocationInputObject
    "INPUT_FIELD_DEFINITION" => LocationInputFieldDefinition
    "VARIABLE_DEFINITION" => LocationVariableDefinition
    _ => parse_error("invalid directive location \{value}", position)
  }
}

///|
/// Pretty-printer options for parsed query and schema documents.
#derive(Eq, Debug)
pub(all) struct Style {
  indent : Int32
  multiline_arguments : Bool
}

///|
/// Default formatting style: two-space indentation and inline arguments.
pub fn Style::default() -> Style {
  { indent: 2, multiline_arguments: false, }
}

///|
/// Return a copy of the style with a new indentation width.
pub fn Style::with_indent(self : Style, indent : Int32) -> Style {
  { ..self, indent, }
}

///|
/// Return a copy of the style with multiline argument formatting toggled.
pub fn Style::with_multiline_arguments(
  self : Style,
  multiline_arguments : Bool,
) -> Style {
  { ..self, multiline_arguments, }
}
