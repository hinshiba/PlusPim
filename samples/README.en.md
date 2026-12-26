# Samples

[日本語](README.md) | English

> This is an LLM translation of [the Japanese original](README.md). If the two differ, the Japanese original is correct. We apologize for any mistakes; suggestions via an issue or a pull request are greatly appreciated.

MIPS assembly programs for checking that PlusPim works.
The same programs are split into two directories, with and without [delay slots](../docs/user/runtime.en.md#delay-slots).

| Directory         | Launch options                                |
| ----------------- | --------------------------------------------- |
| `delay-slots/`    | None                                          |
| `no-delay-slots/` | `--no-delayed-branches`, `--no-delayed-loads` |

The programs use `syscall`, so load the `kseg.asm` in the same directory with them.
If you open this directory in VS Code, you can launch the open file with `Delay Slots` or `No Delay Slots` in `.vscode/launch.json`.
