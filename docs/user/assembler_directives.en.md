# Assembler directives

[日本語](assembler_directives.md) | English

> This is an LLM translation of [the Japanese original](assembler_directives.md). If the two differ, the Japanese original is correct. We apologize for any mistakes; suggestions via an issue or a pull request are greatly appreciated.

This page covers the implementation and specification of assembler directives.

## Support status

A list of the assembler directives that people commonly expect, and the directives specific to PlusPim.

### Segments

- [x] `.text`: start the text segment
- [x] `.data`: start the data segment
- [x] `.ktext`: start the kernel text segment
- [ ] `.kdata`: start the kernel data segment

### Data placement

These directives have no effect outside the data segment.

- [x] `.byte`: place bytes
- [x] `.half`: place halfwords
- [x] `.word`: place words
- [x] `.ascii`: place a string in the ASCII range
- [x] `.asciiz`: place a string in the ASCII range, with automatic NULL termination
- [x] `.utf-8z`: place a UTF-8 encoded string, with automatic NULL termination
- [x] `.space`: reserve the given area
- [x] `.align`: set the alignment

### Symbols

- [x] `.globl`: declare global symbols
- [x] `.global`: alias of `.globl`

### Macros

- [ ] `.macro`: start a macro definition
- [ ] `.end_macro`: end a macro definition
- [ ] `.eqv`: define a symbolic constant
- [ ] `.include`: include a file
- [ ] `.extern`: declare an external symbol

### Options

- [ ] `.set`: set an assembler option

## Specification

Only lowercase is accepted now, but this is not guaranteed for future versions.

### Segments

- `.text`: start the text segment
- `.data`: start the data segment
- `.ktext`: start the kernel text segment

- With an address, as in `.text 0x00400100`, you can start the text segment at that address

### Data placement

#### Binary placement

- `.byte 42`
- `.half 0x42`
- `.word 0xffffffff`

Every binary placement directive causes an assembly error if the value does not fit in the given area.
The assembler reports a warning for a value that is not an integer and discards it.

`.half` and `.word` do not align automatically.
If you need alignment, put `.align` before them.

#### String placement

- `.ascii "your str"`
- `.asciiz "your str"`
- `.utf-8z "任意の文字列"`

An ASCII string placement causes an assembly error if the string contains a character outside the ASCII range.

Every string placement directive supports these escapes.

- `\n`: newline
- `\t`: tab character
- `\0`: terminator
- `\\`: backslash
- `\"`: double quote

#### Reserving an area

- `.space 42`

Reserves the given area.
Its initial contents are not guaranteed.

#### Alignment

- `.align 2`

Reserves extra space so that the address becomes a multiple of 2 to the power of "the given argument".
The argument ranges from 0 to 30.

### Labels

- `.globl label1, label2, ..., labeln`
- `.global label1, label2, ..., labeln`

Names labels that are resolved across files.

If the file has a label with the same name, that label takes precedence.

Naming the same label more than once in one file is the same as naming it once.
If several files name the same label, the warning `DuplicateGlobal` (`PPW0009`) occurs.
