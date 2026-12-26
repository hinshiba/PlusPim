# 開発者向けドキュメント

PlusPimの開発に必要な情報をまとめる．
利用者向けの情報は[README](../../README.md)と[`docs/user/`](../user)にある．

## 前提条件

- [.NET SDK](https://dotnet.microsoft.com/download)
  - 必要なバージョンは`global.json`を参照する

VS Code拡張機能を開発する場合

- VS Code
- [Bun](https://bun.sh/)
  - 必要なバージョンは`package.json`を参照する

## リポジトリの構成

| パス              | 内容                                   |
| ----------------- | -------------------------------------- |
| `src/`            | PlusPim本体 (.NET)                     |
| `tests/`          | PlusPimのテスト                        |
| `benchmarks/`     | ベンチマーク                           |
| `clients/`        | 各種クライアント                       |
| `samples/`        | 動作確認用のMIPSアセンブリ             |
| `third_party/`    | 他の実装から取り込んだテスト           |
| `docs/user/`      | 利用者向けのドキュメント               |
| `docs/developer/` | 開発者向けのドキュメント               |
| `docs/agents/`    | AIエージェントのスキルが読む設定       |
| `scripts/`        | ビルド，検査，インストールのスクリプト |

## アーキテクチャ

PlusPimは次のプロジェクトに分かれ，左のプロジェクトが右のプロジェクトを呼ぶ．

`PlusPim (CLI)` → `PlusPim.Adapter (DAPサーバ)` → `PlusPim.Usecase (デバッグセッション)` → `PlusPim.Asm (アセンブラ)`, `PlusPim.Dbg (実行と履歴)` → `PlusPim.Image (プログラムイメージ)` → `PlusPim.Instructions (命令セット)`

主なクラスの依存は[architecture.puml](architecture.puml)にある．
用語は[GLOSSARY.md](../../GLOSSARY.md)に従う．

## ビルドとテスト

リポジトリのルートで実行する．

```sh
dotnet build PlusPim.slnx
dotnet test --solution PlusPim.slnx
dotnet test --project tests/PlusPim.Instructions.Tests
```

テストの仕様は[`docs/developer/tests/`](tests)にある．
SPIMとSingleStepTestsによる適合テストの取得と実行は[外部のテストとの適合](tests/conformance.md)を参照する．

単体の実行ファイルは`dotnet publish`で作る．

```sh
dotnet publish src/PlusPim/PlusPim.csproj -c Release -r <rid> -o ./out
```

publishの設定は`src/PlusPim/PlusPim.csproj`にだけ書く．

配布物の形式は[リリースと配布物](release.md)にある．

## ベンチマーク

`benchmarks/PlusPim.Benchmarks`は，配布形態の実行ファイルをDAPクライアントとして操作し，利用者から見える時間とメモリを測る．

| ベンチマーク  | 計測するもの                                                                 |
| ------------- | ---------------------------------------------------------------------------- |
| `Dap.Startup` | 起動して`launch`を済ませ，最初の命令で止まるまでの時間                       |
| `Dap.Fact`    | `samples/delay-slots/fact.asm`を最後まで実行する時間とピークメモリ           |
| `History.*`   | `benchmarks/workloads/loop.asm`をN命令だけ続行，逆続行する時間と履歴の大きさ |

比べる2つの実行ファイルを環境変数`PLUSPIM_CURRENT`と`PLUSPIM_V050`で渡す．

```sh
PLUSPIM_CURRENT=./out/pluspim PLUSPIM_V050=<v0.5.0のPlusPim> dotnet run -c Release --project benchmarks/PlusPim.Benchmarks -- --filter "*"
```

結果は`BenchmarkDotNet.Artifacts/results/`に出力する．
`Rscript benchmarks/plot.R`はv0.5.0との比較のグラフを`BenchmarkDotNet.Artifacts/comparison/`に描く．
アセンブラだけを測る場合は`benchmarks/PlusPim.Asm.Benchmarks`を実行する．

## VS Code拡張機能の開発

`clients/vscode`で実行する．

```sh
bun install
bun run compile
bun run dotnet:debug:win
```

`dotnet:debug:win`はPlusPimのDebugビルドを`clients/vscode/bin/debug`に出力する．
Linuxでは`dotnet publish ../../src/PlusPim/PlusPim.csproj -c Debug -r linux-x64 -o ./bin/debug`を実行する．
拡張機能を開発モードで起動したときは，`bin/debug`にバイナリがあればそれを使う．

動作確認には`samples/`のファイルを使える．

| コマンド                           | 内容                                                               |
| ---------------------------------- | ------------------------------------------------------------------ |
| `bun run package:win32-x64`        | `win-x64`の実行ファイルをpublishし，プラットフォーム別のVSIXを作る |
| `bun run package:linux-x64`        | `linux-x64`について同じ                                            |
| `bun run package:darwin-x64`       | `osx-x64` (Intel Mac) について同じ                                 |
| `bun run package:darwin-arm64`     | `osx-arm64` (Apple Silicon) について同じ                           |
| `bun run dotnet:publish:win`       | `win-x64`の実行ファイルを`bin/release`にpublishするだけ            |
| `bun run dotnet:publish:linux`     | `linux-x64`の実行ファイルを`bin/release`にpublishするだけ          |
| `bun run dotnet:publish:mac-x64`   | `osx-x64`の実行ファイルを`bin/release`にpublishするだけ            |
| `bun run dotnet:publish:mac-arm64` | `osx-arm64`の実行ファイルを`bin/release`にpublishするだけ          |
| `bun run dotnet:debug:win`         | Debugビルドを`bin/debug`に出力する．VSIXには含めない               |

ほかのターゲット (`win32-arm64`, `linux-arm64`, `alpine-x64`, `alpine-arm64`) は`bun scripts/vsix.ts <target>`で作る．
`--publish-only`を付けると実行ファイルのpublishだけを，`--package-only`を付けると`bin/release`にある実行ファイルからVSIXの作成だけを行う．

`win32-x64`と`linux-x64`はNative AOTでコンパイルするので，それぞれWindowsとLinuxでpublishする．
`linux-x64`はglibc 2.28を要件に保つため，`scripts/build/publish.sh`がAlmaLinux 8のコンテナでpublishする．

ほかのターゲットは単一ファイル，トリミング，ReadyToRunで，別のOSからpublishできる．

## 規約

- コーディング規約は[STYLE.md](STYLE.md)にある
- 機械的に検査できる規約は`scripts/lint/`に置き，CIがすべて実行する
  - 書き方は[scripts/lint/README.md](../../scripts/lint/README.md)にある
