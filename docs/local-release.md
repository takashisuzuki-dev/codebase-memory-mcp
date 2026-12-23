# codebase-memory-mcp ローカルリリース手順

同じコミットから Windows x64 版と Ubuntu 24.04 x64 版を作り、GitHub Releases にプレリリースの下書きを登録する。公開は担当者が行う。

## 導入とタグ作成

1. `local-improvements` に今回のコミットを取り込み、対象コミットに `.github/workflows/local-release.yml` と下記のスクリプトがあることを確認する。既存のリリースワークフローは変更しない。
2. GitHub Actions が有効で、下書き登録ジョブに `contents: write` を許可できることを確認する。タグは任意のコミットに付けられるため、`local-v*` の作成・変更・削除を信頼できる担当者に制限する。ワークフローはブランチの所属を判定しない。
3. 承認後に対象ブランチを送信し、リリース対象のコミットと未使用のバージョンを決める。以下は担当者がリリース時に実行する例。最後の行で Actions が起動する。

   ```bash
   git switch local-improvements
   git log -1 --oneline
   tag=local-v0.1.0-dev.1
   git tag --no-sign "$tag" HEAD && git push origin "refs/tags/$tag"
   ```

新規の軽量タグ `local-vX.Y.Z` または `local-vX.Y.Z-dev.1` などを使う。X、Y、Z は数字で、接尾辞には英数字とハイフンをドットで区切って使える。ブランチのプッシュやタグの更新・削除ではビルドしない。注釈付きタグは登録直前のコミット照合を通らない。

## Actions で確認すること

- `Local Windows and Ubuntu release` の両ジョブが同じコミットを取得し、`scripts/build.sh --with-ui` でビルドする。ビルド権限は `contents: read`。
- Ubuntu 24.04 は `scripts/smoke-local.sh`、Windows は `windows-latest` の MSYS2 CLANG64 で `scripts/ci/msys2-pin-clang64-toolchain.sh` を適用し、`test-infrastructure/vm/vm-smoke.sh` で検査する。両方とも UI 必須で MCP の動作を確認する。
- `scripts/gen-third-party-notices.sh` でライセンス情報を作り、各アーカイブ内の実行ファイルがテスト前と同じ SHA-256 であることを確認する。テスト用のインストーラーは配布しない。
- 両方が成功した場合だけ `draft-release` が動く。このジョブだけが `contents: write` を持つ。両アーカイブの SHA-256 を再計算し、同名のリリースや下書きがなく、タグがテストしたコミットを直接指すことを確認してから、`GITHUB_TOKEN` で下書きを作る。

## 公開前の確認

下書きから次の2ファイルと、それぞれの名前に `.sha256` を付けた検証ファイルの計4点をダウンロードする。

| ファイル | 対象 |
|---|---|
| `codebase-memory-mcp-windows-amd64.zip` | Windows x64 |
| `codebase-memory-mcp-linux-amd64.tar.gz` | Ubuntu 24.04 x64 |

Ubuntu では `sha256sum -c codebase-memory-mcp-linux-amd64.tar.gz.sha256`、Windows では PowerShell の `Get-FileHash .\codebase-memory-mcp-windows-amd64.zip -Algorithm SHA256` と検証ファイルの比較で確認する。

各 OS で展開し、実行ファイル、`LICENSE`、`THIRD_PARTY_NOTICES.md`、`BUILD-INFO.txt` を確認する。ビルド情報のコミット、バージョン、対象 OS、実行ファイルの SHA-256 を照合し、実行ファイルを `--version` 付きで起動してから公開する。

失敗時は Actions のログと下書きの有無を調べる。添付が途中で止まった下書きは公開しない。既存タグや下書きは上書きせず、修正したコミットには新しいタグを使う。バイナリは Git に追加しない。npm や PyPI への公開は行わない。
