///|
/// Shared result type for every validator in this library.
///
/// A validator never panics on bad input: it always returns a
/// `Validation` describing whether the input is valid, why it is not,
/// and a short human-readable detail. `hint` carries extra, non-authoritative
/// information when the validator can offer it (for example the birth date
/// extracted from an ID card, or a carrier segment hint for a mobile number).

///|
#derive(Debug, Eq)
pub enum Reason {
  Valid
  Empty
  WrongLength
  BadCharacter
  BadChecksum
  BadDate
  BadFormat
  BadPrefix
}

///|
/// Short name of a reason, for human-readable output.
pub fn Reason::name(self : Reason) -> String {
  match self {
    Valid => "Valid"
    Empty => "Empty"
    WrongLength => "WrongLength"
    BadCharacter => "BadCharacter"
    BadChecksum => "BadChecksum"
    BadDate => "BadDate"
    BadFormat => "BadFormat"
    BadPrefix => "BadPrefix"
  }
}

///|
#derive(Debug, Eq)
pub struct Validation {
  valid : Bool
  reason : Reason
  detail : String
  hint : String
}

///|
/// Build a successful validation result, with an optional hint.
pub fn validation_ok(hint~ : String = "") -> Validation {
  Validation::{ valid: true, reason: Reason::Valid, detail: "", hint, }
}

///|
/// Build a failed validation result.
pub fn validation_err(
  reason : Reason,
  detail : String,
  hint~ : String = "",
) -> Validation {
  Validation::{ valid: false, reason, detail, hint, }
}

///|
/// True when the validation succeeded.
pub fn Validation::is_valid(self : Validation) -> Bool {
  self.valid
}

///|
/// Human-readable one-line summary, e.g. `valid` or
/// `invalid (BadChecksum): checksum does not match`.
pub fn Validation::describe(self : Validation) -> String {
  if self.valid {
    if self.hint.is_empty() {
      "valid"
    } else {
      "valid: " + self.hint
    }
  } else {
    "invalid (" + self.reason.name() + "): " + self.detail
  }
}
