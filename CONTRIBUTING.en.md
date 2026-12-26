# Contributing to PlusPim

[日本語](CONTRIBUTING.md) | English

> This is an LLM translation of [the Japanese original](CONTRIBUTING.md). If the two differ, the Japanese original is correct. We apologize for any mistakes; suggestions via an issue or a pull request are greatly appreciated.

Bug reports, feature suggestions, and pull requests are welcome.
You can write issues and pull requests in either English or Japanese.

## Bug reports and feature suggestions

Choose a template on the [new issue page](https://github.com/hinshiba/PlusPim/issues/new/choose) and fill it in.

- For differences from SPIM and other implementations, check [Known differences](docs/user/runtime.en.md#known-differences) first
- Do not report vulnerabilities in an issue. Follow the [security policy](SECURITY.en.md) instead

## Pull requests

For a large change, please discuss it in an issue before you start on the implementation.

1. Fork the repository and create a branch from `main`
2. Make your change, and add tests for any change in behavior
3. Make sure the checks below pass
4. Open a pull request against `main`

```sh
dotnet format --verify-no-changes PlusPim.slnx
dotnet build PlusPim.slnx
dotnet test --solution PlusPim.slnx
for check in scripts/lint/*.sh; do sh "$check"; done
```

CI runs the same checks on your pull request.

The development environment, the repository layout, and how to build the VS Code extension are in the [developer documentation](docs/developer/development.md) (Japanese). The style rules are in the [coding conventions](docs/developer/STYLE.md) (Japanese).

## License

Your contributions will be released under the [MIT License](LICENSE), the same license as PlusPim.
