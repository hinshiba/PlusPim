# Runtime

[日本語](runtime.md) | English

> This is an LLM translation of [the Japanese original](runtime.md). If the two differ, the Japanese original is correct. We apologize for any mistakes; suggestions via an issue or a pull request are greatly appreciated.

This document describes behavior that is specific to the PlusPim implementation and that the MIPS specification does not define.

## Initial register values

Right after a program is loaded, the registers have the following values.

| Register   | Initial value     |
| ---------- | ----------------- |
| `$sp`      | `0x7FFFEFFC`      |
| `$gp`      | `0x10008000`      |
| `$ra`      | `0xFFFFFFFC`      |
| PC         | Address of `main` |
| All others | `0`               |

Returning from `main` with `jr $ra` jumps to the initial value of `$ra`, so the program ends.
For other ways to end a program, see [End the program](syscall.en.md#end-the-program).

## Runtime calls

In place of an OS or real hardware, `runtime_call!` finally handles system calls such as input and output.

`runtime_call!` takes no operands. It reads the `$v0` register and runs the function that the value selects.

Executing it in user mode raises `CpU`.

`syscall` raises an exception and jumps to the exception handler in kernel text, so you write `runtime_call!` inside the handler.
A minimal handler is in [`samples/delay-slots/kseg.asm`](../../samples/delay-slots/kseg.asm).

### Functions

| `$v0` | Function     | Arguments                                 | Result                   |
| ----- | ------------ | ----------------------------------------- | ------------------------ |
| 1     | print_int    | `$a0`: integer                            | None                     |
| 4     | print_string | `$a0`: address of a NUL-terminated string | None                     |
| 5     | read_int     | None                                      | `$v0`: the integer read  |
| 8     | read_string  | `$a0`: destination, `$a1`: buffer length  | Memory starting at `$a0` |
| 10    | exit         | None                                      | Execution terminates     |
| 11    | print_char   | `$a0`: character                          | None                     |
| 12    | read_char    | None                                      | `$v0`: the byte read     |

Any other number causes a runtime error.

#### print_int (1)

Prints `$a0` in decimal as a signed 32-bit integer.
`0x80000000` prints as `-2147483648`.

#### print_string (4)

Prints the bytes from the address in `$a0` up to, but not including, the NUL.
How the output looks depends on the encoding of the output destination.

#### read_int (5)

Reads one line from the input up to the newline, allows leading and trailing whitespace, parses it as a signed 32-bit integer, and writes the value to `$v0`.
If the input is not a number, is a number outside the 32-bit range, is an empty line, is EOF, or is outside the ASCII range, `$v0` becomes `0`.
The line is consumed even when parsing fails.

#### read_string (8)

Reads one line from the input up to the newline and writes at most `$a1 - 1` bytes and a NUL, starting at address `$a0`.

- If the newline fits, the result includes the newline
- If `$a1 = 1`, it writes only a NUL
- If `$a1 = 0`, it writes nothing and does not read the input
- If the input is shorter, it writes only the actual input and a NUL. The rest of the memory keeps its value

#### exit (10)

Terminates the execution of the program.

#### print_char (11)

Prints the low byte of `$a0`.
The higher bits are ignored.
How the output looks depends on the encoding of the output destination.

#### read_char (12)

Consumes exactly one byte from the input and writes its value to `$v0`.
EOF is `-1` (`0xffffffff`).
A `0xFF` byte is `0x000000ff`, so you can tell it apart from EOF.
A newline is also read as one byte.

### Behavior on rewind

| Function | Rewind                                                                                |
| -------- | ------------------------------------------------------------------------------------- |
| Output   | Output that was already written does not disappear. Re-execution does not print again |
| Input    | The values of `$v0` and memory are restored. Re-execution uses the earlier input      |
| exit     | The terminated state is cleared                                                       |

## Delay slots

The instruction after a branch, jump, or load is said to be in a delay slot.
Following MIPS I, delay slots are enabled by default, and you can disable them separately for branches and for loads.

| Kind   | When enabled                                                        | Option to disable       |
| ------ | ------------------------------------------------------------------- | ----------------------- |
| Branch | Runs the instruction in the delay slot, then transfers control      | `--no-delayed-branches` |
| Load   | The instruction in the delay slot reads the old value of the target | `--no-delayed-loads`    |

From VS Code, set it in `launch.json`, for example `"args": ["--no-delayed-branches"]`.

### Branch delay slots

- `eret` has no delay slot

### Load delay slots

- `lwl` and `lwr` merge with the value of the immediately preceding `lwl` or `lwr` (the MIPS I bypass)
  - So the `lwl` and `lwr` of `ulw` may be consecutive
- Even if the instruction in the delay slot raises an exception, the load has completed
- Hazards for HI, LO, and CP0 are not reproduced

## Runtime errors

A runtime error occurs when PlusPim detects something that MIPS leaves undefined and that is better reported as an error, or an operation that PlusPim does not support.

In this case, execution stops immediately, and you must rewind or terminate.

### Conditions

| Kind                      | Reason                  | Instruction                                                      | Condition                                                  |
| ------------------------- | ----------------------- | ---------------------------------------------------------------- | ---------------------------------------------------------- |
| `DivisionByZero`          | Undefined               | `div`, `divu`                                                    | The divisor `rt` is `0`                                    |
| `TransferInDelaySlot`     | Undefined               | Branch, jump, `eret`                                             | Runs in a branch delay slot                                |
| `UnknownRuntimeCall`      | Unsupported (by design) | `runtime_call!`                                                  | No runtime call matches the value of `$v0`                 |
| `DoubleException`         | Unsupported (by design) | Any                                                              | An exception condition is met in kernel mode               |
| `NonInstructionExecution` | Unsupported             | Any                                                              | Execution tried to run a region that is not an instruction |
| `TextAccess`              | Unsupported             | Load, store, and print_string and read_string of `runtime_call!` | Reads or writes an address in text or kernel text          |

Notes

- For `runtime_call!` in user mode, the `CpU` exception takes priority
- print_string checks up to the NUL
- read_string checks the range it writes

## Known differences

This section describes where PlusPim behaves differently from the R3000 or SPIM.

### Differences by design

Differences caused by treating the following as [runtime errors](#runtime-errors)

- Undefined behavior from division by zero
- Undefined behavior from a jump in a branch delay slot

Not planned to be fixed

- When a load targets the same register as a load that has not completed, the earlier load is also written to the register
  - The R3000 cancels the earlier load

### Differences from SPIM

Where SPIM and the R3000 differ, PlusPim follows the R3000.

- When the instruction in a load delay slot writes to the target register of the load, the register holds the value written by that instruction
- A misaligned jump target raises `AdEL`

### Unfixed differences

- Loads from and stores to the text segment cause the runtime error `TextAccess`
- In user mode, loads from and stores to `0x80000000` and above cause `TextAccess` or succeed, instead of raising `AdEL` or `AdES`
- The range limits of branches and jumps (±128KiB for a branch, the 256MiB region for a jump) are not checked
