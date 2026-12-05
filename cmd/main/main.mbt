///|
/// Command-line interface for moon-validators.
///
/// Usage:
///   moon run cmd/main -- check <type> <value>   validate one value
///   moon run cmd/main -- demo                   print example validations
///   moon run cmd/main -- help                   print usage
///
/// Types: idcard, mobile, bankcard, email, isbn, uuid.
/// Exit code is 0 when the checked value is valid, 1 when it is invalid
/// or the usage is wrong.

///|
fn print_usage() -> Unit {
  println("moon-validators 0.1.0 — pure MoonBit validation toolkit")
  println("")
  println("Usage:")
  println("  moon run cmd/main -- check <type> <value>")
  println("  moon run cmd/main -- demo")
  println("  moon run cmd/main -- help")
  println("")
  println("Types: idcard, mobile, bankcard, email, isbn, uuid")
  println("")
  println("Examples:")
  println("  moon run cmd/main -- check idcard 11010519491231002X")
  println("  moon run cmd/main -- check mobile 13800138000")
  println("  moon run cmd/main -- check email hello@example.com")
}

///|
fn check_one(kind : String, value : String) -> Int32 {
  let result = match kind {
    "idcard" | "id" => @lib.validate_idcard(value)
    "mobile" | "phone" => @lib.validate_mobile(value)
    "bankcard" | "card" => @lib.validate_bankcard(value)
    "email" => @lib.validate_email(value)
    "isbn" => @lib.validate_isbn(value)
    "uuid" => @lib.validate_uuid(value)
    _ => {
      println("unknown type: " + kind)
      println("types: idcard, mobile, bankcard, email, isbn, uuid")
      return 1
    }
  }
  println(kind + " " + value + ": " + result.describe())
  if result.is_valid() {
    0
  } else {
    1
  }
}

///|
fn print_demo() -> Unit {
  println("moon-validators demo")
  println("--- idcard ---")
  ignore(check_one("idcard", "11010519491231002X"))
  ignore(check_one("idcard", "110105194912310021"))
  ignore(check_one("idcard", "110105491231002"))
  println("--- mobile ---")
  ignore(check_one("mobile", "13800138000"))
  ignore(check_one("mobile", "12800138000"))
  println("--- bankcard ---")
  ignore(check_one("bankcard", "6222020200001234562"))
  ignore(check_one("bankcard", "6222020200001234563"))
  println("--- email ---")
  ignore(check_one("email", "hello@example.com"))
  ignore(check_one("email", "hello@@example.com"))
  println("--- isbn ---")
  ignore(check_one("isbn", "978-7-111-55776-0"))
  ignore(check_one("isbn", "978-7-111-55776-1"))
  println("--- uuid ---")
  ignore(check_one("uuid", "550e8400-e29b-41d4-a716-446655440000"))
  ignore(check_one("uuid", "550e8400e29b41d4a716446655440000"))
}

///|
fn main {
  let args = @env.args()
  // args[0] is the program itself; the real arguments start at index 1.
  if args.length() <= 1 {
    print_usage()
    @env.exit(1)
  }
  let command = args[1]
  if command == "help" || command == "--help" || command == "-h" {
    print_usage()
    @env.exit(0)
  }
  if command == "demo" {
    print_demo()
    @env.exit(0)
  }
  if command == "check" {
    if args.length() != 4 {
      println("usage: check <type> <value>")
      print_usage()
      @env.exit(1)
    }
    @env.exit(check_one(args[2], args[3]))
  }
  println("unknown command: " + command)
  print_usage()
  @env.exit(1)
}
