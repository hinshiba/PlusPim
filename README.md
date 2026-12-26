<div align="center">

<img src="clients/vscode/images/icon.png" width="96" alt="PlusPimのアイコン">

# PlusPim

[![GitHub Release](https://img.shields.io/github/v/release/hinshiba/PlusPim)](https://github.com/hinshiba/PlusPim/releases/latest)
[![.NET 11](https://img.shields.io/badge/.NET-11-512BD4?logo=dotnet)](https://dotnet.microsoft.com/)
[![License: MIT](https://img.shields.io/github/license/hinshiba/PlusPim)](LICENSE)
[![Visual Studio Marketplace](https://img.shields.io/visual-studio-marketplace/v/hinshiba.pluspim?label=VS%20Marketplace&logo=visualstudiocode)](https://marketplace.visualstudio.com/items?itemName=hinshiba.pluspim)
[![Ask DeepWiki](https://deepwiki.com/badge.svg)](https://deepwiki.com/hinshiba/PlusPim)

日本語 | [English](README.en.md)

新しい操作なしで豊富な機能を．

エディタのUIで使えるMIPSエミュレータ兼タイムトラベルデバッガ．

</div>

![VS CodeでMIPSのプログラムをステップ実行し，巻き戻すデモ](docs/images/demo.gif)

PlusPimはMIPSアセンブリのエミュレータ兼タイムトラベルデバッガです．

専用のウィンドウを持たず，VS CodeなどのDAPクライアントのUIで使えます．  
即座に起動し，疑似的なコールスタックなどをサポートし，多くの高級言語のデバッガと同様に使えるだけでなく，巻き戻しをサポートします．

PlusPimはSPIMとは無関係の独立した実装で，SPIMから利用しているのは[テスト](third_party/spim/README.md)だけです．

## 特徴

**好きなエディタを利用可能**

- DAPクライアントを持つ任意のエディタから利用可能
- VS Codeには単一で実行可能な拡張機能を提供
- マルチプラットフォーム

**エミュレーション**

- 選択可能な分岐遅延スロットとロード遅延スロットのエミュレーション

**デバッガとしての機能**

- 擬似的なコールスタック
- 呼び出し (`jal`等) 時のレジスタスナップショット
- ステップオーバー，ステップアウトに対応

**タイムトラベルデバッグ**

- ステップバックと逆続行
- 入力内容の自動での巻き戻し

**アセンブラとリンカ**

- 疑似命令の展開
- 展開先のインレイヒント表示
- 読み込み順に依存しない複数のファイルのリンク
- 警告とエラーの番号付き表示

## 他のエミュレータとの比較

PlusPimは使い慣れたエディタの中で，実行を進めたり戻したりしながらデバッグしたい場合に向いています．

|                    | PlusPim                             | MARS                                     | SPIM, QtSpim              |
| ------------------ | ----------------------------------- | ---------------------------------------- | ------------------------- |
| 操作する場所       | DAPクライアントを持つ任意のエディタ | 専用のGUI，コマンドライン                | 専用のGUI，コマンドライン |
| ステップオーバー   | 対応                                | 非対応                                   | 非対応                    |
| 疑似コールスタック | 対応．+レジスタスナップショット     | 非対応                                   | 非対応                    |
| 巻き戻し           | メモリの限界まで．入力の巻き戻し    | 既定で2000ステップまで．入出力は戻らない | 非対応                    |
| 逆続行             | 対応                                | 非対応                                   | 非対応                    |
| ロード遅延スロット | 対応                                | 非対応                                   | 対応                      |
| 浮動小数点         | 非対応                              | 対応                                     | 対応                      |

## 信頼性と既知の差異

PlusPimは[SPIM](https://sourceforge.net/projects/spimsimulator/)や[SingleStepTests/r3000](https://github.com/SingleStepTests/r3000)のテストケースを用いて十分にテストされています．

仕様による差異

- 未定義動作が発生する場合はエラーを通知して停止する
  - 0除算
  - 分岐遅延スロット上でのジャンプ

対応予定のない機能

- [浮動小数点](docs/user/instructions.md#浮動小数点-cp1) (CP1の命令とアセンブラ指令`.float`, `.double`)

既知の差異 (修正予定)

- 自己書き換えコード
  - データセグメントの実行
  - テキストセグメントへのロード/ストア
- 分岐とジャンプの範囲の制限

詳しくは，[既知の差異](docs/user/runtime.md#既知の差異)を参照してください．

## パフォーマンス

| 計測項目                                                 | 結果 (Core i7-13700K, Windows 11) |
| -------------------------------------------------------- | --------------------------------- |
| 起動して操作可能になるまで                               | 11.6ms                            |
| サンプルの`fact.asm`を最後まで実行したときのピークメモリ | 4.9MB                             |
| 10万命令を実行したときの履歴の大きさ                     | 178KB                             |
| 10万命令の続行 / 逆続行                                  | 6.4ms / 6.8ms                     |

計測の方法は[ベンチマーク](docs/developer/development.md#ベンチマーク)を参照してください．

## はじめる

> [!IMPORTANT]
> 遅延スロットは既定で有効です．  
> 遅延スロットのエミュレーションを無効にするには，`"--no-delayed-branches", "--no-delayed-loads"`を用いてください．

> [!IMPORTANT]
> `syscall`命令を含むプログラムを実行するには例外ハンドラが必要です．  
> サンプルの例外ハンドラ`kseg.asm`を遅延スロットの設定に応じて用いることができます．
>
> - [遅延スロットあり](samples/delay-slots/kseg.asm)
> - [遅延スロットなし](samples/no-delay-slots/kseg.asm)

| 対象                                | 対応状況                     |
| ----------------------------------- | ---------------------------- |
| [PlusPim本体のみ](#PlusPim本体のみ) | ワンラインインストールの提供 |
| [VS Code](#vs-code)                 | 拡張機能を提供               |
| [den-editor](#den-editor)           | den-editor側が公式に対応     |
| Zed                                 | 開発中                       |
| Emacs                               | 開発中                       |
| Neovim                              | 開発中                       |
| Vim                                 | 開発中                       |

### PlusPim本体のみ

PlusPimの実行ファイル`pluspim`だけをインストールします．

LinuxとmacOS

```sh
curl -fsSL https://github.com/hinshiba/PlusPim/releases/latest/download/install.sh | sh
```

Windows (PowerShell)

```powershell
irm https://github.com/hinshiba/PlusPim/releases/latest/download/install.ps1 | iex
```

バージョンやインストール先の指定と，スクリプトを使わない方法は[PlusPim本体のみをインストールする](docs/user/install.md)を参照してください．

### VS Code

1. VS Codeの拡張機能ビューで`hinshiba.pluspim`を検索し，**PlusPim for VS Code**をインストールする
2. MIPSアセンブリのファイル (`.asm`か`.s`) を開き，`F5`を押す．`launch.json`がなければ，作成を求められるので**PlusPim Debugger**を選ぶ
3. `syscall`を使うプログラムでは，例外ハンドラ`kseg.asm`を`launch.json`の`program`に加える．手順は[syscallの使い方](docs/user/syscall.md)にある

### den-editor

> [!NOTE]
> den-editor v1.2.0に組み込まれた設定は，現在のPlusPimの起動方法に対応していません．
> 修正を含むバージョンがリリースされるまでは，[`mips.toml`](https://github.com/K16858/den-editor/blob/main/docs/examples/default/debuggers/mips.toml)を`~/.config/den/debuggers/` (Windowsでは`%APPDATA%\den\debuggers\`) に置いてください．

[den-editor](https://github.com/K16858/den-editor)は，標準のMIPSデバッガとしてPlusPimを起動します．

1. [PlusPimの実行ファイルをインストール](#PlusPim本体のみ)する
2. 例外ハンドラ[`kseg.asm`](samples/delay-slots/kseg.asm)をワークスペースの直下に置く．ワークスペースは`den`に渡したディレクトリか，渡したファイルのあるディレクトリである．サンプル設定のden-editorは`kseg.asm`を常に読み込むので，`syscall`を使わないプログラムでも必要である
3. MIPSアセンブリのファイル (`.asm`) を開き，`F5`を押す

## ドキュメント

| ドキュメント                                              | 内容                                                                           |
| --------------------------------------------------------- | ------------------------------------------------------------------------------ |
| [syscallの使い方](docs/user/syscall.md)                   | 例外ハンドラの読み込み，`syscall`の呼び方，プログラムの終え方                  |
| [PlusPim本体のみをインストールする](docs/user/install.md) | 実行ファイルのインストールと，バージョンやインストール先の指定                 |
| [命令の対応状況](docs/user/instructions.md)               | 疑似命令を含む命令の対応状況                                                   |
| [アセンブラ指令](docs/user/assembler_directives.md)       | `.data`や`.utf-8z`などのアセンブラ指令の対応状況と仕様                         |
| [アセンブラ](docs/user/assembler.md)                      | セグメント，ラベル，複数ファイル，診断の一覧                                   |
| [ランタイム](docs/user/runtime.md)                        | レジスタの初期値，ランタイムコール，遅延スロット，ランタイムエラー，既知の差異 |
| [コマンドライン](docs/user/commandline.md)                | サブコマンドとオプション                                                       |
| [DAPクライアントとの接続](docs/user/connection.md)        | `debug connect`と`debug listen`, `launch`要求，ターミナルの符号化              |
| [VS Codeで使う](docs/user/vscode.md)                      | インストール，操作，起動構成，遅延スロットの切り替え                           |
| [VS Code拡張機能](clients/vscode/README.md)               | Marketplaceに載せている拡張機能の説明 (英語)                                   |
| [変更履歴](CHANGELOG.md)                                  | PlusPim本体の変更履歴                                                          |

開発に参加する場合は[CONTRIBUTING.md](CONTRIBUTING.md)を参照してください．

## ライセンス

[MIT](LICENSE)

`third_party/spim/`のテストは[BSD-3-Clause](third_party/spim/LICENSE)です．

このプロジェクトの初版は講義「オブジェクト指向言語」の課題として作成されました．
現在は独立して開発されています．
