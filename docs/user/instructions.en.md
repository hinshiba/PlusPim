# MIPS instruction support checklist

[日本語](instructions.md) | English

> This is an LLM translation of [the Japanese original](instructions.md). If the two differ, the Japanese original is correct. We apologize for any mistakes; suggestions via an issue or a pull request are greatly appreciated.

A checklist item with a hyphen means there is no plan to implement it.

Branches, jumps, and loads have delay slots by default.
You can turn them off with `--no-delayed-branches` and `--no-delayed-loads`.
The return address `PC+8` applies when branch delay slots are on. When they are off, it is `PC+4`.
For details, see [Delay slots](runtime.en.md#delay-slots).

## Machine instructions

### R-type instructions

#### Arithmetic and logic

- [x] `add`: Add (rd = rs + rt, overflow exception)
- [x] `addu`: Add Unsigned (rd = rs + rt)
- [x] `sub`: Subtract (rd = rs - rt, overflow exception)
- [x] `subu`: Subtract Unsigned (rd = rs - rt)
- [x] `and`: AND (rd = rs & rt)
- [x] `or`: OR (rd = rs | rt)
- [x] `xor`: XOR (rd = rs ^ rt)
- [x] `nor`: NOR (rd = ~(rs | rt))

#### Shifts

- [x] `sll`: Shift Left Logical (rd = rt << shamt)
- [x] `srl`: Shift Right Logical (rd = rt >>> shamt)
- [x] `sra`: Shift Right Arithmetic (rd = rt >> shamt)
- [x] `sllv`: Shift Left Logical Variable (rd = rt << rs)
- [x] `srlv`: Shift Right Logical Variable (rd = rt >>> rs)
- [x] `srav`: Shift Right Arithmetic Variable (rd = rt >> rs)

#### Comparison

- [x] `slt`: Set on Less Than (rd = (rs < rt) ? 1 : 0, signed)
- [x] `sltu`: Set on Less Than Unsigned (rd = (rs < rt) ? 1 : 0, unsigned)

#### Multiplication and division

- [x] `mult`: Multiply (Hi, Lo = rs * rt, signed)
- [x] `multu`: Multiply Unsigned (Hi, Lo = rs * rt, unsigned)
- [x] `div`: Divide (Lo = rs / rt, Hi = rs % rt, signed)
- [x] `divu`: Divide Unsigned (Lo = rs / rt, Hi = rs % rt, unsigned)

#### Hi/Lo register operations

- [x] `mfhi`: Move From Hi (rd = Hi)
- [x] `mflo`: Move From Lo (rd = Lo)
- [x] `mthi`: Move To Hi (Hi = rs)
- [x] `mtlo`: Move To Lo (Lo = rs)

#### Jumps (register)

- [x] `jr`: Jump Register (PC = rs)
- [x] `jalr`: Jump and Link Register (rd = address of the next instruction, PC = rs. For `jalr rs`, rd = `$ra`)

#### System

- [x] `syscall`: System Call
- [x] `break`: Breakpoint

#### Coprocessor 0 (exception handling)

- [x] `mfc0`: Move From Coprocessor 0 (rt = CP0[rd])
- [x] `mtc0`: Move To Coprocessor 0 (CP0[rd] = rt)
- [x] `eret`: Exception Return (PC = EPC, return to user mode)

#### Traps

- [x] `tge`: Trap if Greater or Equal (signed)
- [x] `tgeu`: Trap if Greater or Equal Unsigned
- [x] `tlt`: Trap if Less Than (signed)
- [x] `tltu`: Trap if Less Than Unsigned
- [x] `teq`: Trap if Equal
- [x] `tne`: Trap if Not Equal

---

### I-type instructions

#### Arithmetic and logic

- [x] `addi`: Add Immediate (rt = rs + imm, overflow exception)
- [x] `addiu`: Add Immediate Unsigned (rt = rs + imm)
- [x] `andi`: AND Immediate (rt = rs & imm, zero-extended)
- [x] `ori`: OR Immediate (rt = rs | imm, zero-extended)
- [x] `xori`: XOR Immediate (rt = rs ^ imm, zero-extended)
- [x] `lui`: Load Upper Immediate (rt = imm << 16)

#### Comparison

- [x] `slti`: Set on Less Than Immediate (rt = (rs < imm) ? 1 : 0, signed)
- [x] `sltiu`: Set on Less Than Immediate Unsigned

#### Branches

- [x] `beq`: Branch on Equal (if rs == rt)
- [x] `bne`: Branch on Not Equal (if rs != rt)
- [x] `bgez`: Branch on Greater or Equal Zero (if rs >= 0, signed)
- [x] `bgtz`: Branch on Greater Than Zero (if rs > 0, signed)
- [x] `blez`: Branch on Less or Equal Zero (if rs <= 0, signed)
- [x] `bltz`: Branch on Less Than Zero (if rs < 0, signed)
- [x] `bgezal`: Branch on >= Zero and Link (ra = address of the next instruction, if rs >= 0. Overwrites ra even when the branch is not taken)
- [x] `bltzal`: Branch on < Zero and Link (ra = address of the next instruction, if rs < 0. Overwrites ra even when the branch is not taken)

#### Loads

- [x] `lb`: Load Byte (sign-extended)
- [x] `lbu`: Load Byte Unsigned (zero-extended)
- [x] `lh`: Load Halfword (sign-extended)
- [x] `lhu`: Load Halfword Unsigned (zero-extended)
- [x] `lw`: Load Word
- [x] `lwl`: Load Word Left (little-endian, no alignment exception)
- [x] `lwr`: Load Word Right (little-endian, no alignment exception)

#### Stores

- [x] `sb`: Store Byte
- [x] `sh`: Store Halfword
- [x] `sw`: Store Word
- [x] `swl`: Store Word Left (little-endian, no alignment exception)
- [x] `swr`: Store Word Right (little-endian, no alignment exception)

#### Traps

- [x] `tgei`: Trap if Greater or Equal Immediate
- [x] `tgeiu`: Trap if Greater or Equal Immediate Unsigned
- [x] `tlti`: Trap if Less Than Immediate
- [x] `tltiu`: Trap if Less Than Immediate Unsigned
- [x] `teqi`: Trap if Equal Immediate
- [x] `tnei`: Trap if Not Equal Immediate

---

### J-type instructions

- [x] `j`: Jump (PC = target)
- [x] `jal`: Jump and Link (ra = address of the next instruction, PC = target)

---

## Pseudo-instructions

### Data movement

- [x] `move`: Move (rd = rs) → `addu rd, rs, $zero`
- [x] `li`: Load Immediate → `lui` + `ori`
- [x] `la`: Load Address → `lui` + `ori`

### Arithmetic

- [x] `mul`: Multiply (rd = rs * rt) → `mult` + `mflo`
- [-] `div`: (3 operands) - Divide (rd = rs / rt)
- [x] `divi`: (3 operands) - Divide (rd = rs / rt) → `div` + `mflo`
- [x] `rem`: Remainder (rd = rs % rt) → `div` + `mfhi`
- [x] `abs`: Absolute Value → `sra $at, rs, 31` + `xor rd, rs, $at` + `subu rd, rd, $at` (INT_MIN stays INT_MIN. No exception)
- [x] `neg`: Negate (rd = -rs) → `sub rd, $zero, rs`
- [x] `negu`: Negate Unsigned → `subu rd, $zero, rs`

### Logic

- [x] `not`: NOT (rd = ~rs) → `nor rd, rs, $zero`

### Branches

- [x] `b`: Branch Unconditional → `beq $zero, $zero, label`
- [x] `bal`: Branch and Link → `bgezal $zero, label`
- [x] `beqz`: Branch if Equal Zero → `beq rs, $zero, label`
- [x] `bnez`: Branch if Not Equal Zero → `bne rs, $zero, label`
- [x] `bge`: Branch if Greater or Equal (signed)
- [x] `bgeu`: Branch if Greater or Equal Unsigned
- [x] `bgt`: Branch if Greater Than (signed)
- [x] `bgtu`: Branch if Greater Than Unsigned
- [x] `ble`: Branch if Less or Equal (signed)
- [x] `bleu`: Branch if Less or Equal Unsigned
- [x] `blt`: Branch if Less Than (signed)
- [x] `bltu`: Branch if Less Than Unsigned

### Comparison and set

- [x] `seq`: Set if Equal
- [x] `sne`: Set if Not Equal
- [x] `sge`: Set if Greater or Equal (signed)
- [x] `sgeu`: Set if Greater or Equal Unsigned
- [x] `sgt`: Set if Greater Than (signed)
- [x] `sgtu`: Set if Greater Than Unsigned
- [x] `sle`: Set if Less or Equal (signed)
- [x] `sleu`: Set if Less or Equal Unsigned

### Loads

- [x] `ulh`: Unaligned Load Halfword → `lb $at, off+1(base)` + `lbu rt, off(base)` + `sll $at, $at, 8` + `or rt, rt, $at`
- [x] `ulhu`: Unaligned Load Halfword Unsigned → `ulh` with its `lb` replaced by `lbu`
- [x] `ulw`: Unaligned Load Word → `lwl rt, off+3(base)` + `lwr rt, off(base)`. If rt is the same as base, it loads into `$at`, then `nop` + `addu rt, $at, $zero`
- [x] `ush`: Unaligned Store Halfword → `sb rt, off(base)` + `srl $at, rt, 8` + `sb $at, off+1(base)`
- [x] `usw`: Unaligned Store Word → `swl rt, off+3(base)` + `swr rt, off(base)`

For `ulh`, `ulhu`, `ulw`, `ush`, and `usw`, the offset, including the values the expansion adds to it, must fit in a signed 16-bit value.

### Other

- [x] `clear`: Clear (rt = 0) → `addu rt, $zero, $zero`
- [x] `nop`: No Operation → `sll $zero, $zero, 0`

---

## Floating point (CP1)

CP1 instructions and the assembler directives `.float` and `.double` are not supported.
There is currently no plan to support them.

- [-] `lwc1`, `swc1`, `mfc1`, `mtc1`, and others: transfers to and from memory and general-purpose registers
- [-] `add.s`, `add.d`, and others: arithmetic, comparison, and conversion
- [-] `bc1t`, `bc1f`: branches on the result of a comparison
- [-] `li.s`, `l.s`, and others: pseudo-instructions
- [-] `.float`, `.double`: placement of floating-point numbers
