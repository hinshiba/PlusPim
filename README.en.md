<div align="center">

<img src="clients/vscode/images/icon.png" width="96" alt="PlusPim icon">

# PlusPim

[![GitHub Release](https://img.shields.io/github/v/release/hinshiba/PlusPim)](https://github.com/hinshiba/PlusPim/releases/latest)
[![.NET 11](https://img.shields.io/badge/.NET-11-512BD4?logo=dotnet)](https://dotnet.microsoft.com/)
[![License: MIT](https://img.shields.io/github/license/hinshiba/PlusPim)](LICENSE)
[![Visual Studio Marketplace](https://img.shields.io/visual-studio-marketplace/v/hinshiba.pluspim?label=VS%20Marketplace&logo=visualstudiocode)](https://marketplace.visualstudio.com/items?itemName=hinshiba.pluspim)
[![Ask DeepWiki](https://deepwiki.com/badge.svg)](https://deepwiki.com/hinshiba/PlusPim)

[日本語](README.md) | English

Rich features with no new controls to learn.

A MIPS emulator and time-travel debugger that you use through your editor's UI.

</div>

> This is an LLM translation of [the Japanese original](README.md). If the two differ, the Japanese original is correct. We apologize for any mistakes; suggestions via an issue or a pull request are greatly appreciated.

![Demo of stepping through a MIPS program in VS Code and rewinding it](docs/images/demo.gif)

PlusPim is an emulator and time-travel debugger for MIPS assembly.

It has no window of its own. You use it through the UI of a DAP client such as VS Code.  
It starts instantly and supports features such as a simulated call stack, so you can use it like the debuggers of many high-level languages. It also supports rewinding.

PlusPim is an independent implementation that is not related to SPIM. The only thing it uses from SPIM is its [tests](third_party/spim/README.md) (Japanese).

## Features

**Use the editor you like**

- Works from any editor that has a DAP client
- Provides a self-contained extension for VS Code
- Multi-platform

**Emulation**

- Optional emulation of branch delay slots and load delay slots

**Debugger features**

- Simulated call stack
- Register snapshots at each call (`jal` and others)
- Step over and step out

**Time-travel debugging**

- Step back and reverse continue
- Automatic rewinding of input

**Assembler and linker**

- Expansion of pseudo-instructions
- Inlay hints that show the expansion
- Linking of multiple files regardless of the order you load them in
- Numbered warnings and errors

## Comparison with other emulators

PlusPim suits you if you want to debug in the editor you are used to, moving execution both forward and backward.

|                      | PlusPim                                     | MARS                                                         | SPIM, QtSpim              |
| -------------------- | ------------------------------------------- | ------------------------------------------------------------ | ------------------------- |
| Where you operate it | Any editor that has a DAP client            | Its own GUI, command line                                    | Its own GUI, command line |
| Step over            | Supported                                   | Not supported                                                | Not supported             |
| Simulated call stack | Supported, with register snapshots          | Not supported                                                | Not supported             |
| Rewinding            | As far as memory allows. Also rewinds input | Up to 2000 steps by default. Does not rewind input or output | Not supported             |
| Reverse continue     | Supported                                   | Not supported                                                | Not supported             |
| Load delay slots     | Supported                                   | Not supported                                                | Supported                 |
| Floating point       | Not supported                               | Supported                                                    | Supported                 |

## Reliability and known differences

PlusPim is thoroughly tested with test cases from [SPIM](https://sourceforge.net/projects/spimsimulator/) and [SingleStepTests/r3000](https://github.com/SingleStepTests/r3000).

Differences by design

- PlusPim reports an error and stops when undefined behavior occurs
  - Division by zero
  - A jump in a branch delay slot

Features with no plan for support

- [Floating point](docs/user/instructions.en.md#floating-point-cp1) (CP1 instructions and the assembler directives `.float` and `.double`)

Known differences (to be fixed)

- Self-modifying code
  - Executing the data segment
  - Loads from and stores to the text segment
- Range limits of branches and jumps

For details, see [Known differences](docs/user/runtime.en.md#known-differences).

## Performance

| Measurement                                               | Result (Core i7-13700K, Windows 11) |
| --------------------------------------------------------- | ----------------------------------- |
| From launch until you can operate it                      | 11.6ms                              |
| Peak memory when running the sample `fact.asm` to the end | 4.9MB                               |
| History size after executing 100,000 instructions         | 178KB                               |
| Continue / reverse continue over 100,000 instructions     | 6.4ms / 6.8ms                       |

For how these were measured, see [Benchmarks](docs/developer/development.md#ベンチマーク) (Japanese).

## Get started

> [!IMPORTANT]
> Delay slots are enabled by default.  
> To disable delay slot emulation, use `"--no-delayed-branches", "--no-delayed-loads"`.

> [!IMPORTANT]
> To run a program that contains the `syscall` instruction, you need an exception handler.  
> You can use the sample exception handler `kseg.asm` that matches your delay slot settings.
>
> - [With delay slots](samples/delay-slots/kseg.asm)
> - [Without delay slots](samples/no-delay-slots/kseg.asm)

| Target                        | Support                            |
| ----------------------------- | ---------------------------------- |
| [PlusPim only](#pluspim-only) | One-line install available         |
| [VS Code](#vs-code)           | Extension available                |
| [den-editor](#den-editor)     | Officially supported by den-editor |
| Zed                           | In development                     |
| Emacs                         | In development                     |
| Neovim                        | In development                     |
| Vim                           | In development                     |

### PlusPim only

This installs only the PlusPim executable, `pluspim`.

Linux and macOS

```sh
curl -fsSL https://github.com/hinshiba/PlusPim/releases/latest/download/install.sh | sh
```

Windows (PowerShell)

```powershell
irm https://github.com/hinshiba/PlusPim/releases/latest/download/install.ps1 | iex
```

To choose the version or the install directory, or to install without the script, see [Installing only PlusPim itself](docs/user/install.en.md).

### VS Code

1. In the VS Code Extensions view, search for `hinshiba.pluspim` and install **PlusPim for VS Code**
2. Open a MIPS assembly file (`.asm` or `.s`) and press `F5`. If there is no `launch.json`, VS Code asks you to create one. Select **PlusPim Debugger**
3. For a program that uses `syscall`, add the exception handler `kseg.asm` to `program` in `launch.json`. The steps are in [Using syscall](docs/user/syscall.en.md)

### den-editor

> [!NOTE]
> The configuration built into den-editor v1.2.0 does not support the current way of starting PlusPim.
> Until a version with the fix is released, put [`mips.toml`](https://github.com/K16858/den-editor/blob/main/docs/examples/default/debuggers/mips.toml) in `~/.config/den/debuggers/` (`%APPDATA%\den\debuggers\` on Windows).

[den-editor](https://github.com/K16858/den-editor) starts PlusPim as its standard MIPS debugger.

1. [Install the PlusPim executable](#pluspim-only)
2. Put the exception handler [`kseg.asm`](samples/delay-slots/kseg.asm) directly under the workspace. The workspace is the directory you passed to `den`, or the directory that contains the file you passed. With the sample configuration, den-editor always loads `kseg.asm`, so you need it even for a program that does not use `syscall`
3. Open a MIPS assembly file (`.asm`) and press `F5`

## Documentation

| Document                                                     | Contents                                                                                   |
| ------------------------------------------------------------ | ------------------------------------------------------------------------------------------ |
| [Using syscall](docs/user/syscall.en.md)                     | Loading the exception handler, calling `syscall`, and ending a program                     |
| [Installing only PlusPim itself](docs/user/install.en.md)    | Installing the executable, and choosing the version or the install directory               |
| [Instruction support](docs/user/instructions.en.md)          | Support status of instructions, pseudo-instructions included                               |
| [Assembler directives](docs/user/assembler_directives.en.md) | Support status and specification of assembler directives such as `.data` and `.utf-8z`     |
| [Assembler](docs/user/assembler.en.md)                       | Segments, labels, multiple files, and the list of diagnostics                              |
| [Runtime](docs/user/runtime.en.md)                           | Initial register values, runtime calls, delay slots, runtime errors, and known differences |
| [Command line](docs/user/commandline.en.md)                  | Subcommands and options                                                                    |
| [Connecting to a DAP client](docs/user/connection.en.md)     | `debug connect` and `debug listen`, the `launch` request, and terminal encoding            |
| [Using PlusPim in VS Code](docs/user/vscode.en.md)           | Installation, controls, launch configurations, and switching delay slots on and off        |
| [VS Code extension](clients/vscode/README.md)                | Description of the extension published on the Marketplace (in English)                     |
| [Changelog](CHANGELOG.en.md)                                 | Changelog of PlusPim itself                                                                |

To take part in development, see [CONTRIBUTING.en.md](CONTRIBUTING.en.md).

## License

[MIT](LICENSE)

The tests in `third_party/spim/` are under [BSD-3-Clause](third_party/spim/LICENSE).

The first version of this project was made as an assignment for the course "Object-Oriented Languages".
It is now developed independently.
