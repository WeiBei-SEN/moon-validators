///|
/// Blackbox tests for Chinese ID card validation.
/// Run `moon test` to execute them.

///|
test "idcard valid 18-digit example" {
  let result = @moon-validators.validate_idcard("11010519491231002X")
  assert_true(result.valid)
  assert_true(result.reason.name() == "Valid")
  assert_true(result.hint == "1949-12-31")
}

///|
test "idcard lowercase x is accepted" {
  assert_true(@moon-validators.is_idcard("11010519491231002x"))
}

///|
test "idcard leap day 2024-02-29 is valid" {
  let result = @moon-validators.validate_idcard("110105202402290011")
  assert_true(result.valid)
  assert_true(result.hint == "2024-02-29")
}

///|
test "idcard 2023-02-29 is not a real date" {
  let result = @moon-validators.validate_idcard("110105202302290011")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadDate")
}

///|
test "idcard 2023-02-30 is not a real date" {
  let result = @moon-validators.validate_idcard("110105202302300011")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadDate")
}

///|
test "idcard bad checksum is rejected" {
  let result = @moon-validators.validate_idcard("110105194912310021")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadChecksum")
}

///|
test "idcard empty input" {
  let result = @moon-validators.validate_idcard("")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "Empty")
}

///|
test "idcard wrong length" {
  let result = @moon-validators.validate_idcard("11010519491231002")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "WrongLength")
}

///|
test "idcard non-digit in area code" {
  let result = @moon-validators.validate_idcard("11010A19491231002X")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadCharacter")
}

///|
test "idcard bad last character" {
  let result = @moon-validators.validate_idcard("11010519491231002Y")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadCharacter")
}

///|
test "idcard area code starting with 0" {
  let result = @moon-validators.validate_idcard("01010519491231002X")
  assert_true(!result.valid)
  assert_true(result.reason.name() == "BadPrefix")
}

///|
test "idcard valid 15-digit number" {
  let result = @moon-validators.validate_idcard("110105491231002")
  assert_true(result.valid)
  assert_true(result.hint == "1949-12-31")
}

///|
test "idcard 15-digit converts to 18-digit" {
  let converted = @moon-validators.idcard_to_18("110105491231002")
  assert_true(converted == Some("11010519491231002X"))
}

///|
test "idcard 18-digit converts to itself" {
  let converted = @moon-validators.idcard_to_18("11010519491231002X")
  assert_true(converted == Some("11010519491231002X"))
}

///|
test "idcard invalid input does not convert" {
  let converted = @moon-validators.idcard_to_18("110105194912310021")
  assert_true(converted == None)
}

///|
test "idcard 15-digit with bad date does not convert" {
  let converted = @moon-validators.idcard_to_18("110105490230002")
  assert_true(converted == None)
}
