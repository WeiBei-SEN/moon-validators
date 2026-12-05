///|
/// Chinese mobile phone number validation.
///
/// Rules: exactly 11 digits, starting with `1`, second digit 3-9.
/// The `hint` is a carrier *segment* hint based only on the first three
/// digits (for example 134-139 is a China Mobile segment). Number
/// portability means a segment hint is not an authoritative carrier
/// lookup, and the README says so.

///|
pub fn validate_mobile(input : String) -> Validation {
  let chars = chars_of(input)
  if chars.length() == 0 {
    return validation_err(Reason::Empty, "mobile number is empty")
  }
  if chars.length() != 11 {
    return validation_err(
      Reason::WrongLength,
      "mobile number must be 11 digits, got " + chars.length().to_string(),
    )
  }
  if !all_digits(chars, 0, 11) {
    return validation_err(
      Reason::BadCharacter,
      "mobile number must be all digits",
    )
  }
  if chars[0] != '1' {
    return validation_err(Reason::BadPrefix, "mobile number must start with 1")
  }
  let second = chars[1]
  if second < '3' || second > '9' {
    return validation_err(Reason::BadPrefix, "the second digit must be 3-9")
  }
  validation_ok(hint=mobile_segment_hint(chars))
}

///|
/// True when the input is a valid Chinese mobile number.
pub fn is_mobile(input : String) -> Bool {
  validate_mobile(input).valid
}

///|
/// Carrier segment hint from the first three digits, or "" when unknown.
/// Segment only: it does not account for number portability.
fn mobile_segment_hint(chars : Array[Char]) -> String {
  let prefix = digits_to_int(chars, 0, 3)
  match prefix {
    134
    | 135
    | 136
    | 137
    | 138
    | 139
    | 150
    | 151
    | 152
    | 157
    | 158
    | 159
    | 182
    | 183
    | 184
    | 187
    | 188
    | 198 => "China Mobile segment"
    130 | 131 | 132 | 155 | 156 | 185 | 186 | 175 | 176 | 166 =>
      "China Unicom segment"
    133 | 149 | 153 | 180 | 181 | 189 | 199 => "China Telecom segment"
    192 | 193 | 195 | 197 => "China Broadnet segment"
    _ => ""
  }
}
