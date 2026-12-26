# Command line

[日本語](commandline.md) | English

> This is an LLM translation of [the Japanese original](commandline.md). If the two differ, the Japanese original is correct. We apologize for any mistakes; suggestions via an issue or a pull request are greatly appreciated.

This document explains how to use the PlusPim command line.

```
pluspim [-h | --help] [-V | --version]
pluspim debug <connect | listen> <ip:port> [options]
pluspim runtime [options] <file>...
```

## Subcommands

You choose the mode of operation with a subcommand.

### `debug`

Starts PlusPim in debugger mode, which accepts requests from a DAP client.

```
pluspim debug connect <ip:port> [options]
pluspim debug listen <ip:port> [options]
```

You must give the connection method as the subcommand `connect` or `listen`.
Give `<ip:port>` in the form `IPv4:port` or `[IPv6]:port`.

- `connect`: Connects to a DAP client that is listening. The port is 1 to 65535
- `listen`: Listens for a connection from a DAP client. The port is 0 to 65535. With 0, PlusPim uses a free port

For how each one works, see [Connecting to a DAP client](connection.en.md).

```
pluspim debug listen 127.0.0.1:0
```

### `runtime`

Not implemented yet.

Runs the program to the end without the debugger features.

```
pluspim runtime [options] <file>...
```

## Options

- `--help`, `-h`, `-?`: Shows the PlusPim version and hash, and the list of subcommands and options
- `--version`, `-V`: Shows the PlusPim version and hash

Options for the `debug` and `runtime` subcommands

- `--verbose`, `-v`: Writes logs to standard error
- `--strict`: Treats all assembler warnings as errors. For the list of warnings, see [Assembler](assembler.en.md)
- `--no-delayed-branches`: Disables the delay slots of branches and jumps
- `--no-delayed-loads`: Disables the delay slots of loads
- `--force-terminal-utf8`: Switches the terminal to UTF-8
- `--attach`: Attaches the .NET debugger, for debugging PlusPim itself

For delay slots, see [Delay slots](runtime.en.md#delay-slots).

## Files

With the `runtime` subcommand, PlusPim cannot tell a file name that starts with `-` from an option, so add a path, as in `./-main.asm`.
