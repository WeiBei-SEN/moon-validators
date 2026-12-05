///|
/// Shared helpers for the validators. All helpers are pure: they take
/// characters in and return plain values, with no I/O, so the library
/// works identically on wasm, js and native targets.

///|
fn chars_of(input : String) -> Array[Char] {
  input.to_array()
}

///|
/// Numeric value of an ASCII digit character, or -1 when it is not a digit.
fn digit_value(c : Char) -> Int32 {
  if c.is_ascii_digit() {
    c.to_int() - '0'.to_int()
  } else {
    -1
  }
}

///|
/// True when every character in `chars[start..end]` is an ASCII digit.
fn all_digits(chars : Array[Char], start : Int32, end : Int32) -> Bool {
  let mut i = start
  while i < end {
    if !chars[i].is_ascii_digit() {
      return false
    }
    i += 1
  }
  true
}

///|
/// Parse the decimal number formed by `chars[start..start+len]`.
/// Callers must check the range is all digits first.
fn digits_to_int(chars : Array[Char], start : Int32, len : Int32) -> Int32 {
  let mut value = 0
  let mut i = 0
  while i < len {
    value = value * 10 + digit_value(chars[start + i])
    i += 1
  }
  value
}

///|
/// True for a Gregorian leap year.
fn is_leap_year(year : Int32) -> Bool {
  (year % 4 == 0 && year % 100 != 0) || year % 400 == 0
}

///|
/// Days in a month for the given year (February depends on leap years).
fn days_in_month(year : Int32, month : Int32) -> Int32 {
  match month {
    1 | 3 | 5 | 7 | 8 | 10 | 12 => 31
    4 | 6 | 9 | 11 => 30
    2 => if is_leap_year(year) { 29 } else { 28 }
    _ => 0
  }
}

///|
/// True when year/month/day form a real calendar date.
/// Year must be in 1900..=2099, which covers every ID card in use.
fn valid_date(year : Int32, month : Int32, day : Int32) -> Bool {
  year >= 1900 &&
  year <= 2099 &&
  month >= 1 &&
  month <= 12 &&
  day >= 1 &&
  day <= days_in_month(year, month)
}

///|
/// Format a date as `YYYY-MM-DD`, zero-padded.
fn format_date(year : Int32, month : Int32, day : Int32) -> String {
  let month_str = if month < 10 {
    "0" + month.to_string()
  } else {
    month.to_string()
  }
  let day_str = if day < 10 { "0" + day.to_string() } else { day.to_string() }
  year.to_string() + "-" + month_str + "-" + day_str
}

///|
/// Remove every occurrence of the given characters from a string,
/// returning the cleaned characters (e.g. strip `-` and spaces from ISBNs).
fn strip_chars(input : String, unwanted : Array[Char]) -> Array[Char] {
  let chars = chars_of(input)
  let cleaned : Array[Char] = []
  let mut i = 0
  while i < chars.length() {
    let c = chars[i]
    let mut skip = false
    let mut j = 0
    while j < unwanted.length() {
      if c == unwanted[j] {
        skip = true
      }
      j += 1
    }
    if !skip {
      cleaned.push(c)
    }
    i += 1
  }
  cleaned
}
