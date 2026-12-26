# syscallの使い方

日本語 | [English](syscall.en.md)

PlusPimは`syscall`を直接処理しません．
実機と同じく，`syscall`は`Sys`例外を起こしてカーネルテキストの例外ハンドラへ移ります．
入出力などの処理は，例外ハンドラ中にのみ実行できる独自の命令`runtime_call!`を用いることでランタイムが行います．
そのため，`syscall`を使うプログラムは例外ハンドラと一緒に読み込む必要があります．

## 例外ハンドラを読み込む

1. 遅延スロットの設定に合った`kseg.asm`をコピーする

   | 遅延スロット                                 | コピーするファイル                                                         |
   | -------------------------------------------- | -------------------------------------------------------------------------- |
   | 有効 (既定)                                  | [`samples/delay-slots/kseg.asm`](../../samples/delay-slots/kseg.asm)       |
   | 無効 (`--no-delayed-branches`を指定したとき) | [`samples/no-delay-slots/kseg.asm`](../../samples/no-delay-slots/kseg.asm) |

2. DAPクライアントが送る`launch`要求の`program`に，自分のファイルと`kseg.asm`を並べる

   ```json
   { "program": ["main.asm", "kseg.asm"], "cwd": "/path/to/project" }
   ```

   `launch`要求の設定方法はクライアントごとに異なります．
   [VS Codeで使う](vscode.md)か[DAPクライアントとの接続](connection.md#launch要求)を参照してください．

3. デバッグを開始する．`syscall`の入出力は，PlusPimを起動したターミナルで行う

ファイルに`.ktext`のハンドラを書いた場合は，`program`はそのファイル1つで構いません．

## syscallを呼ぶ

`$v0`に機能の番号を，`$a0`と`$a1`に引数を入れてから`syscall`を実行します．
結果を返す機能は，`$v0`かメモリに結果を書き込みます．

```asm
.data
msg:
    .asciiz "Hello PlusPim!"

.text
    .globl main
main:
    la $a0, msg         # print_stringの引数: 文字列のアドレス
    li $v0, 4           # print_string
    syscall

    li $v0, 5           # read_int
    syscall
    move $t0, $v0       # 読んだ整数

    jr $ra
    nop                 # jrの遅延スロット
```

番号，引数，結果の一覧は[ランタイムコール](runtime.md#ランタイムコール)にあります．
対応している番号は1，4，5，8，10，11，12です．
それ以外の番号はランタイムエラー`UnknownRuntimeCall`になります．

## プログラムを終える

次のどれかで終了します．

- `$v0`に10を入れて`syscall`を実行する (exit)
- `$ra`の初期値`0xFFFFFFFC`へジャンプする
  - `main`から`jr $ra`で戻る

遅延スロットが有効なときは，`jr $ra`の次にも命令が必要です．
必要に応じて`nop`を置いてください．

## トラブルシューティング

### ランタイムエラー`NonInstructionExecution`が発生する

ハンドラを読み込まずに`syscall`を実行していませんか．
例外ベクタ`0x80000180`に命令がないので，このランタイムエラーが生じます．

### 別の命令が例外ハンドラで実行される

例外ベクタは`.ktext`の先頭です．
ほかのファイルも`.ktext`を持つ場合は，ハンドラが先頭に来るように`program`の順番を決めてください．

### syscallの実行が繰り返される

サンプルの`kseg.asm`で，`syscall`を分岐遅延スロット上に置いていませんか．
例外ハンドラからの復帰時に，EPCは分岐の命令を指すのでサンプルのようにEPC+4を設定すると，同じ`syscall`を繰り返し実行することになります．

### CpU例外が発生する

`runtime_call!`をユーザーモードで実行していませんか．
まず`syscall`を実行して例外ハンドラにジャンプする必要があります．

## サンプルの例外ハンドラの動き

サンプルの`kseg.asm`は次の順に処理します．

1. `Cause`レジスタ (`$13`) から例外コードを取り出す
2. 例外コードが8 (`Sys`) なら`runtime_call!`を実行する
3. `EPC`レジスタ (`$14`) に4を足し，`eret`で例外を起こした命令の次へ戻る

`syscall`以外の例外も，例外を起こした命令を飛ばして続行します．
