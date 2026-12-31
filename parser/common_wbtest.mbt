///|
let common_test_pos : Pos = { line: 1, column: 1, }

///|
fn quoted_block(input : String) -> String {
  "\"\"\"" + input + "\"\"\""
}

///|
test "number from int and to int64 conversion" {
  assert_eq(Number::{ value: (1).to_int64(), }.as_int64(), (1).to_int64())
  assert_eq(Number::{ value: (584).to_int64(), }.as_int64(), (584).to_int64())
  assert_eq(
    Number::{ value: (-2147483648).to_int64(), }.as_int64(),
    (-2147483648).to_int64(),
  )
  assert_eq(
    Number::{ value: (2147483647).to_int64(), }.as_int64(),
    (2147483647).to_int64(),
  )
}

///|
test "unquote unicode string" {
  assert_eq(unquote_string("\"\\u0009\"", common_test_pos), "\u{0009}")
  assert_eq(unquote_string("\"\\u000A\"", common_test_pos), "\u{000A}")
  assert_eq(unquote_string("\"\\u000D\"", common_test_pos), "\u{000D}")
  assert_eq(unquote_string("\"\\u0020\"", common_test_pos), "\u{0020}")
  assert_eq(unquote_string("\"\\uFFFF\"", common_test_pos), "\u{FFFF}")
  assert_eq(
    unquote_string("\"\\u0009 hello \\u000A there\"", common_test_pos),
    "\u{0009} hello \u{000A} there",
  )
}

///|
test "block string leading and trailing empty lines" {
  let block = quoted_block(
    "   \n\n  Hello,\n    World!\n\n  Yours,\n    GraphQL.\n\n\n",
  )
  assert_eq(
    unquote_block_string(block),
    "Hello,\n  World!\n\nYours,\n  GraphQL.",
  )
}

///|
test "block string indent" {
  let block = quoted_block("Hello   \n\n  Hello,\n    World!\n")
  assert_eq(unquote_block_string(block), "Hello   \n\nHello,\n  World!")
}

///|
test "block string escaping" {
  let block = quoted_block("\\\"\"\"")
  assert_eq(unquote_block_string(block), "\"\"\"")
}

///|
test "block string empty" {
  assert_eq(unquote_block_string(quoted_block("")), "")
  assert_eq(unquote_block_string(quoted_block("   \n\t\n")), "")
}

///|
test "unicode escape rejects surrogate pairs across fixed-width hex boundary" {
  for source in ["\"\\u123😀a\"", "\"\\u12😀ab\""] {
    try unquote_string(source, common_test_pos) catch {
      _ => ()
    } noraise {
      _ => fail("expected invalid Unicode escape")
    }
  }
}
