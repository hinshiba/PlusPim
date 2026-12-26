# PlusPimの開発に参加する

日本語 | [English](CONTRIBUTING.en.md)

バグ報告，機能の提案，Pull Requestを歓迎します．
IssueもPull Requestも，日本語と英語のどちらでも書けます．

## バグ報告と機能の提案

[Issueの作成画面](https://github.com/hinshiba/PlusPim/issues/new/choose)でテンプレートを選んで書いてください．

- SPIMなど他の実装との違いは，先に[既知の差異](docs/user/runtime.md#既知の差異)を確認する
- 脆弱性はIssueに書かず，[セキュリティポリシー](SECURITY.md)に従って報告する

## Pull Request

大きな変更は，実装を始める前にIssueで相談してください．

1. リポジトリをフォークし，`main`からブランチを作る
2. 変更し，動作の変更にはテストを加える
3. 次の検査を通す
4. `main`に向けてPull Requestを作る

```sh
dotnet format --verify-no-changes PlusPim.slnx
dotnet build PlusPim.slnx
dotnet test --solution PlusPim.slnx
for check in scripts/lint/*.sh; do sh "$check"; done
```

Pull RequestではCIが同じ検査を実行します．

開発環境，リポジトリの構成，VS Code拡張機能のビルドは[開発者向けドキュメント](docs/developer/development.md)に，書き方の規約は[コーディング規約](docs/developer/STYLE.md)にあります．

## ライセンス

提供された変更は，PlusPimと同じ[MITライセンス](LICENSE)で公開します．
