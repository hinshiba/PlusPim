# コマンドライン

日本語 | [English](commandline.en.md)

PlusPimのコマンドラインの使い方を説明します．

```
pluspim [-h | --help] [-V | --version]
pluspim debug <connect | listen> <ip:port> [options]
pluspim runtime [options] <file>...
```

## サブコマンド

動作モードをサブコマンドで選択できます．

### `debug`

DAPクライアントからの操作を受け付けるデバッガモードで起動します．

```
pluspim debug connect <ip:port> [options]
pluspim debug listen <ip:port> [options]
```

接続方法をサブコマンド`connect`か`listen`で必ず指定してください．
`<ip:port>`は`IPv4:port`か`[IPv6]:port`の形式で指定します．

- `connect`: 待ち受けているDAPクライアントへ接続する．ポートは1〜65535
- `listen`: DAPクライアントからの接続を待ち受ける．ポートは0〜65535で，0なら空きポートを使う

それぞれの動作については[DAPクライアントとの接続](connection.md)を参照してください．

```
pluspim debug listen 127.0.0.1:0
```

### `runtime`

現在は未実装です．

デバッガの機能を用いず，プログラムを最後まで実行します．

```
pluspim runtime [options] <file>...
```

## オプション一覧

- `--help`, `-h`, `-?`: PlusPimのバージョンおよびハッシュと，サブコマンドおよびオプションの一覧を表示する
- `--version`, `-V`: PlusPimのバージョンおよびハッシュを表示する

`debug`, `runtime`サブコマンドで有効なオプション

- `--verbose`, `-v`: ログを標準エラー出力へ出力する
- `--strict`: アセンブラの警告をすべてエラーとして扱う．警告の一覧は[アセンブラ](assembler.md)を参照する
- `--no-delayed-branches`: 分岐とジャンプの遅延スロットを無効にする
- `--no-delayed-loads`: ロードの遅延スロットを無効にする
- `--force-terminal-utf8`: ターミナルをUTF-8に切り替える
- `--attach`: PlusPim自体のデバッグのために.NETデバッガをアタッチする

遅延スロットについては[遅延スロット](runtime.md#遅延スロット)を参照してください．

## ファイル

`runtime`サブコマンドでは，`-`で始まる名前のファイルはオプションと区別できないため，`./-main.asm`のようにパスを付けて指定してください．
