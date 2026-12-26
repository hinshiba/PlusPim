# Assembler

[日本語](assembler.md) | English

> This is an LLM translation of [the Japanese original](assembler.md). If the two differ, the Japanese original is correct. We apologize for any mistakes; suggestions via an issue or a pull request are greatly appreciated.

This page describes the specification of the PlusPim assembler.

## Behavior on failure

The assembler reports two kinds of diagnostics, warnings and errors.

- Warning `PPW`: the assembler applies a fixed recovery and continues
- Error `PPE`: the assembler cannot recover, and the assembly fails

### With the command-line option `--strict`

The assembler treats every warning as an error, so a single warning makes the assembly fail.

## Lines

The assembler is case-sensitive.

- `#`: starts a comment that runs to the end of the line

### Labels

You can use letters, digits, `_`, `.`, and `$`.
However, a label must not start with a digit.

Another file cannot refer to a label that you did not declare with `.globl` or `.global`.

### Registers

The assembler accepts a register by name or by number (`$0`-`$31`).

- `$zero`: the register that is always zero
- `$at`: used by the assembler
- `$v0`-`$v1`
- `$a0`-`$a3`
- `$t0`-`$t9`
- `$s0`-`$s7`
- `$k0`-`$k1`
- `$gp`
- `$sp`
- `$fp`
- `$ra`

For the CP0 register of `mfc0`/`mtc0`, the assembler accepts only a number.

## Multiple files

The assembler places files in the order you give them. In each segment, a file continues from the end of the previous file.

## Segments

| Segment             | Start address |
| ------------------- | ------------- |
| (User) text segment | `0x00400000`  |
| Kernel text segment | `0x80000180`  |
| Data segment        | `0x10000000`  |

## List of diagnostics

Some numbers may be missing because of removals and similar changes.

### Warnings

Unless `--strict` is given, the assembler applies the recovery for a warning and continues.

| Warning id | Name                   | Meaning                                            | Recovery                                         |
| ---------- | ---------------------- | -------------------------------------------------- | ------------------------------------------------ |
| `PPW0001`  | `UnparsableLine`       | The line cannot be parsed                          | Discard the line                                 |
| `PPW0002`  | `UnknownMnemonic`      | The mnemonic is unknown                            | Discard the line                                 |
| `PPW0003`  | `UnknownDirective`     | The assembler directive is unknown                 | Discard the line                                 |
| `PPW0004`  | `DiscardedOperand`     | The directive got an operand it does not need      | Discard that value of the directive              |
| `PPW0005`  | `MissingSegment`       | A line comes before the first segment directive    | Treat it as a text section                       |
| `PPW0006`  | `MisplacedDirective`   | A text section contains a data placement directive | Discard the data placement directive in the text |
| `PPW0007`  | `DuplicateLabel`       | A label with the same name is defined again        | Override with the later definition               |
| `PPW0008`  | `UndefinedGlobal`      | `.globl` names an undefined label                  | Discard the `.globl` declaration                 |
| `PPW0009`  | `DuplicateGlobal`      | Several files export the same name with `.globl`   | Override with the definition in the later file   |
| `PPW0010`  | `UndefinedSymbol`      | An undefined label is referenced                   | Resolve it to address 0                          |
| `PPW0011`  | `MissingEntry`         | There is no global `main`                          | Start at the beginning of the text segment       |
| `PPW0012`  | `OperandMismatch`      | The operands do not match the form of the mnemonic | Discard the line                                 |
| `PPW0013`  | `MisplacedInstruction` | A data section contains an instruction             | Discard the instruction in the data section      |
| `PPW0014`  | `DuplicateSource`      | The same source is given more than once            | Discard the second and later ones                |

### Errors

An error occurs when the assembler cannot recover.

| Error id  | Name                | Meaning                                            |
| --------- | ------------------- | -------------------------------------------------- |
| `PPE0001` | `SourceNotFound`    | The given source cannot be found                   |
| `PPE0002` | `ValueOutOfRange`   | A value does not fit in the range it can represent |
| `PPE0003` | `NonAsciiString`    | A string contains a non-ASCII character            |
| `PPE0004` | `MisalignedText`    | A text address is not a multiple of 4              |
| `PPE0005` | `SectionOutOfRange` | A section does not fit in its segment              |
| `PPE0006` | `SectionOverlap`    | A section overlaps another section                 |
