# moon-validators

纯 MoonBit 实现的中国常用格式验证工具库：身份证、手机号、银行卡（Luhn）、邮箱、ISBN、UUID。

- **纯函数，无网络、无 I/O**：同一份代码可编译到 wasm / js / native。
- **不只返回真假**：每个验证器返回一个 `Validation`，包含是否通过、失败原因（`Reason`）和一句话说明；通过时还会给提示信息（例如身份证里的出生日期、手机号的号段提示）。
- **79 个单元测试**，覆盖有效、无效和边界情况（空值、长度错误、校验码错误、2023-02-29 这种不存在的日期、闰年 2024-02-29 等）。

参加 **2026 MoonBit 黑客松 12 月赛**（https://moonbitlang.github.io/Hackathon2026/）的项目。选题思路是“边界清晰、一个月能交付”：一个聚焦的验证库，比一个大而空的玩具应用更容易通过验收。

## 安装

需要 MoonBit 工具链（已验证 `moon 0.1.20261126`）：

```sh
curl -fsSL https://cli.moonbitlang.com/install/unix.sh | bash
```

> 注意：如果安装时 `tar` 报 `Cannot change ownership`，改用 `tar xf moonbit.tar.gz --no-same-owner --directory ~/.moon` 手动解压，再补装 core 库并 `moon bundle`。本仓库就是这样装好的。

作为依赖使用（发布后）：

```sh
moon add wubohahaha/moon-validators
```

> 发布到 mooncakes 需要作者在网页端登录账号后操作，本仓库目前只提供本地源码，未发布。

## 快速上手

```moonbit
let id = @moon-validators.validate_idcard("11010519491231002X")
println(id.describe()) // valid: 1949-12-31

let bad = @moon-validators.validate_idcard("110105194912310021")
println(bad.describe()) // invalid (BadChecksum): checksum does not match

// 也有简单的 Bool 版本
assert_true(@moon-validators.is_mobile("13800138000"))
```

## API

所有验证器都返回 `Validation { valid : Bool, reason : Reason, detail : String, hint : String }`，并配有一个 `is_*` 的 Bool 快捷函数。

| 函数 | 说明 | 通过时的 hint |
|---|---|---|
| `validate_idcard` / `is_idcard` | 18 位或 15 位身份证，GB 11643 校验码 + 真实日期校验 | 出生日期 `YYYY-MM-DD` |
| `idcard_to_18` | 15 位转 18 位（补世纪 `19` + 算校验码），无效返回 `None` | — |
| `validate_mobile` / `is_mobile` | 11 位、首位 `1`、第二位 3–9 | 运营商号段提示 |
| `validate_bankcard` / `is_bankcard` | 13–19 位 + Luhn 校验 | `Visa` / `Mastercard` / `UnionPay` |
| `validate_email` / `is_email` | RFC 5322 子集：一个 `@`、域名含点、TLD 至少 2 个字母 | — |
| `validate_isbn` / `is_isbn` | ISBN-10 / ISBN-13 校验码，`-` 和空格会被忽略 | `ISBN-10` / `ISBN-13` |
| `validate_uuid` / `is_uuid` | `8-4-4-4-12` 连字符形式，十六进制字符 | 版本和 variant 提示 |

失败原因 `Reason`：`Empty`（空）、`WrongLength`（长度错）、`BadCharacter`（非法字符）、`BadChecksum`（校验码错）、`BadDate`（不存在的日期）、`BadFormat`（格式错）、`BadPrefix`（前缀错）。`Validation::describe()` 会输出一行人类可读的结果，例如 `invalid (BadChecksum): checksum does not match`。

### 身份证细节

- 18 位：6 位地区码 + 8 位出生日期 + 3 位顺序码 + 1 位校验码，权重 `[7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]`、映射串 `10X98765432`，按 GB 11643 计算。
- 15 位：6 位地区码 + 6 位出生日期（YYMMDD）+ 3 位顺序码，同样接受，并可转 18 位（世纪按 `19` 计）。
- 本库不校验地区码是否在省份表里（只要求 6 位数字、首位不为 0），也不联网核验真伪。

### 手机号细节

只按号段给提示，例如 134–139 是移动号段。携号转网后号段不等于运营商，所以这只是提示，不能当作运营商查询结果。

### 银行卡细节

Luhn 通过只说明号码格式正确，不代表这张卡真实存在或属于任何人。卡种提示只认前缀明确的三种（`4` Visa、`5` Mastercard、`62` UnionPay）。

## 命令行

```sh
# 查看用法
moon run cmd/main -- help

# 校验一个值，有效返回 0，无效返回 1
moon run cmd/main -- check idcard 11010519491231002X
moon run cmd/main -- check mobile 13800138000
moon run cmd/main -- check bankcard 6222020200001234562
moon run cmd/main -- check email hello@example.com
moon run cmd/main -- check isbn 978-7-111-55776-0
moon run cmd/main -- check uuid 550e8400-e29b-41d4-a716-446655440000

# 打印全部示例
moon run cmd/main -- demo
```

类型别名：`id`（身份证）、`phone`（手机号）、`card`（银行卡）也可以用。

## WASM / 原生演示

```sh
# wasm：moon build 产物 + moonrun
moon build
moonrun _build/wasm/debug/build/cmd/main/main.wasm check idcard 11010519491231002X

# 原生二进制
moon build --target native
./_build/native/debug/build/cmd/main/main.exe check mobile 13800138000

# 一键跑上面全部演示
sh demo/run-demo.sh
```

也可以直接用浏览器打开 `demo/index.html`：它是静态页，会帮你生成可运行的命令，并列出已验证过的真实输出。浏览器里没有直接跑 wasm 的胶水层（MoonBit 的 JS FFI 需要额外依赖），所以演示页如实说明这一点，不假装在浏览器里跑了 wasm。

## 测试

```sh
moon test   # 79 个测试，全部通过
moon check  # 类型检查
moon fmt    # 格式化
moon info   # 更新生成的 .mbti 接口文件
```

测试文件按验证器分开：`idcard_test.mbt`、`mobile_test.mbt`、`bankcard_test.mbt`、`email_test.mbt`、`isbn_test.mbt`、`uuid_test.mbt`、`validation_test.mbt`。

## 已知边界

- 手机号只接受恰好 11 位纯数字，不处理 `+86` 前缀或空格、连字符。
- 银行卡只接受 13–19 位纯数字，不去掉空格或连字符；Luhn 通过只说明格式正确。
- 身份证只校验区划码首位不为 0，不对照省市代码表；`hint` 是出生日期。
- UUID 只校验 `8-4-4-4-12` 连字符形式与十六进制字符，版本和 variant 只做提示，不做校验。
- 邮箱是 RFC 5322 子集：不接受引号本地部分和 IP 字面量域名；错误原因不定位到具体字符位置。
- 返回结构是 `Validation { valid, reason, detail, hint }`，没有 `message` 字段。

## 许可证

Apache-2.0，见 `LICENSE`。

## AI 使用说明

本项目代码由 AI（Muse）辅助生成，作者已逐项检查：所有校验规则（身份证 GB 11643、Luhn、ISBN）都用公开已知的测试向量核对过，79 个测试全部通过。示例身份证号 `11010519491231002X` 是公开的校验示例，不是真实个人的证件。

## 免责

验证通过只说明格式正确，不代表证件、卡号真实存在、有效或属于某人。请勿用本库做实名核验、支付风控等需要权威数据源的用途。
