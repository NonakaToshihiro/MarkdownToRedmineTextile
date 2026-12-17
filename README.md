# MarkdownToRedmineTextile

生成 AI が出力する Markdown を Redmine の textile 形式に変換する VSCode のタスクです。

既定では Windows/macOS/Linux のいずれでも Bash を使って実行します。Windows で PowerShell を使う場合は専用タスクを選択します。

## 方針

- このタスクはユーザー設定ではなく、ワークスペース設定として使ってください。
- `C:/Users/...` のようなマシン依存パスは使わず、ワークスペース基準でフィルターを解決します。
- VS Code の Settings Sync で同期されるユーザー `tasks.json` には、このタスクを置かないでください。

## 設定手順

1. Node.js をインストールします。

1. Pandoc をインストールします。

    ```cmd
    winget install pandoc
    ```

1. pandoc-filter をインストールします。

    ```cmd
    npm install -g pandoc-filter
    ```

1. VSCode でプロジェクトのフォルダーを開きます。

1. ワークスペース内の [.vscode/tasks.json](.vscode/tasks.json) を使います。
    - すでに [.vscode/tasks.json](.vscode/tasks.json) があるため、新規生成は不要です。
    - 既定のタスクは `${workspaceFolder}/convert-to-redmine.sh` を実行します。Windows で PowerShell を使う場合は `Convert to Redmine Textile (PowerShell)` タスクを選び、`${workspaceFolder}/convert-to-redmine.ps1` を実行します。
    - Lua フィルターは `${workspaceFolder}/forRedmineTextile.lua` を使って解決されるため、自宅と会社でリポジトリの配置先が違っても同じ設定のまま使えます。

1. ユーザー設定の `tasks.json` に同名タスクが残っている場合は削除します。
    - このタスクをユーザー設定に置くと、Settings Sync により別マシンの絶対パス設定と競合します。

## 実行手順

1. 変換したい Markdown ファイルを VSCode で開きます。

1. `Ctrl + Shift + B` で既定の Bash タスクを実行します。Windows で PowerShell を使う場合は `ターミナル: タスクの実行` から `Convert to Redmine Textile (PowerShell)` を選びます。

1. 元の Markdown ファイルと同じパスに拡張子 `.textile` のファイルが生成されます。

1. Markdown 以外のファイルを開いたまま実行すると、変換せずにエラー終了します。
    - たとえば `tasks.json` を開いたまま実行すると、JSON を Pandoc に渡してしまうため失敗します。

1. Bash タスクでは Bash と Pandoc を利用できる必要があります。Windows では Git for Windows に含まれる Git Bash を利用できます。

Markdown の 1 段落の引用（`>`）は `bq.` に変換されます。複数の段落や入れ子を含む引用などには、Redmine の Textile が対応する `>` 記法を使います。

## テスト

Pandoc がインストールされた状態で、次のコマンドまたは VS Code の `Test Redmine Textile conversion` タスクを実行します。

```bash
bash tests/test-conversion.sh
```
