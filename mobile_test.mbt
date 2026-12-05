///|
/// Blackbox tests for Chinese mobile number validation.

///|
test "mobile 138 number is valid with Mobile hint" {
  let result = @moon-validators.validate_mobile("13800138000")
  assert_true(result.valid)
  assert_true(result.hint == "China Mobile segment")
}

///|
test "mobile 199 number is valid with Telecom hint" {
  let result = @moon-validators.validate_mobile("19912345678")
  assert_true(result.valid)
  assert_true(result.hint == "China Telecom segment")
}

///|
test "mobile 166 number is valid with Unicom hint" {
  let result = @moon-validators.validate_mobile("16612345678")
  assert_true(result.valid)
  assert_true(result.hint == "China Unicom segment")
}

///|
test "mobile 192 number is valid with Broadnet hint" {
  let result = @moon-validators.validate_mobile("19212345678")
  assert_true(result.valid)
  assert_true(result.hint == "China Broadnet segment")
}

///|
test "mobile empty input" {
  let result = @moon-validators.validate_mobile("")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "Empty")
}

///|
test "mobile too short" {
  let result = @moon-validators.validate_mobile("1380013800")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "WrongLength")
}

///|
test "mobile too long" {
  let result = @moon-validators.validate_mobile("138001380000")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "WrongLength")
}

///|
test "mobile not starting with 1" {
  let result = @moon-validators.validate_mobile("23800138000")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadPrefix")
}

///|
test "mobile second digit 2 is rejected" {
  let result = @moon-validators.validate_mobile("12800138000")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadPrefix")
}

///|
test "mobile letter inside is rejected" {
  let result = @moon-validators.validate_mobile("13800a38000")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadCharacter")
}

///|
test "is_mobile true and false" {
  assert_true(@moon-validators.is_mobile("13800138000"))
  assert_true(!@moon-validators.is_mobile("1380013800"))
}
