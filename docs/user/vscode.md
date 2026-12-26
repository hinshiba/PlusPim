# VS Codeで使う

日本語 | [English](vscode.en.md)

拡張機能**PlusPim for VS Code**はPlusPimの実行ファイルを同梱しているので，.NETのインストールは要りません．

## インストール

VS Codeの拡張機能ビュー (`Ctrl+Shift+X`) で`PlusPim`を検索し，**PlusPim for VS Code**をインストールします．
[Visual Studio Marketplace](https://marketplace.visualstudio.com/items?itemName=hinshiba.pluspim)のページからもインストールできます．

VS Code 1.108以降が必要です．
VS Codeは，次のプラットフォームのうち使っている環境に合ったものをMarketplaceから入れます．

| プラットフォーム | 備考                                                     |
| ---------------- | -------------------------------------------------------- |
| `win32-x64`      |                                                          |
| `win32-arm64`    |                                                          |
| `linux-x64`      | glibc 2.28以降が必要                                     |
| `linux-arm64`    |                                                          |
| `alpine-x64`     | `libstdc++`と`libgcc`が必要 (`apk add libstdc++ libgcc`) |
| `alpine-arm64`   | `alpine-x64`と同じ                                       |
| `darwin-x64`     | 署名，公証なし                                           |
| `darwin-arm64`   | `darwin-x64`と同じ                                       |

macOSでは，初回の起動時に`xattr -d com.apple.quarantine`が必要な場合があります．

## デバッグを始める

1. MIPSアセンブリのファイル (`.asm`か`.s`) を開く
2. 実行とデバッグビュー (`Ctrl+Shift+D`) を開く
3. `launch.json`がなければ作成を求められるので，**PlusPim Debugger**を選ぶ
4. `F5`を押すと，開いているファイルのデバッグが始まり，最初の命令で止まる

手順3で次の`launch.json`ができます．

```json
{
	"version": "0.2.0",
	"configurations": [
		{
			"type": "pluspim",
			"request": "launch",
			"name": "Minimal Launch",
			"program": ["${file}"]
		}
	]
}
```

`syscall`を使うプログラムには，例外ハンドラ`kseg.asm`が要ります．
手順は[syscallの使い方](syscall.md)にあります．

デバッグを始めると，VS Codeのターミナルが1つ開きます．
プログラムの標準入出力はこのターミナルにつながっており，`syscall`の出力はここに表示され，入力もここで行います．
アセンブルの警告はデバッグコンソールに表示されます．

## 遅延スロットは既定で有効

PlusPimはMIPS Iに合わせて，分岐，ジャンプ，ロードの遅延スロットを既定でエミュレートします．

- 分岐とジャンプの次の命令は，移る前に実行される．分岐が成立しなかったときも実行される
- ロードの次の命令は，ロード先のレジスタの古い値を読む．その次の命令からは新しい値を読む

遅延スロットのない環境向けに書いたプログラムは，分岐やロードの次の命令の動きが変わります．
遅延スロットを前提に書くときは，分岐とジャンプの次に`nop`か移る前に実行してよい命令を置きます．
`main`の最後の`jr $ra`の次にも`nop`を置きます．

遅延スロットを無効にするには，`launch.json`の`args`に指定します．
分岐とロードは別々に無効にできます．

```json
{
	"type": "pluspim",
	"request": "launch",
	"name": "No Delay Slots",
	"program": ["${file}", "${workspaceFolder}/kseg.asm"],
	"args": ["--no-delayed-branches", "--no-delayed-loads"]
}
```

分岐の遅延スロットを無効にしたとき (`--no-delayed-branches`) は，`samples/no-delay-slots/kseg.asm`を例外ハンドラに使います．
遅延スロットの細かな挙動は[遅延スロット](runtime.md#遅延スロット)を参照してください．

## 操作

VS Codeの通常のデバッグ操作をそのまま使えます．
ステップは疑似命令を含めてソースの1行ずつ進みます．

| 操作               | キー (VS Codeの既定)       | 内容                                                                   |
| ------------------ | -------------------------- | ---------------------------------------------------------------------- |
| 続行               | `F5`                       | ブレークポイント，止める設定の例外，ランタイムエラー，終了まで実行する |
| デバッグなしで実行 | `Ctrl+F5`                  | ブレークポイントと例外フィルタを無視して最後まで実行する               |
| 一時停止           | `F6`                       | 実行中のプログラムを止める                                             |
| ステップオーバー   | `F10`                      | 1行進む．`jal`は呼び出し先から戻るまで進む                             |
| ステップイン       | `F11`                      | 1行進む                                                                |
| ステップアウト     | `Shift+F11`                | 現在の関数から戻るまで進む                                             |
| ステップバック     | デバッグツールバーのボタン | 1行戻る                                                                |
| 逆続行             | デバッグツールバーのボタン | ブレークポイントか実行の先頭まで戻る                                   |
| ブレークポイント   | 行番号の左をクリック，`F9` | その行で止まる                                                         |

## 表示

- 変数ビューの`General`に汎用レジスタ，`Special`に`pc`, `hi`, `lo`を，`CP0`に`BadVAddr`, `Status`, `Cause`, `EPC`を表示する
- `Memory`の`.data`, `$sp`, `$gp`か，レジスタの値を右クリックして**View Binary Data**を選ぶと，そのアドレスのメモリを表示する．初回はVS CodeがHex Editor拡張機能のインストールを求める
- 関数を呼び出すとコールスタックにフレームを積む．呼び出し元のフレームを選ぶと，呼び出した時点のレジスタを確認できる
- 例外が起きると例外ハンドラのフレームを積み，`eret`で取り除く
- 疑似命令の行の末尾に，展開先の機械語命令を`=> lui $a0, 0x1000; ori $a0, $a0, 0x0000`のように表示する．設定`pluspim.inlayHints.pseudoInstructions`を`false`にすると表示しない
- ブレークポイントビューの例外フィルタで，止まるMIPSの例外を選べる．ランタイムエラーは常に止まる

## 起動構成

`launch.json`で指定できる属性は次のとおりです．

| 属性                | 型         | 既定値               | 内容                                                                                           |
| ------------------- | ---------- | -------------------- | ---------------------------------------------------------------------------------------------- |
| `program`           | `string[]` | `["${file}"]`        | デバッグするファイル．文字列1つか配列で指定し，その順に配置する．相対パスは`cwd`を基準にする   |
| `cwd`               | `string`   | `${workspaceFolder}` | `program`の相対パスを解決する絶対パスのディレクトリ．ないときは`program`をすべて絶対パスで書く |
| `stopOnEntry`       | `boolean`  | `true`               | 最初の命令で止まる．`false`ならブレークポイント，例外，終了のいずれかまで実行する              |
| `forceTerminalUtf8` | `boolean`  | `true`               | 実行中だけターミナルをUTF-8に切り替え，終了時に戻す．現在はWindowsでだけ効く                   |
| `args`              | `string[]` | `[]`                 | PlusPimへ渡す追加の引数 (`["--verbose"]`, `["--strict"]`, `["--no-delayed-branches"]`など)     |
| `trace`             | `boolean`  | `false`              | DAPのやり取りを出力パネルの**PlusPim DAP Trace**に表示する                                     |

`args`に渡せるオプションは[コマンドライン](commandline.md)を参照してください．

## 既知の制限

- PlusPimが終了するとVS Codeがターミナルを閉じるので，プログラムの出力も消える．出力を確かめるときは，最後の命令にブレークポイントを置く
- Windowsで`forceTerminalUtf8`を`false`にし，コンソールのコードページがUTF-8でない (Shift_JISなど) と，UTF-8の出力が文字化けする．コードページはPlusPimの終了時に戻るが，強制終了したときは戻らない
- 疑似命令の展開はデバッグ中だけ表示する．ファイルに未保存の変更があるときと，起動後に編集したときは表示しない
