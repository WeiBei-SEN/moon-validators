///|
/// ISBN-10 and ISBN-13 validation.
///
/// Hyphens and spaces are tolerated and ignored. After cleaning, the
/// input must be 10 or 13 characters long.
/// - ISBN-10: first 9 characters digits, last digit or `X`; the weighted
///   sum (10..1) must be a multiple of 11.
/// - ISBN-13: all 13 digits; the alternating 1/3 weighted sum must be
///   a multiple of 10.
/// The `hint` is `ISBN-10` or `ISBN-13`.

///|
pub fn validate_isbn(input : String) -> Validation {
  let cleaned = strip_chars(input, ['-', ' '])
  if cleaned.length() == 0 {
    return validation_err(Reason::Empty, "isbn is empty")
  }
  if cleaned.length() == 10 {
    return validate_isbn10(cleaned)
  }
  if cleaned.length() == 13 {
    return validate_isbn13(cleaned)
  }
  validation_err(
    Reason::WrongLength,
    "isbn must be 10 or 13 characters after removing hyphens, got " +
    cleaned.length().to_string(),
  )
}

///|
/// True when the input is a valid ISBN-10 or ISBN-13.
pub fn is_isbn(input : String) -> Bool {
  validate_isbn(input).valid
}

///|
fn validate_isbn10(chars : Array[Char]) -> Validation {
  if !all_digits(chars, 0, 9) {
    return validation_err(
      Reason::BadCharacter,
      "the first 9 characters of an isbn-10 must be digits",
    )
  }
  let last = chars[9]
  if !(last.is_ascii_digit() || last == 'X' || last == 'x') {
    return validation_err(
      Reason::BadCharacter,
      "the last character of an isbn-10 must be a digit or X",
    )
  }
  let mut total = 0
  let mut i = 0
  while i < 9 {
    total += digit_value(chars[i]) * (10 - i)
    i += 1
  }
  if last == 'X' || last == 'x' {
    total += 10
  } else {
    total += digit_value(last)
  }
  if total % 11 != 0 {
    return validation_err(
      Reason::BadChecksum,
      "isbn-10 checksum does not match",
    )
  }
  validation_ok(hint="ISBN-10")
}

///|
fn validate_isbn13(chars : Array[Char]) -> Validation {
  if !all_digits(chars, 0, 13) {
    return validation_err(Reason::BadCharacter, "an isbn-13 must be all digits")
  }
  let mut total = 0
  let mut i = 0
  while i < 13 {
    let weight = if i % 2 == 0 { 1 } else { 3 }
    total += digit_value(chars[i]) * weight
    i += 1
  }
  if total % 10 != 0 {
    return validation_err(
      Reason::BadChecksum,
      "isbn-13 checksum does not match",
    )
  }
  validation_ok(hint="ISBN-13")
}
