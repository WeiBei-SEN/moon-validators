///|
/// Bank card number validation with the Luhn checksum.
///
/// Rules: 13-19 digits, all digits, and the Luhn checksum must pass
/// (double every second digit from the right, subtract 9 when the
/// doubled value exceeds 9, and the total must be a multiple of 10).
/// The `hint` names a card scheme only when the prefix is unambiguous
/// (`4` Visa, `5` Mastercard, `62` UnionPay); anything else gets no hint.
/// A passing Luhn check proves the number is well-formed, not that the
/// card exists or belongs to anyone.
///|
pub fn validate_bankcard(input : String) -> Validation {
  let chars = chars_of(input)
  if chars.length() == 0 {
    return validation_err(Reason::Empty, "bank card number is empty")
  }
  if chars.length() < 13 || chars.length() > 19 {
    return validation_err(
      Reason::WrongLength,
      "bank card number must be 13-19 digits, got " +
      chars.length().to_string(),
    )
  }
  if !all_digits(chars, 0, chars.length()) {
    return validation_err(
      Reason::BadCharacter,
      "bank card number must be all digits",
    )
  }
  if !luhn_passes(chars) {
    return validation_err(Reason::BadChecksum, "Luhn checksum does not match")
  }
  validation_ok(hint=bankcard_scheme_hint(chars))
}

///|
/// True when the input is a well-formed bank card number (Luhn passes).
pub fn is_bankcard(input : String) -> Bool {
  validate_bankcard(input).valid
}

///|
/// Luhn checksum over the digit characters.
fn luhn_passes(chars : Array[Char]) -> Bool {
  let mut total = 0
  let mut i = chars.length() - 1
  let mut double_next = false
  while i >= 0 {
    let mut digit = digit_value(chars[i])
    if double_next {
      digit *= 2
      if digit > 9 {
        digit -= 9
      }
    }
    total += digit
    double_next = !double_next
    i -= 1
  }
  total % 10 == 0
}

///|
/// Card scheme hint from the prefix, or "" when unknown.
fn bankcard_scheme_hint(chars : Array[Char]) -> String {
  if chars[0] == '4' {
    "Visa"
  } else if chars[0] == '5' {
    "Mastercard"
  } else if chars.length() >= 2 && chars[0] == '6' && chars[1] == '2' {
    "UnionPay"
  } else {
    ""
  }
}
