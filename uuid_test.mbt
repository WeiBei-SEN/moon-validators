///|
/// Blackbox tests for UUID validation.

///|
test "uuid version 4 is valid" {
  let result = @moon-validators.validate_uuid(
    "550e8400-e29b-41d4-a716-446655440000",
  )
  assert_true(result.valid)
  assert_true(result.hint == "version 4, RFC 4122 variant")
}

///|
test "uuid uppercase hex is valid" {
  assert_true(@moon-validators.is_uuid("550E8400-E29B-41D4-A716-446655440000"))
}

///|
test "uuid version 1 is valid" {
  assert_true(@moon-validators.is_uuid("6ba7b810-9dad-11d1-80b4-00c04fd430c8"))
}

///|
test "uuid empty input" {
  let result = @moon-validators.validate_uuid("")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "Empty")
}

///|
test "uuid without hyphens is too short" {
  let result = @moon-validators.validate_uuid(
    "550e8400e29b41d4a716446655440000",
  )
  assert_true(!result.valid)
  assert_true(result.reason.name() == "WrongLength")
}

///|
test "uuid too short" {
  let result = @moon-validators.validate_uuid(
    "550e8400-e29b-41d4-a716-44665544000",
  )
  assert_true(!result.valid)
  assert_true(result.reason.name() == "WrongLength")
}

///|
test "uuid too long" {
  let result = @moon-validators.validate_uuid(
    "550e8400-e29b-41d4-a716-4466554400000",
  )
  assert_true(!result.valid)
  assert_true(result.reason.name() == "WrongLength")
}

///|
test "uuid hyphen in wrong place" {
  let result = @moon-validators.validate_uuid(
    "550e8400e-29b-41d4-a716-446655440000",
  )
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadFormat")
}

///|
test "uuid non-hex character is rejected" {
  let result = @moon-validators.validate_uuid(
    "550e8400-e29b-41d4-a716-44665544000g",
  )
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadCharacter")
}
