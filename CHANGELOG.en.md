# Changelog

[日本語](CHANGELOG.md) | English

> This is an LLM translation of [the Japanese original](CHANGELOG.md). If the two differ, the Japanese original is correct. We apologize for any mistakes; suggestions via an issue or a pull request are greatly appreciated.

This is the changelog of PlusPim.

For the extensions, see the changelog in each extension's directory.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Add English versions `*.en.md` of the user documents

### Changed

- Split the documentation into `docs/user/` for users and `docs/developer/` for developers
- Move the developer information from the README to `docs/developer/development.md`

## [0.7.0] - 2026-11-26

### Changed

- Files are now specified with `program` in the DAP `launch` request
- Change the expansion order of the pseudo-instructions `ulh` and `ulhu`, and insert a `nop` in `ulw` when rt is the same as base
- Relative paths now resolve against `cwd` of `launch`
- The `win-x64` and `linux-glibc-x64` builds now use Native AOT. `linux-glibc-x64` requires glibc 2.28 or later
- Trim the other builds, which cuts their size to about 1/4

### Added

- Support emulation of branch delay slots and load delay slots
- Add the `--no-delayed-branches` and `--no-delayed-loads` options, which turn off delay slot emulation
- Support the instructions `bgezal`, `bltzal`, `teq`, `tne`, `tge`, `tgeu`, `tlt`, `tltu`, `teqi`, `tnei`, `tgei`, `tgeiu`, `tlti`, `tltiu` and the pseudo-instructions `bal`, `abs`, `divi`, `ulw`, `ulh`, `ulhu`, `usw`, `ush`

## [0.6.1] - 2026-11-22

### Fixed

- Fix the path in the release CI

## [0.6.0] - 2026-11-22

### Added

- Add `--help`, `-h`, and `-?`, which list the subcommands and options
- Add `--version` and `-V`, which show the version and the commit hash
- `--verbose`, `--strict`, `--force-terminal-utf8`, and `--attach` can now go either before or after the subcommand
- Show `Run 'pluspim --help' for usage.` when the command line arguments are wrong
- Support the instruction `jalr`
- Support the pseudo-instructions `clear`, `neg`, `negu`, `not`, `b`, `beqz`, `bnez`, `blt`, `bgt`, `ble`, `bge`, `bltu`, `bgtu`, `bleu`, `bgeu`, `sgt`, `sgtu`, `sge`, `sgeu`, `sle`, `sleu`, `seq`, `sne`, `mul`, `rem`
- Numeric literals support binary (`0b101`), the `_` digit separator, and the `+` sign
- The arguments of `.text`, `.data`, and `.ktext` can specify the placement address
- Detect text placed at an address that is not a multiple of 4, placement outside a segment's range, and overlapping sections as assembly errors
- Give assembly diagnostics the warning codes `PPW0001` to `PPW0014` and the error codes `PPE0001` to `PPE0006`, and show them in the format `<path>:<line>: warning PPW0001: …`
- Add warnings for when `main` is not declared with `.globl`, when the same file is given more than once, and when several files declare a symbol of the same name with `.globl`
- Add `noDebug` to the launch configuration
- Add `$gp` to the scopes of the memory view
- Add the installer `install.sh` for Linux and macOS and the installer `install.ps1` for Windows
- Attach single-file executables for 8 platforms and `SHA256SUMS` to each GitHub Release

### Changed

