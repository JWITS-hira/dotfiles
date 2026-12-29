# セットアップでインストールされるもの

`.bin/setup` は WSL 上の開発環境を構築するスクリプトです。既に導入済みの項目は原則としてスキップされます。

## APT の基盤パッケージ

| パッケージ | 説明 |
| --- | --- |
| `build-essential` | C/C++ コンパイラや make など、ネイティブ拡張をビルドするための基本ツール群です。 |
| `curl` | URL からデータを取得するコマンドです。Homebrew と oh-my-zsh の導入に使います。 |
| `unzip` | ZIP 形式のアーカイブを展開します。 |
| `ca-certificates` | HTTPS 接続で証明書を検証するための認証局証明書です。 |
| `git` | ソースコードのバージョン管理とプラグインの取得に使います。 |

## Homebrew と CLI ツール

Homebrew を未導入の場合は導入し、次のツールを Homebrew でインストールします。

| ツール | 説明 |
| --- | --- |
| Homebrew | Linux 向けパッケージマネージャーです。以降の CLI ツールの導入元になります。 |
| `zoxide` | 訪問履歴を使ってディレクトリへ素早く移動するツールです。 |
| `eza` | `ls` の代替コマンドです。`zshrc` では `ls`、`ll`、`la` に割り当てます。 |
| `fd` | `find` より使いやすいファイル検索コマンドです。 |
| `fzf` | コマンドラインでの対話的な絞り込み検索ツールです。`Ctrl-R` の履歴検索のほか、`gsw`、`gconff` でも使います。 |
| `gh` | GitHub CLI です。`gbclean` の PR 判定と、プロンプトの Copilot 使用量表示（`.bin/copilot-quota`）に使います。 |
| `ripgrep` | 高速なテキスト検索コマンドです。 |
| `bat` | シンタックスハイライトなどを備えた `cat` の代替です。`zshrc` では `cat` に割り当てます。 |
| `tealdeer` | `tldr` コマンドとして使う、コマンドの簡潔な使用例ビューアです。導入後にキャッシュを更新します。 |
| `jq` | JSON を整形・検索・変換するコマンドです。 |
| Google Cloud SDK | `gcloud` を提供する Google Cloud の CLI です。Homebrew の cask として導入します。 |
| `zsh` | Z shell です。導入後、このシェルをログインシェルに設定します。 |
| `starship` | クロスシェル対応のプロンプトです。設定は [starship.rich.toml](../starship.rich.toml) を使います（下記）。 |
| `mise` | 開発ツールとランタイムのバージョン管理ツールです。 |

## zsh のフレームワークとプラグイン

| 項目 | 説明 |
| --- | --- |
| oh-my-zsh | zsh の設定・プラグイン管理フレームワークです。 |
| `zsh-autosuggestions` | コマンド履歴などから入力候補を表示する zsh プラグインです。 |
| `zsh-syntax-highlighting` | コマンドラインの構文を色付けする zsh プラグインです。 |

oh-my-zsh の標準プラグインとして、`git`、`gcloud`、`command-not-found`、`extract`、`colored-man-pages` も有効化します。

## mise で管理する開発ツール

`mise` をグローバル設定で有効にし、次のツールを導入します。`gcloud` は Homebrew 管理とするため、mise の管理対象から除外します。

| ツール | 説明 |
| --- | --- |
| `uv` | Python のパッケージ・仮想環境・Python 本体を高速に管理するツールです。 |
| `terraform` | Infrastructure as Code を管理する HashiCorp Terraform です。 |
| `node@lts` | Node.js の LTS バージョンです。 |
| `pnpm` | Node.js 向けのパッケージマネージャーです。 |
| `python` | Python 本体です。mise が提供するデフォルトバージョンを導入します。 |

## VS Code 拡張機能

`code` コマンドが利用できる場合、次の推奨拡張機能をインストールします。

| 拡張機能 | 説明 |
| --- | --- |
| HashiCorp Terraform | Terraform の言語サポート、フォーマット、補完を提供します。 |
| Ruff | Python のフォーマット、lint、import 整理を提供します。 |
| Python | Python の実行、デバッグ、環境操作を提供します。 |
| Pylance | Python の型チェックと補完を提供します。 |
| ty | Python の型チェックツールです。言語サービス機能は設定で無効化します。 |
| YAML | YAML の検証、補完、フォーマットを提供します。 |
| Even Better TOML | TOML の編集支援とフォーマットを提供します。 |

## 作成・変更される設定

- `~/.bashrc` に Homebrew、zoxide、fzf、mise の bash 初期化コマンドを追記します。
- `~/.zshrc` をこのリポジトリの `zshrc` へのシンボリックリンクにします。既存ファイルがある場合は `~/.zshrc.bak` に退避します。
- `~/.config/starship.toml` をこのリポジトリの `starship.rich.toml` へのシンボリックリンクにします。既存ファイルがある場合は `~/.config/starship.toml.bak` に退避します。zsh では `zshrc` が `STARSHIP_CONFIG` を同じファイルに固定しているので、このリンクは starship の既定の設定場所を揃えておくためのものです。元の設定は `starship.toml` として残しています。
- Homebrew 版 `zsh` を `/etc/shells` に追加し、現在のユーザーのログインシェルに設定します。
- Remote-WSL が導入済みの場合、`~/.vscode-server/data/Machine/settings.json` にリポジトリの VS Code マシン設定をマージします。Terraform の mise shim、各言語のフォーマッタ、保存時フォーマット、ターミナルの永続セッション無効化などが対象です。

## リポジトリで管理しているシェル設定

`setup` がリンクする `zshrc` から、次のものが読み込まれます。追加のインストールは不要です。

| 項目 | 説明 |
| --- | --- |
| `zsh/functions/` | 1 関数 1 ファイルのシェル関数です。`autoload` で遅延読み込みします。`gauth`（gcloud と ADC を同時にログイン）、`gconff`（gcloud の configuration を fzf で選択）、`gsw`（ブランチを fzf で選択）、`gbclean`（不要ブランチの掃除）、`eofcheck`（ファイル末尾の改行チェック）、`help`（関数とエイリアスの説明）があります。 |
| `zshrc` のエイリアス | `ls` / `ll` / `la`（eza）、`cat`（bat）、`tf*`（terraform）、`g*`（gcloud）です。`help` で一覧と説明を確認できます。 |
| `starship.rich.toml` | ピル形のプロンプトです。端末幅に応じて表示を減らす `[profiles]` を持ちます。元の設定に戻すときは `zshrc` の `STARSHIP_CONFIG` を `starship.toml` に変えます。 |
| `.bin/copilot-quota` | プロンプトに出す GitHub Copilot の premium リクエスト使用済み割合を取得します。`gh` のログインが必要です。結果は `~/.cache/copilot-quota` に 10 分キャッシュします。 |
| VS Code シェル統合 | `exec zsh` で入れ直すと外れる VS Code のシェル統合（コマンド横の ● とそのメニュー）を、`zshrc` の末尾で読み込み直します。 |

使い方の詳細は [zshの表示カスタマイズ.md](./zshの表示カスタマイズ.md) と [starshipのカスタマイズ.md](./starshipのカスタマイズ.md) を参照してください。
