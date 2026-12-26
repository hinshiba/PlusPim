# Using PlusPim in VS Code

[日本語](vscode.md) | English

> This is an LLM translation of [the Japanese original](vscode.md). If the two differ, the Japanese original is correct. We apologize for any mistakes; suggestions via an issue or a pull request are greatly appreciated.

The **PlusPim for VS Code** extension bundles the PlusPim executable, so you do not need to install .NET.

## Installation

Search for `PlusPim` in the VS Code Extensions view (`Ctrl+Shift+X`) and install **PlusPim for VS Code**.
You can also install it from its page on the [Visual Studio Marketplace](https://marketplace.visualstudio.com/items?itemName=hinshiba.pluspim).

You need VS Code 1.108 or later.
VS Code installs the build from the Marketplace that matches your platform among the following.

| Platform       | Notes                                                          |
| -------------- | -------------------------------------------------------------- |
| `win32-x64`    |                                                                |
| `win32-arm64`  |                                                                |
| `linux-x64`    | Requires glibc 2.28 or later                                   |
| `linux-arm64`  |                                                                |
| `alpine-x64`   | Requires `libstdc++` and `libgcc` (`apk add libstdc++ libgcc`) |
| `alpine-arm64` | Same as `alpine-x64`                                           |
| `darwin-x64`   | Not signed or notarized                                        |
| `darwin-arm64` | Same as `darwin-x64`                                           |

On macOS, you may need to run `xattr -d com.apple.quarantine` before the first launch.

## Start debugging

1. Open a MIPS assembly file (`.asm` or `.s`)
2. Open the Run and Debug view (`Ctrl+Shift+D`)
3. If there is no `launch.json`, VS Code asks you to create one. Select **PlusPim Debugger**
4. Press `F5`. Debugging of the open file starts and stops at the first instruction

Step 3 creates the following `launch.json`.

```json
{
	"version": "0.2.0",
	"configurations": [
		{
			"type": "pluspim",
			"request": "launch",
			"name": "Minimal Launch",
			"program": ["${file}"]
		}
	]
}
```

A program that uses `syscall` needs the exception handler `kseg.asm`.
The steps are in [Using syscall](syscall.en.md).

When you start debugging, VS Code opens a terminal.
The program's standard input and output are connected to this terminal. The output of `syscall` appears there, and you type input there.
Assembler warnings appear in the Debug Console.

## Delay slots are enabled by default

PlusPim follows MIPS I and emulates the branch, jump, and load delay slots by default.

- The instruction after a branch or jump runs before control moves. It also runs when the branch is not taken
- The instruction after a load reads the old value of the destination register. The instructions after it read the new value

A program written for an environment without delay slots behaves differently in the instruction after a branch or load.
When you write a program for delay slots, put a `nop` after each branch and jump, or an instruction that may run before control moves.
Put a `nop` after the final `jr $ra` of `main` as well.

To disable delay slots, specify options in `args` of `launch.json`.
You can disable branch delay slots and load delay slots separately.

```json
{
	"type": "pluspim",
	"request": "launch",
	"name": "No Delay Slots",
	"program": ["${file}", "${workspaceFolder}/kseg.asm"],
	"args": ["--no-delayed-branches", "--no-delayed-loads"]
}
```

When you disable branch delay slots (`--no-delayed-branches`), use `samples/no-delay-slots/kseg.asm` as the exception handler.
For the details of delay slot behavior, see [Delay slots](runtime.en.md#delay-slots).

## Controls

You can use the usual VS Code debugging controls.
A step advances one source line at a time, pseudo-instructions included.

| Action                | Key (VS Code default)               | Description                                                                   |
| --------------------- | ----------------------------------- | ----------------------------------------------------------------------------- |
| Continue              | `F5`                                | Run until a breakpoint, an exception set to stop, a runtime error, or the end |
| Run Without Debugging | `Ctrl+F5`                           | Run to the end, ignoring breakpoints and exception filters                    |
| Pause                 | `F6`                                | Stop the running program                                                      |
| Step Over             | `F10`                               | Advance one line. For `jal`, advance until the callee returns                 |
| Step Into             | `F11`                               | Advance one line                                                              |
| Step Out              | `Shift+F11`                         | Advance until the current function returns                                    |
| Step Back             | Button on the debug toolbar         | Go back one line                                                              |
| Reverse Continue      | Button on the debug toolbar         | Go back to a breakpoint or the start of execution                             |
| Breakpoint            | Click left of the line number, `F9` | Stop at that line                                                             |

## Views

- The Variables view shows the general-purpose registers under `General`, `pc`, `hi`, and `lo` under `Special`, and `BadVAddr`, `Status`, `Cause`, and `EPC` under `CP0`
- To show the memory at an address, right-click `.data`, `$sp`, or `$gp` under `Memory`, or a register value, and select **View Binary Data**. The first time, VS Code asks you to install the Hex Editor extension
- A function call pushes a frame on the call stack. Select a caller's frame to see the registers at the time of the call
- An exception pushes a frame for the exception handler, and `eret` removes it
- At the end of a line with a pseudo-instruction, VS Code shows the machine instructions it expands to, such as `=> lui $a0, 0x1000; ori $a0, $a0, 0x0000`. Set `pluspim.inlayHints.pseudoInstructions` to `false` to hide them
- In the exception filters of the Breakpoints view, you choose which MIPS exceptions stop execution. Runtime errors always stop

## Launch configuration

You can set the following attributes in `launch.json`.

| Attribute           | Type       | Default              | Description                                                                                                                             |
| ------------------- | ---------- | -------------------- | --------------------------------------------------------------------------------------------------------------------------------------- |
| `program`           | `string[]` | `["${file}"]`        | Files to debug. Give one string or an array. PlusPim places the files in that order. Relative paths are resolved against `cwd`          |
| `cwd`               | `string`   | `${workspaceFolder}` | Absolute directory that relative paths in `program` are resolved against. Without it, write every path in `program` as an absolute path |
| `stopOnEntry`       | `boolean`  | `true`               | Stop at the first instruction. When `false`, run until a breakpoint, an exception, or the end                                           |
| `forceTerminalUtf8` | `boolean`  | `true`               | Switch the terminal to UTF-8 only while the program runs, and restore it on exit. Currently this works only on Windows                  |
| `args`              | `string[]` | `[]`                 | Extra arguments passed to PlusPim (`["--verbose"]`, `["--strict"]`, `["--no-delayed-branches"]`, and so on)                             |
| `trace`             | `boolean`  | `false`              | Show DAP messages in the **PlusPim DAP Trace** channel of the Output panel                                                              |

For the options you can pass in `args`, see [Command line](commandline.en.md).

## Known limitations

- When PlusPim exits, VS Code closes the terminal, so the program's output disappears too. To check the output, put a breakpoint on the last instruction
- On Windows, UTF-8 output is garbled when `forceTerminalUtf8` is `false` and the console code page is not UTF-8 (for example, Shift_JIS). PlusPim restores the code page when it exits, but not when it is killed forcibly
- Pseudo-instruction expansions appear only during debugging. They do not appear while the file has unsaved changes, or after you edit the file once debugging has started
