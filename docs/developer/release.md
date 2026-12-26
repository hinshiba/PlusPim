# リリースと配布物

PlusPimのReleaseに添付するファイルの仕様と，リリースの手順を定める．
v0.5.0より後のリリースはこれに従うものとする．

## インストーラの環境変数

`install.sh`と`install.ps1`は次の環境変数を受け付ける．

| 変数                  | 内容                         | 既定値                                                                     |
| --------------------- | ---------------------------- | -------------------------------------------------------------------------- |
| `PLUSPIM_VERSION`     | インストールするバージョン   | 最新のリリース                                                             |
| `PLUSPIM_TARGET`      | 取得するアーカイブのtarget   | 実行環境から判定                                                           |
| `PLUSPIM_INSTALL_DIR` | インストール先のディレクトリ | `~/.local/bin` (Linux, macOS), `%LOCALAPPDATA%\Programs\PlusPim` (Windows) |

- `PLUSPIM_VERSION`は先頭の`v`があってもよい
  - `<major>.<minor>.<patch>`に，必要なら`-`か`+`で始まる接尾辞が付いた形式のみ受け付ける
- `PLUSPIM_TARGET`は[target](#target)の8つのいずれか
  - 自動判定が誤るときや，インストール後に`--version`が動かないときに指定する
  - `install.sh`はLinuxとmacOSの6つ，`install.ps1`は`win-*`の2つのみ受け付ける

```sh
curl -fsSL https://github.com/hinshiba/PlusPim/releases/latest/download/install.sh | PLUSPIM_VERSION=0.6.0-rc.1 sh
```

## タグとバージョン

- タグは`v<version>`とする
  - 例
    - `v0.6.0`
    - `v0.6.0-rc.1`
- `<version>`は`src/PlusPim/PlusPim.csproj`の`<Version>`と一致させる
  - リリースCIにおいて検証する
- `<version>`に`-`を含むものはプレリリースとして作成する

プレリリースは`releases/latest`の対象にならないので，インストーラで入れるには`PLUSPIM_VERSION`を指定する．

## 添付ファイル

| ファイル                            | 内容                           |
| ----------------------------------- | ------------------------------ |
| `pluspim-<version>-<target>.zip`    | Windows向けのアーカイブ        |
| `pluspim-<version>-<target>.tar.gz` | LinuxとmacOS向けのアーカイブ   |
| `install.sh`                        | LinuxとmacOS向けのインストーラ |
| `install.ps1`                       | Windows向けのインストーラ      |
| `SHA256SUMS`                        | 上記すべてのファイルのSHA-256  |

### target

`<target>`は次の8つである．
.NETのRIDとはglibcのLinuxだけ名前が異なる．

| target              | .NET RID           | 形式      |
| ------------------- | ------------------ | --------- |
| `win-x64`           | `win-x64`          | `.zip`    |
| `win-arm64`         | `win-arm64`        | `.zip`    |
| `linux-glibc-x64`   | `linux-x64`        | `.tar.gz` |
| `linux-glibc-arm64` | `linux-arm64`      | `.tar.gz` |
| `linux-musl-x64`    | `linux-musl-x64`   | `.tar.gz` |
| `linux-musl-arm64`  | `linux-musl-arm64` | `.tar.gz` |
| `osx-x64`           | `osx-x64`          | `.tar.gz` |
| `osx-arm64`         | `osx-arm64`        | `.tar.gz` |

wingetのマニフェスト等のためWindows向けはzipとする．

musl向けの実行ファイルは`libstdc++`と`libgcc`を動的リンクするため，Alpineでは`apk add libstdc++ libgcc`が必要である．
`linux-glibc-x64`はglibc 2.28以降が必要である．

### アーカイブの構成

アーカイブはトップレベルのディレクトリを持たず，次のファイルを直接含む．

- `pluspim` (Windowsでは`pluspim.exe`)
- `LICENSE`
- `README.md`

`pluspim`は.NETランタイムを含む単一ファイルの実行ファイルで，ほかのファイルなしで動く．
[scripts/build/publish.sh](../../scripts/build/publish.sh)でpublishする．
publishの設定は[src/PlusPim/PlusPim.csproj](../../src/PlusPim/PlusPim.csproj)にだけ置き，コマンドラインでは渡さない．
[scripts/lint/msbuild-props.sh](../../scripts/lint/msbuild-props.sh)がこれを検査する．

| target                       | 形式                                 |
| ---------------------------- | ------------------------------------ |
| `win-x64`, `linux-glibc-x64` | Native AOT                           |
| 上記以外                     | 単一ファイル，トリミング，ReadyToRun |

- Native AOTはターゲットと同じOSでしかビルドできないので，ReleaseワークフローはそれぞれのOSのrunnerでビルドする
- `linux-glibc-x64`はビルドしたホストのglibcにリンクされるので，AlmaLinux 8のコンテナでビルドし，glibc 2.28以降で動くことをverifyで確かめる
- 単一ファイルとReadyToRunの組み合わせは，SDKの既定でCompositeになる
- `InvariantGlobalization`が有効なので，ICUは不要である
- SDKは`global.json`で固定する

### `SHA256SUMS`

GNU coreutilsの`sha256sum --text`の形式である．

```
<sha256>  pluspim-0.6.0-linux-glibc-x64.tar.gz
```

Linuxでは`sha256sum -c --ignore-missing SHA256SUMS`で検証できる．
インストーラは，取得したアーカイブの名前と完全に一致する行がない場合や，ハッシュが一致しない場合は，展開する前に失敗する．
