
# dotfiles
windowsでのセットアップを行うdotfiles。

## requirement
```
winget install --id Git.Git -e --source winget
```

## install
### windows
```
git -C $HOME clone git@github.com:HirokiMorishita/dotfiles.git .dotfiles
powershell -ExecutionPolicy Unrestricted ./make.ps1
```
### wsl
```
WIN_HOME=$(powershell.exe -NoProfile -Command '$env:USERPROFILE' | tr -d '\r')
ln -s "$(wslpath "$WIN_HOME")/.dotfiles" ~/.dotfiles
cd ~/.dotfiles
./install.sh
```
### 手動
- [Chrome](https://www.google.com/intl/ja_jp/chrome/)
  - [Vimium](https://chrome.google.com/webstore/detail/vimium/dbepggeogbaibhgnhhndojpepiihcmeb?hl=ja)
- [Docker Desktop](https://www.docker.com/products/docker-desktop/)
- [VSCode](https://code.visualstudio.com/)
- [Kindle](https://www.amazon.co.jp/kindle-dbs/fd/kcp)
- [Slack](https://slack.com/intl/ja-jp/downloads/windows)
- [imeのキー割り当て](https://support.microsoft.com/ja-jp/windows/microsoft-%E6%97%A5%E6%9C%AC%E8%AA%9E-ime-da40471d-6b91-4042-ae8b-713a96476916#:~:text=%E3%82%82%E3%81%A7%E3%81%8D%E3%81%BE%E3%81%99%E3%80%82-,%E3%82%AD%E3%83%BC%20%E3%81%AE%E3%82%AB%E3%82%B9%E3%82%BF%E3%83%9E%E3%82%A4%E3%82%BA,-IME%20%E3%82%92%E4%BD%BF%E7%94%A8)
  - キーとタッチのカスタマイズから設定する
    - 無変換キー
      - IMEオフ
    - 変換キー
      - IMEオン
  - windows 11の場合は Microsoft IME>全般>詳細設定>全般>キー設定から変更

## usage
### alias
`a` コマンド でalias一覧表示
### shortcut
`無変換 + p`でショートカット一覧表示
大まかには以下の通り
#### 無変換と同時押し
![無変換ショートカットまとめ](./resources/default-%E7%84%A1%E5%A4%89%E6%8F%9B.png)
#### 変換と同時押し
![変換ショートカットまとめ](./resources/default-%E5%A4%89%E6%8F%9B.png)
#### LAltと同時押し
![LAltショートカットまとめ](./resources/default-LAlt.png)
## 参考にしたURL
- https://qiita.com/kentac55/items/733bdc21e66b44904332
- https://qiita.com/draganmaistir/items/36bd90fa6c5a93736c70

# develop

## Orca と Docker Sandboxes を使ったAIコーディング

### Docker Sandboxes の設定

Windows ホストの PowerShell 7.4 以降で `orca-sbx` を使う。`make.ps1` が設定したプロファイルからエイリアスが読み込まれる。すでに開いているセッションで使う場合は、`. "$HOME\.dotfiles\.config\PowerShell\aliases.ps1"` を実行する。

ホストの初回設定を行う。

```powershell
orca-sbx setup
```

作成と起動は対象のワークスペースで実行する。

```powershell
orca-sbx create
orca-sbx run
```

`-Name` を省略すると、`-Workspace` で指定したディレクトリの名前をサンドボックス名に使う。`-Workspace` も省略すると現在のディレクトリを使う。`create` はそのディレクトリをマウントする。別のディレクトリから操作する場合は、同じ `-Workspace` かサンドボックス名を `-Name` で指定する。

```powershell
orca-sbx create -Workspace 'C:\src\my-project'
orca-sbx run -Workspace 'C:\src\my-project'
```

GitHub MCP の追加や認証に失敗した場合は、`orca-sbx load-mcp` で再試行できる。`gh auth token` の値で GitHub MCP 用のシークレットを上書きし、Docker に再ログインしてから `sbx` デーモンを再起動する。`sbx logout` で実行中のローカルサンドボックスが停止するため、指定したサンドボックスをバックグラウンドで起動して GitHub MCP を読み込む。

```powershell
orca-sbx load-mcp -Name dotfiles
```

サンドボックスを作り直すときは、`remove` で削除してから `create` を実行する。削除時に `sbx` の確認が表示される。サンドボックス内にだけ保存したファイルで必要なものは、削除前に退避しておく。

```powershell
orca-sbx remove
orca-sbx create
orca-sbx run
```

### Orca の設定

設定の SSH ホストに追加する。ホストには `<サンドボックス名>.sbx` を使う。以下はサンドボックス名が `dotfiles` の場合。

- ラベル `dotfiles`
- ホスト `dotfiles.sbx`
- ユーザー名 `_default_user_`
- ポート `22`

一般の コマンドラインからCLIを使えるようにしておく。
SSHの設定が削除できない現象が起きたら、CLIで設定を削除する
```powershell
orca environment forget --environment dotfiles --yes --json
```
