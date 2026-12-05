///|
/// Email address validation, RFC 5322 subset.
///
/// Rules: exactly one `@`, a non-empty local part and domain, no spaces,
/// no leading/trailing dot or consecutive dots in either part, a domain
/// with at least one dot whose last label (TLD) is at least 2 letters.
/// Local part allows letters, digits and `._%+-`; the domain allows
/// letters, digits, `.` and `-`, with no label starting or ending in `-`.
/// This is a practical subset, not a full RFC 5322 parser (quoted local
/// parts and IP-literal domains are rejected).

///|
pub fn validate_email(input : String) -> Validation {
  let chars = chars_of(input)
  if chars.length() == 0 {
    return validation_err(Reason::Empty, "email address is empty")
  }
  let mut at_count = 0
  let mut at_pos = -1
  let mut i = 0
  while i < chars.length() {
    if chars[i] == '@' {
      at_count += 1
      at_pos = i
    }
    if chars[i] == ' ' {
      return validation_err(
        Reason::BadCharacter,
        "email must not contain spaces",
      )
    }
    i += 1
  }
  if at_count != 1 {
    return validation_err(Reason::BadFormat, "email must contain exactly one @")
  }
  if at_pos == 0 {
    return validation_err(Reason::BadFormat, "local part must not be empty")
  }
  if at_pos == chars.length() - 1 {
    return validation_err(Reason::BadFormat, "domain must not be empty")
  }
  if !valid_local_part(chars, 0, at_pos) {
    return validation_err(Reason::BadFormat, "local part is not valid")
  }
  if !valid_domain(chars, at_pos + 1, chars.length()) {
    return validation_err(Reason::BadFormat, "domain is not valid")
  }
  validation_ok()
}

///|
/// True when the input is a valid email address under these rules.
pub fn is_email(input : String) -> Bool {
  validate_email(input).valid
}

///|
/// Local part: letters, digits, `._%+-`; no leading/trailing dot,
/// no consecutive dots.
fn valid_local_part(chars : Array[Char], start : Int32, end : Int32) -> Bool {
  if chars[start] == '.' || chars[end - 1] == '.' {
    return false
  }
  let mut i = start
  while i < end {
    let c = chars[i]
    let ok = (c.is_ascii_alphabetic() || c.is_ascii_digit()) ||
      c == '.' ||
      c == '_' ||
      c == '%' ||
      c == '+' ||
      c == '-'
    if !ok {
      return false
    }
    if c == '.' && i + 1 < end && chars[i + 1] == '.' {
      return false
    }
    i += 1
  }
  true
}

///|
/// Domain: at least one dot, labels of letters/digits/hyphens not
/// starting or ending with a hyphen, TLD at least 2 letters.
fn valid_domain(chars : Array[Char], start : Int32, end : Int32) -> Bool {
  if chars[start] == '.' || chars[start] == '-' {
    return false
  }
  if chars[end - 1] == '.' || chars[end - 1] == '-' {
    return false
  }
  let mut has_dot = false
  let mut label_start = start
  let mut last_dot = -1
  let mut i = start
  while i < end {
    let c = chars[i]
    if c == '.' {
      has_dot = true
      last_dot = i
      if i == label_start {
        return false
      }
      if chars[i - 1] == '-' {
        return false
      }
      label_start = i + 1
    } else if !((c.is_ascii_alphabetic() || c.is_ascii_digit()) || c == '-') {
      return false
    }
    i += 1
  }
  if !has_dot {
    return false
  }
  if chars[label_start] == '-' {
    return false
  }
  // TLD: from the last dot to the end, at least 2 letters.
  let tld_start = last_dot + 1
  if end - tld_start < 2 {
    return false
  }
  let mut j = tld_start
  while j < end {
    if !chars[j].is_ascii_alphabetic() {
      return false
    }
    j += 1
  }
  true
}
