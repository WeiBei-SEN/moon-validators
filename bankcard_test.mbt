///|
/// Blackbox tests for bank card (Luhn) validation.

///|
test "bankcard Visa test number is valid" {
  let result = @moon-validators.validate_bankcard("4111111111111111")
  assert_true(result.valid)
  assert_true(result.hint == "Visa")
}

///|
test "bankcard Mastercard test number is valid" {
  let result = @moon-validators.validate_bankcard("5500005555555559")
  assert_true(result.valid)
  assert_true(result.hint == "Mastercard")
}

///|
test "bankcard UnionPay number is valid" {
  let result = @moon-validators.validate_bankcard("6222020200001234562")
  assert_true(result.valid)
  assert_true(result.hint == "UnionPay")
}

///|
test "bankcard bad Luhn is rejected" {
  let result = @moon-validators.validate_bankcard("4111111111111112")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadChecksum")
}

///|
test "bankcard UnionPay bad Luhn is rejected" {
  let result = @moon-validators.validate_bankcard("6222020200001234563")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadChecksum")
}

///|
test "bankcard empty input" {
  let result = @moon-validators.validate_bankcard("")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "Empty")
}

///|
test "bankcard too short" {
  let result = @moon-validators.validate_bankcard("411111111111")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "WrongLength")
}

///|
test "bankcard too long" {
  let result = @moon-validators.validate_bankcard("41111111111111111111")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "WrongLength")
}

///|
test "bankcard letter inside is rejected" {
  let result = @moon-validators.validate_bankcard("4111a11111111111")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadCharacter")
}

///|
test "is_bankcard true and false" {
  assert_true(@moon-validators.is_bankcard("4111111111111111"))
  assert_true(!@moon-validators.is_bankcard("4111111111111112"))
}
