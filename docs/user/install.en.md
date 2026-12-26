# Installing only PlusPim itself

[日本語](install.md) | English

> This is an LLM translation of [the Japanese original](install.md). If the two differ, the Japanese original is correct. We apologize for any mistakes; suggestions via an issue or a pull request are greatly appreciated.

PlusPim itself is a single executable, `pluspim`, and you do not need to install .NET.
The VS Code extension includes the executable, so to use PlusPim in VS Code, see [Using PlusPim in VS Code](vscode.en.md).

## Use the install script

The install script downloads the executable for your platform from [Releases](https://github.com/hinshiba/PlusPim/releases), verifies it with `SHA256SUMS`, and installs it for the current user.

On Linux and macOS, it installs to `~/.local/bin`.
It does not change `PATH`, so if `~/.local/bin` is not in `PATH`, add the `export` statement that the script prints to your shell profile.

```sh
curl -fsSL https://github.com/hinshiba/PlusPim/releases/latest/download/install.sh | sh
```

On Windows, run it in PowerShell.
It installs to `%LOCALAPPDATA%\Programs\PlusPim` and adds that directory to the user `PATH`.

```powershell
irm https://github.com/hinshiba/PlusPim/releases/latest/download/install.ps1 | iex
```

Reopen the terminal and check that the version is displayed.

```sh
pluspim --version
```

### Choose the version or the install directory

You can change its behavior with the following environment variables.

| Environment variable  | Description                                                                                                            |
| --------------------- | ---------------------------------------------------------------------------------------------------------------------- |
| `PLUSPIM_VERSION`     | Version to install. The default is the latest release. You must set it to install a prerelease                         |
| `PLUSPIM_TARGET`      | Target, such as `linux-glibc-x64`, `osx-arm64`, or `win-x64`. By default the script detects it from the running system |
| `PLUSPIM_INSTALL_DIR` | Directory to install to                                                                                                |

```sh
curl -fsSL https://github.com/hinshiba/PlusPim/releases/latest/download/install.sh | PLUSPIM_VERSION=0.7.0 sh
```

## Install without the script

Download `pluspim-<version>-<target>.zip` or `.tar.gz` from Releases, extract it, and put `pluspim` (`pluspim.exe` on Windows) in a directory in `PATH`.
The list of targets, their requirements, and the contents of each archive are in [Releases and distributions](../developer/release.md#target) (Japanese).

## Use it from an editor

PlusPim implements DAP, so you can use it from editors that have a DAP client (nvim-dap for Neovim, dape for Emacs, vimspector for Vim, and others).
For how to start and connect, see [Connecting to a DAP client](connection.en.md). For the list of options, see [Command line](commandline.en.md).
