# PlusPim本体のみをインストールする

日本語 | [English](install.en.md)

PlusPim本体は単一の実行ファイル`pluspim`で，.NETのインストールは要りません．
VS Codeで使う場合は，拡張機能が実行ファイルを同梱しているので，[VS Codeで使う](vscode.md)を参照してください．

## インストールスクリプトを使う

インストールスクリプトは，[Releases](https://github.com/hinshiba/PlusPim/releases)から使っている環境に合った実行ファイルをダウンロードし，`SHA256SUMS`で検証してからユーザー単位でインストールします．

LinuxとmacOSでは`~/.local/bin`にインストールします．
`PATH`は変更しないので，`~/.local/bin`が`PATH`にない場合は，スクリプトが表示する`export`文をシェルの設定ファイルに追加してください．

```sh
curl -fsSL https://github.com/hinshiba/PlusPim/releases/latest/download/install.sh | sh
```

WindowsではPowerShellで実行します．
`%LOCALAPPDATA%\Programs\PlusPim`にインストールし，ユーザーの`PATH`に追加します．

```powershell
irm https://github.com/hinshiba/PlusPim/releases/latest/download/install.ps1 | iex
```

ターミナルを開き直し，バージョンが表示されることを確認します．

```sh
pluspim --version
```

### バージョンやインストール先を指定する

次の環境変数で動作を変えられます．

| 環境変数              | 内容                                                                                |
| --------------------- | ----------------------------------------------------------------------------------- |
| `PLUSPIM_VERSION`     | インストールするバージョン．既定値は最新のリリースで，プレリリースは指定が必要      |
| `PLUSPIM_TARGET`      | `linux-glibc-x64`, `osx-arm64`, `win-x64`などのターゲット．既定値は実行環境から判定 |
| `PLUSPIM_INSTALL_DIR` | インストール先のディレクトリ                                                        |

```sh
curl -fsSL https://github.com/hinshiba/PlusPim/releases/latest/download/install.sh | PLUSPIM_VERSION=0.7.0 sh
```

## スクリプトを使わずにインストールする

Releasesから`pluspim-<version>-<target>.zip`か`.tar.gz`をダウンロードして展開し，`pluspim` (Windowsでは`pluspim.exe`) を`PATH`にあるディレクトリに置きます．
ターゲットの一覧と動作に必要な環境，各アーカイブの中身は[リリースと配布物](../developer/release.md#target)にあります．

## エディタから使う

PlusPimはDAPを実装しているので，DAPクライアントを持つエディタ (Neovimのnvim-dap，Emacsのdape，Vimのvimspectorなど) から使えます．
起動と接続の方法は[DAPクライアントとの接続](connection.md)を，オプションの一覧は[コマンドライン](commandline.md)を参照してください．
