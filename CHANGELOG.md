# Changelog

All notable changes to this project will be documented in this file.

## 0.1.0 — 2026-12-06

- First release, built for the 2026 MoonBit Hackathon December season.
- Pure MoonBit validation library (wasm / js / native), no network, no I/O:
  - Chinese ID card (GB 11643): 18-digit checksum + real-date check, 15-digit accepted, `idcard_to_18` conversion.
  - Chinese mobile numbers: 11 digits, second digit 3-9, carrier segment hint.
  - Bank cards: 13-19 digits, Luhn checksum, Visa / Mastercard / UnionPay hint.
  - Email: RFC 5322 subset.
  - ISBN-10 / ISBN-13 checksums, hyphens and spaces tolerated.
  - UUID: hyphenated 8-4-4-4-12 form, version/variant hint.
- Every validator returns a `Validation` (valid flag, `Reason`, detail, hint) plus an `is_*` Bool helper.
- Native CLI (`cmd/main`): `check <type> <value>` (exit 0 valid / 1 invalid), `demo`, `help`.
- WASM demo via `moonrun` and a native binary build; static demo page in `demo/`.
- 79 blackbox unit tests, all passing.