- Remove `-d` and `--debug` and move to the `debug` subcommand
- Update `System.CommandLine` to 2.0.14
- Remove `--connect` and `--listen` and move to the `debug connect <ip:port>` and `debug listen <ip:port>` subcommands
- The connection target now takes an IP address, not a host name (IPv6 uses the form `[::1]:port`)
- Rename the executable to lowercase `pluspim`
- Change the default unit of stepping from machine instructions to source lines
- Accept mnemonics, directives, and register names only in lowercase
- `.half` and `.word` no longer align automatically
- Out-of-range values for `.byte`, `.half`, `.word`, 16-bit immediates, and `li` are now assembly errors
- Passing a non-integer value to `.byte`, `.half`, or `.word` now gives a warning and discards the value
- Accept `.space 0`
- Undefined labels are now warnings in `la` as well
- Reading or writing a text address is now the runtime error `TextAccess`
- Executing an address with no instruction, such as one in the data segment, is now the runtime error `NonInstructionExecution`
- `--strict` now treats all warnings as errors
- A line with an unclosed string, or with extra tokens after a string, now gives a warning and is discarded
- `mfc0` and `mtc0` accept only the CP0 registers `$8`, `$12`, `$13`, and `$14`. For any other register, the assembler discards the line
- `div` of `0x80000000` by `-1` is no longer a runtime error. It sets LO to `0x80000000` and HI to `0` and continues
- Set the initial value of `$ra` to `0xFFFFFFFC`, and treat a jump to this address as termination by returning from `main`
- Show exception handlers as frames in the stack trace, and remove them on `eret`
- Change the stop reason at the start of the execution history from `entry` to `step`
- Rename the scopes to `General`, `Special`, `CP0`, `Memory`, the variables to `$zero`, `pc`, `hi`, `lo`, `BadVAddr`, and so on, and the thread to `main`
- Runtime errors now always stop regardless of the exception filters, with `breakMode` set to `always`
- A double exception is now a kind of runtime error, with the `exceptionInfo` ID `DoubleException`
- Send assembly warnings as `stderr` output after `launch` succeeds
- Send `--verbose` logs at warning level or above as `stderr` output, and the rest as `console` output
- `initialize` rejects anything other than 1-based lines and columns and sources in path format
- On an internal error, print `[PlusPim internal error]` and exit
- Split the source code into multiple projects
- Refactor the whole codebase extensively
- Replace DAP with an in-house implementation
- Change the build output directory to `artifacts/`
- Move to .NET 11 (C# 15)
- Move the tests to xUnit v3 and Microsoft.Testing.Platform
- Move the documentation from `doc/` to `docs/`
- Stop putting a space between English and Japanese text in this file

### Removed

- Remove the exception filter `double` (Double Exceptions)
- Remove the runtime errors `DivisionOverflow` and `UnsupportedCP0Register`

## [0.5.0] - 2026-10-13

### Added

- Add this file to track changes
- Support the instructions `bgez`, `bgtz`, `blez`, `bltz`, `lwl`, `lwr`, `swl`, `swr`
- Add the `.utf-8z` directive, which places the UTF-8 bytes of a string with a NUL terminator
- Support symbol scope with `.globl` and `.global`
- Parse an instruction written on the same line as a label
- Add the `--strict` option, which exits when a line cannot be parsed
- Add the `--force-terminal-utf8` option, which switches the terminal to UTF-8 only while the program runs (Windows only)
- Add `--connect <host:port>` and `--listen <host:port>` as connection methods for debug mode
- Run execution asynchronously, and support pause (Pause)
- Support the memory view
- Set initial values for `$sp` and `$gp`
- Add `stopOnEntry` to the launch configuration
- Add a DAP custom request that returns the expansion of a pseudo-instruction
- Prefix runtime error messages with `RuntimeError:`
- `dotnet publish` can now output macOS binaries (`osx-x64`, `osx-arm64`)

### Changed

- `.ascii` and `.asciiz` now give an assembly error for characters outside the ASCII range (use `.utf-8z` for UTF-8 strings)
- Division by zero in `div` and `divu`, and `div` of `0x80000000` by `-1`, are now runtime errors
- Runtime call IO now reads and writes byte by byte
- Reverse Continue now stops at breakpoints

### Removed

- Remove the `--port` and `--stdio` options (debug mode requires `--connect` or `--listen`)

### Fixed

- Fix label addresses that shifted when a line failed to parse
- Fix memory operands with the offset omitted not being accepted
- Fix `li` not accepting hexadecimal values and values of `0x80000000` or above
- Reject out-of-range registers at parse time

## [0.4.0] - 2026-08-31

Not tracked.
For earlier versions, see the releases.

## [0.3.2] - 2026-04-06

## [0.2.0] - 2026-03-13

[Unreleased]: https://github.com/hinshiba/PlusPim/compare/v0.7.0...HEAD
[0.7.0]: https://github.com/hinshiba/PlusPim/releases/tag/v0.7.0
[0.6.1]: https://github.com/hinshiba/PlusPim/releases/tag/v0.6.1
[0.6.0]: https://github.com/hinshiba/PlusPim/releases/tag/v0.6.0
[0.5.0]: https://github.com/hinshiba/PlusPim/releases/tag/v0.5.0
[0.4.0]: https://github.com/hinshiba/PlusPim/releases/tag/v0.4.0
[0.3.2]: https://github.com/hinshiba/PlusPim/releases/tag/v0.3.2
[0.2.0]: https://github.com/hinshiba/PlusPim/releases/tag/v0.2.0
