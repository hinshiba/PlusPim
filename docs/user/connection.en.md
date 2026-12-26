# Connecting to a DAP client

[日本語](connection.md) | English

> This is an LLM translation of [the Japanese original](connection.md). If the two differ, the Japanese original is correct. We apologize for any mistakes; suggestions via an issue or a pull request are greatly appreciated.

PlusPim connects the standard input and output of the debuggee directly to your terminal.
This leaves encoding-dependent work, such as `print_char`, to the terminal instead of PlusPim.
PlusPim handles the input and output of the debuggee as raw bytes and does not convert encodings.

For this reason, DAP communication does not use standard input and output. It uses TCP.
In debug mode (the `debug` subcommand), you must choose one of the following connection methods as a subcommand.

## `debug connect <ip:port>`

The client listens first, and PlusPim connects to it.

1. The client listens on port 0 and gets the actual port that the OS assigned
2. The client starts PlusPim in a terminal and passes `debug connect 127.0.0.1:<actual port>`
3. PlusPim connects

PlusPim tries to connect only once and does not retry.
If it cannot connect within 5 seconds, it writes a message to standard error and exits with exit code 1.

The VS Code extension uses this method.

## `debug listen <ip:port>`

PlusPim listens, and the client connects.
If you give port 0, PlusPim uses a free port that the OS assigns.
PlusPim takes the first connection as the DAP connection and accepts no later connections.

When PlusPim starts listening, it reports the actual address on one line of standard error.

```
DAP server listening at: 127.0.0.1:<actual port>
```

The client can read this line to learn where to connect.
This method is for clients that do not support `debug connect`, and for clients that do not want to start PlusPim themselves.

## The `launch` request

After connecting, the client sends an `initialize` request and a `launch` request.
You can give the following arguments to `launch`.

| Argument      | Default    | Description                                                                                                            |
| ------------- | ---------- | ---------------------------------------------------------------------------------------------------------------------- |
| `program`     | (required) | Path of an assembly file as a string, or an array of such paths                                                        |
| `cwd`         |            | Absolute directory that relative paths in `program` are resolved against. Without it, you can give only absolute paths |
| `stopOnEntry` | `true`     | Stop at the first instruction right after loading                                                                      |
| `noDebug`     | `false`    | Run without breakpoints and exception filters                                                                          |

```json
{ "program": ["main.asm", "kseg.asm"], "cwd": "/path/to/project", "stopOnEntry": true }
```

PlusPim accepts only clients whose lines and columns start at 1 and that identify sources by path.
These are the defaults of `linesStartAt1`, `columnsStartAt1`, and `pathFormat` in `initialize`.
For a program that uses `syscall`, add the exception handler `kseg.asm` to `program`.
For details, see [Using syscall](syscall.en.md).

Delay slots are enabled by default.
To disable them, pass `--no-delayed-branches` and `--no-delayed-loads` when you start PlusPim.

```sh
pluspim debug listen 127.0.0.1:0 --no-delayed-branches --no-delayed-loads
```

## Terminal and encoding

PlusPim writes the input and output of the debuggee as raw bytes to the standard input and output of the terminal it runs in.

- `print_char` writes the low byte of `$a0` as it is
- `print_string` writes the bytes up to the NUL as they are
- `read_char` returns one byte from the input

If you print a UTF-8 string one byte at a time with `print_char`, it still displays correctly when the terminal interprets it as UTF-8.
Which encoding the output displays in depends on the terminal settings.

### `--force-terminal-utf8`

Switches the terminal to UTF-8 only while PlusPim runs.
Without UTF-8 in the terminal, UTF-8 bytes embedded with the `.utf-8z` assembler directive display as garbled text. This option addresses that.

- Only Windows is supported now. PlusPim switches the console output and input code pages to 65001 (UTF-8)
- PlusPim does not guarantee that it restores the terminal to its original encoding
