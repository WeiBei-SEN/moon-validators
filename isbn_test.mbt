///|
/// Blackbox tests for ISBN-10 and ISBN-13 validation.

///|
test "isbn-13 with hyphens is valid" {
  let result = @moon-validators.validate_isbn("978-7-111-55776-0")
  assert_true(result.valid)
  assert_true(result.hint == "ISBN-13")
}

///|
test "isbn-13 without hyphens is valid" {
  assert_true(@moon-validators.is_isbn("9787111557760"))
}

///|
test "isbn-13 classic example is valid" {
  assert_true(@moon-validators.is_isbn("9780306406157"))
}

///|
test "isbn-10 with hyphens is valid" {
  let result = @moon-validators.validate_isbn("0-306-40615-2")
  assert_true(result.valid)
  assert_true(result.hint == "ISBN-10")
}

///|
test "isbn-10 without hyphens is valid" {
  assert_true(@moon-validators.is_isbn("0306406152"))
}

///|
test "isbn-10 ending in X is valid" {
  assert_true(@moon-validators.is_isbn("0-8044-2957-X"))
}

///|
test "isbn-13 bad checksum is rejected" {
  let result = @moon-validators.validate_isbn("978-7-111-55776-1")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadChecksum")
}

///|
test "isbn-10 bad checksum is rejected" {
  let result = @moon-validators.validate_isbn("0-306-40615-3")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadChecksum")
}

///|
test "isbn empty input" {
  let result = @moon-validators.validate_isbn("")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "Empty")
}

///|
test "isbn wrong length after cleaning" {
  let result = @moon-validators.validate_isbn("978-7-111-55776")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "WrongLength")
}

///|
test "isbn-13 letter inside is rejected" {
  let result = @moon-validators.validate_isbn("978-7-111-5577A-0")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadCharacter")
}

///|
test "isbn-10 bad last character is rejected" {
  let result = @moon-validators.validate_isbn("0-306-40615-Y")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadCharacter")
}
