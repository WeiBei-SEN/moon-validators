///|
/// Chinese resident identity card (身份证) validation, GB 11643.
///
/// - 18-digit: 6-digit area code + 8-digit birth date (YYYYMMDD) +
///   3-digit sequence + 1 check character. The check character is computed
///   from weights [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]
///   and the mapping "10X98765432" over the weighted sum modulo 11.
/// - 15-digit (pre-1999): 6-digit area + 6-digit birth date (YYMMDD) +
///   3-digit sequence. It is accepted as valid and can be converted to
///   the 18-digit form (century 19 is assumed).
///
/// This validator checks format, the real-calendar birth date and the
/// checksum. It does not check the area code against a province table:
/// any 6 digits with a non-zero first digit are accepted, so a made-up
/// area code is not rejected here. The `hint` of a valid result is the
/// birth date as `YYYY-MM-DD`.

///|
fn idcard_check_char(first17 : Array[Char]) -> Char {
  let weights : Array[Int32] = [
    7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2,
  ]
  let check_chars : Array[Char] = [
    '1', '0', 'X', '9', '8', '7', '6', '5', '4', '3', '2',
  ]
  let mut total = 0
  let mut i = 0
  while i < 17 {
    total += digit_value(first17[i]) * weights[i]
    i += 1
  }
  check_chars[total % 11]
}

///|
/// Validate an 18-digit or 15-digit Chinese ID card number.
pub fn validate_idcard(input : String) -> Validation {
  let chars = chars_of(input)
  if chars.length() == 0 {
    return validation_err(Reason::Empty, "id card number is empty")
  }
  if chars.length() == 15 {
    return validate_idcard_15(chars)
  }
  if chars.length() != 18 {
    return validation_err(
      Reason::WrongLength,
      "id card number must be 15 or 18 characters, got " +
      chars.length().to_string(),
    )
  }
  if chars[0] == '0' {
    return validation_err(Reason::BadPrefix, "area code must not start with 0")
  }
  if !all_digits(chars, 0, 6) {
    return validation_err(Reason::BadCharacter, "area code must be 6 digits")
  }
  if !all_digits(chars, 6, 17) {
    return validation_err(
      Reason::BadCharacter,
      "the first 17 characters must be digits",
    )
  }
  let last = chars[17]
  if !(last.is_ascii_digit() || last == 'X' || last == 'x') {
    return validation_err(
      Reason::BadCharacter,
      "the last character must be a digit or X",
    )
  }
  let year = digits_to_int(chars, 6, 4)
  let month = digits_to_int(chars, 10, 2)
  let day = digits_to_int(chars, 12, 2)
  if !valid_date(year, month, day) {
    return validation_err(
      Reason::BadDate,
      "birth date is not a real calendar date",
    )
  }
  if idcard_check_char(chars) != last &&
    !(last == 'x' && idcard_check_char(chars) == 'X') {
    return validation_err(Reason::BadChecksum, "checksum does not match")
  }
  validation_ok(hint=format_date(year, month, day))
}

///|
/// Validate a 15-digit ID card number (helper for `validate_idcard`).
fn validate_idcard_15(chars : Array[Char]) -> Validation {
  if chars[0] == '0' {
    return validation_err(Reason::BadPrefix, "area code must not start with 0")
  }
  if !all_digits(chars, 0, 15) {
    return validation_err(
      Reason::BadCharacter,
      "15-digit id must be all digits",
    )
  }
  let year = 1900 + digits_to_int(chars, 6, 2)
  let month = digits_to_int(chars, 8, 2)
  let day = digits_to_int(chars, 10, 2)
  if !valid_date(year, month, day) {
    return validation_err(
      Reason::BadDate,
      "birth date is not a real calendar date",
    )
  }
  validation_ok(hint=format_date(year, month, day))
}

///|
/// True when the input is a valid 15-digit or 18-digit ID card number.
pub fn is_idcard(input : String) -> Bool {
  validate_idcard(input).valid
}

///|
/// Convert a 15-digit ID card number to its 18-digit form, or `None`
/// when the input is not a valid 15-digit number. The 18-digit form
/// inserts the century `19` after the area code and appends the
/// GB 11643 check character. An 18-digit input is returned unchanged
/// when it is already valid.
pub fn idcard_to_18(input : String) -> String? {
  let chars = chars_of(input)
  if chars.length() == 18 && validate_idcard(input).valid {
    return Some(input)
  }
  if chars.length() != 15 || !validate_idcard(input).valid {
    return None
  }
  let expanded : Array[Char] = []
  let mut i = 0
  while i < 6 {
    expanded.push(chars[i])
    i += 1
  }
  expanded.push('1')
  expanded.push('9')
  while i < 15 {
    expanded.push(chars[i])
    i += 1
  }
  expanded.push(idcard_check_char(expanded))
  Some(String::from_array(expanded))
}
