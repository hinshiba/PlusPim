# Using syscall

[日本語](syscall.md) | English

> This is an LLM translation of [the Japanese original](syscall.md). If the two differ, the Japanese original is correct. We apologize for any mistakes; suggestions via an issue or a pull request are greatly appreciated.

PlusPim does not handle `syscall` directly.
As on real hardware, `syscall` raises a `Sys` exception and moves to the exception handler in the kernel text.
The runtime performs input, output, and other work through `runtime_call!`, an instruction specific to PlusPim that can run only inside the exception handler.
So you need to load a program that uses `syscall` together with an exception handler.

## Load the exception handler

1. Copy the `kseg.asm` that matches your delay slot settings

   | Delay slots                                      | File to copy                                                               |
   | ------------------------------------------------ | -------------------------------------------------------------------------- |
   | Enabled (default)                                | [`samples/delay-slots/kseg.asm`](../../samples/delay-slots/kseg.asm)       |
   | Disabled (when you pass `--no-delayed-branches`) | [`samples/no-delay-slots/kseg.asm`](../../samples/no-delay-slots/kseg.asm) |

2. In `program` of the `launch` request that your DAP client sends, list your own file and `kseg.asm`

   ```json
   { "program": ["main.asm", "kseg.asm"], "cwd": "/path/to/project" }
   ```

   How to configure the `launch` request depends on the client.
   See [Using PlusPim in VS Code](vscode.en.md) or [Connecting to a DAP client](connection.en.md#the-launch-request).

3. Start debugging. You do the input and output of `syscall` in the terminal that started PlusPim

If you write a `.ktext` handler in your own file, `program` can be that one file.

## Call syscall

Put the function number in `$v0` and the arguments in `$a0` and `$a1`, then run `syscall`.
A function that returns a result writes it to `$v0` or to memory.

```asm
.data
msg:
    .asciiz "Hello PlusPim!"

.text
    .globl main
main:
    la $a0, msg         # argument of print_string: address of the string
    li $v0, 4           # print_string
    syscall

    li $v0, 5           # read_int
    syscall
    move $t0, $v0       # the integer read

    jr $ra
    nop                 # delay slot of jr
```

The list of numbers, arguments, and results is in [Runtime calls](runtime.en.md#runtime-calls).
The supported numbers are 1, 4, 5, 8, 10, 11, and 12.
Any other number causes the runtime error `UnknownRuntimeCall`.

## End the program

The program ends in any of these ways.

- Put 10 in `$v0` and run `syscall` (exit)
- Jump to `0xFFFFFFFC`, the initial value of `$ra`
  - Return from `main` with `jr $ra`

When delay slots are enabled, `jr $ra` needs an instruction after it.
Put a `nop` there if necessary.

## Troubleshooting

### The runtime error `NonInstructionExecution` occurs

Are you running `syscall` without loading a handler?
This runtime error occurs because there is no instruction at the exception vector `0x80000180`.

### Other instructions run as the exception handler

The exception vector is the start of `.ktext`.
If other files also have `.ktext`, order `program` so that the handler comes first.

### The same syscall runs over and over

Are you using the sample `kseg.asm` with a `syscall` in a branch delay slot?
In that case EPC points to the branch instruction. If the handler sets EPC + 4 when it returns, as the sample does, the same `syscall` runs again and again.

### A CpU exception occurs

Are you running `runtime_call!` in user mode?
You need to run `syscall` first to jump to the exception handler.

## How the sample exception handler works

The sample `kseg.asm` works in this order.

1. Extract the exception code from the `Cause` register (`$13`)
2. If the exception code is 8 (`Sys`), run `runtime_call!`
3. Add 4 to the `EPC` register (`$14`), and return with `eret` to the instruction after the one that raised the exception

For exceptions other than `syscall` as well, the handler skips the instruction that raised the exception and continues.
