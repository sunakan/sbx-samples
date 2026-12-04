# 00: 導入と状態確認

`sbx` が利用できる状態かを確認し、CLI・daemon・sandbox の状態を調べる。

このサンプルでは sandbox の作成、ログイン、設定変更は行わない。

## 前提

- Docker Sandboxes が動作する環境
- `sbx` CLI がインストール済み

インストール手順は [Docker Sandboxes の公式インストールガイド](https://docs.docker.com/ai/sandboxes/install/) を参照。

## 1. CLI のバージョンを確認

```sh
sbx version --format json
```

```json
{
  "client": {
    "version": "v0.55.0",
    "revision": "4e3a1998da25c1634f14e4c6ddc6ccefc9904449",
    "build_id": "46438929366.1"
  },
  "server": {
    "state": "running",
    "version": "v0.55.0",
    "revision": "4e3a1998da25c1634f14e4c6ddc6ccefc9904449",
    "build_id": "46438929366.1",
    "api_version": "0.58.0"
  }
}
```

YAML 形式も確認できる。

```sh
sbx version --format yaml
```

```yaml
client:
  version: v0.55.0
  revision: 4e3a1998da25c1634f14e4c6ddc6ccefc9904449
  build_id: "46438929366.1"
server:
  state: running
  version: v0.55.0
  revision: 4e3a1998da25c1634f14e4c6ddc6ccefc9904449
  build_id: "46438929366.1"
  api_version: 0.58.0
```

## 2. 利用可能なコマンドを確認

```sh
sbx --help
```

<details>
<summary>sbx --help の出力</summary>

```text
Description:
  Docker Sandboxes creates isolated sandbox environments for AI agents, powered by Docker.

  Run without a command to launch interactive mode, or pass a command for CLI usage.

Usage:
  sbx COMMAND

Sandbox Commands:
  attach      Attach to a cloud sandbox, starting it first if it is stopped
  cp          Copy files or directories between a sandbox and the host
  create      Create a sandbox for an agent
  exec        Execute a command inside a sandbox
  inspect     Show details for a sandbox
  ls          List sandboxes
  move        Move a sandbox between local and cloud
  port        Manage sandbox port publishing
  prune       Remove all stopped sandboxes
  rm          Remove one or more sandboxes
  run         Run an agent in a sandbox
  stop        Stop one or more sandboxes without removing them
  ttl         Show or extend a cloud sandbox's TTL

Management Commands:
  daemon      Manage sandboxd daemon
  df          Show runtime disk usage
  diagnose    Diagnose common issues with your sbx installation
  mcp         Manage MCP servers
  policy      Manage sandbox policies
  reset       Reset all sandboxes and clean up state
  schedule    Manage scheduled cloud sandbox runs (cloud-only)
  secret      Manage stored secrets
  settings    Manage Docker Sandboxes settings
  template    Manage sandbox templates
  tui         Open the interactive TUI dashboard
  volume      Manage persistent volumes (cloud-only)

Experimental Commands:
  env         (Experimental) Manage sandboxes declaratively from an sbxenv.yaml file
  kit         (Experimental) Manage kit artifacts
  setup       (Experimental) Detect host configuration and prepare Docker Sandboxes
  skills      (Experimental) Manage skills available in sandboxes

Other Commands:
  completion  Generate the autocompletion script for the specified shell
  help        Help about any command
  login       Sign in to Docker
  logout      Stop running local sandboxes and sign out of Docker
  version     Show Docker Sandboxes version information

Flags:
      --cloud      Dispatch to Docker Cloud Sandboxes API instead of local sandboxd (supported by a growing set of verbs — run 'sbx --cloud --help' for the current list)
  -D, --debug      Enable debug logging
  -h, --help       help for sbx
      --no-input   Never prompt; commands that need an answer fail with the command to run instead
      --version    Show version information

Use "sbx COMMAND --help" for more information about a command.

For more help, see https://docs.docker.com/ai/sandboxes/
```

</details>

トップレベルのコマンド一覧を表示する。各コマンドの詳細は `sbx <command> --help` で確認できる。

## 3. daemon(サーバー) が停止した状態を確認

`sbx` CLI (クライアント) は Unix ドメインソケット経由で `sandboxd` (サーバー) と通信する。

![sbx CLIとsandboxdのclient-server構成](../assets/server-client.svg)

```sh
sbx daemon stop
```

```text
Stopped daemon
```

停止状態を確認する。

```sh
sbx daemon status --format json
```

```json
{
  "status": "stopped",
  "socket": "<HOME>/Library/Application Support/com.docker.sandboxes/sandboxes/sandboxd/sandboxd.sock"
}
```

## 4. daemon(サーバー) が起動した状態を確認

`--detach` を指定すると、daemon(サーバー) をバックグラウンドで起動される。

```sh
sbx daemon start --detach
```

```text
  ✓ daemon — started (PID *****)
      socket <HOME>/Library/Application Support/com.docker.sandboxes/sandboxes/sandboxd/sandboxd.sock
      logs <HOME>/Library/Application Support/com.docker.sandboxes/sandboxes/sandboxd/daemon.log
```

起動状態を確認する。

```sh
sbx daemon status --format json
```

```json
{
  "status": "running",
  "socket": "<HOME>/Library/Application Support/com.docker.sandboxes/sandboxes/sandboxd/sandboxd.sock",
  "logs": "<HOME>/Library/Application Support/com.docker.sandboxes/sandboxes/sandboxd/daemon.log",
  "update": {
    "running_version": "v0.55.0",
    "state": "disabled"
  }
}
```

## 5. 環境を診断

```sh
sbx diagnose --format json
```

<details>
<summary>sbx diagnose の出力</summary>

```json
{
  "version": "1.1",
  "checks": [
    {
      "id": "cli-binary",
      "name": "CLI binary",
      "status": "pass",
      "message": "found",
      "detail": "/opt/homebrew/Caskroom/sbx/0.55.0/Sbx.app/Contents/MacOS/sbx",
      "hint": ""
    },
    {
      "id": "binary-version",
      "name": "Binary version",
      "status": "pass",
      "message": "v0.55.0",
      "detail": "",
      "hint": ""
    },
    {
      "id": "host-processes",
      "name": "Host processes",
      "status": "pass",
      "message": "2 sbx, 0 containerd-shim-nerdbox-v1",
      "detail": "sbx PID *****: /opt/homebrew/Caskroom/sbx/0.55.0/Sbx.app/Contents/MacOS/sbx\nsbx PID *****: /opt/homebrew/Caskroom/sbx/0.55.0/Sbx.app/Contents/MacOS/sbx",
      "hint": ""
    },
    {
      "id": "daemon",
      "name": "Daemon",
      "status": "pass",
      "message": "healthy",
      "detail": "version v0.55.0",
      "hint": ""
    },
    {
      "id": "daemon-diagnostics",
      "name": "Daemon diagnostics",
      "status": "pass",
      "message": "collected (***** bytes)",
      "detail": "",
      "hint": ""
    },
    {
      "id": "virtualization",
      "name": "Virtualization",
      "status": "pass",
      "message": "supported",
      "detail": "kern.hv_support is 1",
      "hint": ""
    },
    {
      "id": "mkfs-erofs",
      "name": "mkfs.erofs",
      "status": "pass",
      "message": "found",
      "detail": "/opt/homebrew/Caskroom/sbx/0.55.0/Sbx.app/Contents/libexec/mkfs.erofs, default block size 4096 bytes, guest kernel page size 16384 bytes",
      "hint": ""
    },
    {
      "id": "mkfs-ext4",
      "name": "mkfs.ext4",
      "status": "pass",
      "message": "found",
      "detail": "/opt/homebrew/Caskroom/sbx/0.55.0/Sbx.app/Contents/libexec/mkfs.ext4, mke2fs 1.47.4 (6-Mar-2025)",
      "hint": ""
    },
    {
      "id": "storage-directories",
      "name": "Storage directories",
      "status": "pass",
      "message": "all 1 paths present",
      "detail": "",
      "hint": ""
    },
    {
      "id": "directory-permissions",
      "name": "Directory permissions",
      "status": "pass",
      "message": "all writable",
      "detail": "",
      "hint": ""
    },
    {
      "id": "disk-space",
      "name": "Disk space",
      "status": "pass",
      "message": "*****GiB free",
      "detail": "*****GiB free of *****GiB on the state directory's volume",
      "hint": ""
    },
    {
      "id": "zfs-offset-sync",
      "name": "ZFS offset sync",
      "status": "skip",
      "message": "state directory is not on ZFS",
      "detail": "",
      "hint": ""
    },
    {
      "id": "ecryptfs",
      "name": "eCryptfs",
      "status": "skip",
      "message": "state directory is not on eCryptfs",
      "detail": "",
      "hint": ""
    },
    {
      "id": "version-match",
      "name": "Version match",
      "status": "pass",
      "message": "v0.55.0 4e3a1998da25c1634f14e4c6ddc6ccefc9904449 (build 46438929366.1)",
      "detail": "",
      "hint": ""
    },
    {
      "id": "socket",
      "name": "Socket",
      "status": "pass",
      "message": "responsive",
      "detail": "",
      "hint": ""
    },
    {
      "id": "ssh-client-config",
      "name": "SSH client config",
      "status": "pass",
      "message": "configured",
      "detail": "",
      "hint": ""
    },
    {
      "id": "claude-desktop-ssh-shell",
      "name": "Claude Desktop SSH shell",
      "status": "skip",
      "message": "only required on Windows",
      "detail": "",
      "hint": ""
    },
    {
      "id": "authentication",
      "name": "Authentication",
      "status": "pass",
      "message": "authenticated",
      "detail": "",
      "hint": ""
    },
    {
      "id": "global-network-policy",
      "name": "Global network policy",
      "status": "pass",
      "message": "initialized (deny-all)",
      "detail": "",
      "hint": ""
    },
    {
      "id": "tls-trust-store",
      "name": "TLS trust store",
      "status": "pass",
      "message": "not overridden in this shell",
      "detail": "A daemon started from another shell logs a warning at startup if its environment overrides it",
      "hint": ""
    }
  ],
  "summary": {
    "pass": 17,
    "warn": 0,
    "fail": 0,
    "skip": 3
  }
}
```

</details>

診断結果にエラーがある場合は、表示された項目を公式ドキュメントで確認する。daemon(サーバー) が停止している環境では、daemon(サーバー) 関連の診断項目が失敗することがある。

## 6. sandbox の一覧を確認

```sh
sbx ls --format json
```

```json
[]
```

初回利用なら一覧が空。
