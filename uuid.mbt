///|
/// UUID validation (hyphenated 8-4-4-4-12 form).
///
/// Rules: exactly 36 characters, hyphens at positions 8, 13, 18 and 23,
/// every other character a hexadecimal digit. The `hint` reports the
/// version digit (the first character of the third group) and the variant
/// nibble when they are present, e.g. `version 4, variant 8-b`.
/// Uppercase and lowercase hex are both accepted.

///|
pub fn validate_uuid(input : String) -> Validation {
  let chars = chars_of(input)
  if chars.length() == 0 {
    return validation_err(Reason::Empty, "uuid is empty")
  }
  if chars.length() != 36 {
    return validation_err(
      Reason::WrongLength,
      "uuid must be 36 characters, got " + chars.length().to_string(),
    )
  }
  let hyphen_positions : Array[Int32] = [8, 13, 18, 23]
  let mut i = 0
  while i < 36 {
    let mut is_hyphen_pos = false
    let mut j = 0
    while j < hyphen_positions.length() {
      if i == hyphen_positions[j] {
        is_hyphen_pos = true
      }
      j += 1
    }
    if is_hyphen_pos {
      if chars[i] != '-' {
        return validation_err(
          Reason::BadFormat,
          "uuid must have hyphens at positions 8, 13, 18 and 23",
        )
      }
    } else if !chars[i].is_ascii_hexdigit() {
      return validation_err(
        Reason::BadCharacter,
        "uuid characters must be hexadecimal digits or hyphens",
      )
    }
    i += 1
  }
  let version = chars[14]
  let variant = chars[19]
  let hint = if variant == '8' ||
    variant == '9' ||
    variant == 'a' ||
    variant == 'b' ||
    variant == 'A' ||
    variant == 'B' {
    "version " + String::from_array([version]) + ", RFC 4122 variant"
  } else {
    "version " + String::from_array([version])
  }
  validation_ok(hint~)
}

///|
/// True when the input is a valid hyphenated UUID.
pub fn is_uuid(input : String) -> Bool {
  validate_uuid(input).valid
}
