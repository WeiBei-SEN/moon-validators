///|
/// Blackbox tests for email validation.

///|
test "email simple address is valid" {
  assert_true(@moon-validators.is_email("hello@example.com"))
}

///|
test "email subdomain and plus tag are valid" {
  assert_true(@moon-validators.is_email("first.last+tag@sub.example.co.uk"))
}

///|
test "email short two-letter tld is valid" {
  assert_true(@moon-validators.is_email("a@b.co"))
}

///|
test "email empty input" {
  let result = @moon-validators.validate_email("")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "Empty")
}

///|
test "email missing at sign" {
  let result = @moon-validators.validate_email("helloexample.com")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadFormat")
}

///|
test "email two at signs" {
  let result = @moon-validators.validate_email("hello@@example.com")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadFormat")
}

///|
test "email empty local part" {
  let result = @moon-validators.validate_email("@example.com")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadFormat")
}

///|
test "email empty domain" {
  let result = @moon-validators.validate_email("hello@")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadFormat")
}

///|
test "email space inside is rejected" {
  let result = @moon-validators.validate_email("hello@exam ple.com")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadCharacter")
}

///|
test "email domain without dot" {
  let result = @moon-validators.validate_email("hello@example")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadFormat")
}

///|
test "email one-letter tld is rejected" {
  let result = @moon-validators.validate_email("hello@example.c")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadFormat")
}

///|
test "email numeric tld is rejected" {
  let result = @moon-validators.validate_email("hello@example.12")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadFormat")
}

///|
test "email consecutive dots in local part" {
  let result = @moon-validators.validate_email("he..llo@example.com")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadFormat")
}

///|
test "email leading dot in local part" {
  let result = @moon-validators.validate_email(".hello@example.com")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadFormat")
}

///|
test "email domain label starting with hyphen" {
  let result = @moon-validators.validate_email("hello@-example.com")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadFormat")
}

///|
test "email domain label ending with hyphen" {
  let result = @moon-validators.validate_email("hello@example-.com")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadFormat")
}
