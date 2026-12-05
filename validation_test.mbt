///|
/// Blackbox tests for the shared Validation result type.

///|
test "validation describe valid with hint" {
  let result = @moon-validators.validate_mobile("13800138000")
  assert_true(result.is_valid())
  assert_true(result.describe() == "valid: China Mobile segment")
}

///|
test "validation describe valid without hint" {
  let result = @moon-validators.validate_email("hello@example.com")
  assert_true(result.is_valid())
  assert_true(result.describe() == "valid")
}

///|
test "validation describe invalid with reason and detail" {
  let result = @moon-validators.validate_bankcard("4111111111111112")
  assert_true(!result.is_valid())
  assert_true(
    result.describe() == "invalid (BadChecksum): Luhn checksum does not match",
  )
}

///|
test "validation describe invalid idcard" {
  let result = @moon-validators.validate_idcard("110105194912310021")
  assert_true(
    result.describe() == "invalid (BadChecksum): checksum does not match",
  )
}

///|
test "validation_ok and validation_err constructors" {
  let ok = @moon-validators.validation_ok()
  assert_true(ok.valid)
  assert_true(ok.reason.name() == "Valid")
  // Reason values come from validator results; they cannot be
  // constructed directly from a blackbox test.
  let empty_reason = @moon-validators.validate_idcard("").reason
  let err = @moon-validators.validation_err(empty_reason, "empty")
  assert_true(!err.valid)
  assert_true(err.reason.name() == "Empty")
  assert_true(err.detail == "empty")
}
