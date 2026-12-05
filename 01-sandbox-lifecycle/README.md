<!-- README.md.tmpl から生成。編集後は mise generate-readme を実行。 -->

# 01 Sandbox lifecycle

ローカルに shell sandbox を作成し、停止と削除で一覧がどう変わるかを確認する。

## 前提

[00-introduction-and-status](../00-introduction-and-status/) を済ませ、`sbx ls` を実行できる状態にしておく。

実行例を更新するには、このディレクトリで `mise generate-readme` を実行する。一覧の出力例にはサンプル用 sandbox だけを表示する。

## 1. 作成前の一覧を確認する

```sh
sbx ls --format json
```

```json
[]
```

一覧に `sample-01` がないことを確認する。同名の sandbox がある場合は、以降のコマンドすべてで未使用の名前に置き換える。

## 2. sandbox を作成する

![Docker Hub から Shell キットを取得して sandbox を作成する流れ](../assets/pull-sbx-kit.svg)

Docker Hub から必要なデータを取得して作成する流れは、Docker コンテナの作成に似ている。Docker はイメージを使い、ここでは `sbx` が Shell キットを使う。

```sh
sbx create --name sample-01 --cpus 1 --memory 1g docker.io/sbx/shell:1.1.0
sbx ls --format json
```

```text

SANDBOX
  Name:       sample-01
  Agent:      shell
  Kit:        docker.io/sbx/shell@sha256:bb486f6e1e1b382d1b9c9a2175fed4df5c391c0d81695528a43e9a4ed7309f94
  Workspace:  none · no workspace bind mount
  Image:      docker.io/sbx/shell@sha256:bb486f6e1e1b382d1b9c9a2175fed4df5c391c0d81695528a43e9a4ed7309f94
  CPU:        1
  Memory:     1g

IMAGE
  ○ image — checking…
  ✓ image — ready

AGENT
  ✓ assembled kit image ready (cached)

  ✓ Created sandbox sample-01
```

```json
[
  {
    "name": "sample-01",
    "id": "3b483bfb-7f9b-483e-acf4-67c8bc41a411",
    "agent": "shell",
    "status": "running",
    "last_used_at": "2026-12-05T22:58:46.966356Z",
    "cpus": 1,
    "memory": "1g",
    "memory_mib": 1024,
    "created_at": "2026-12-05T22:58:46Z"
  }
]
```

`shell` は AI エージェントを含まない。パスを指定せずに作成するので、ホストのワークスペースはマウントされない。作成した sandbox が一覧に加わったことを確認する。

## 3. 詳細を確認する

```sh
sbx inspect sample-01 --format json
```

```json
{
  "id": "3b483bfb-7f9b-483e-acf4-67c8bc41a411",
  "created_at": "2026-12-06T07:58:46+09:00",
  "name": "sample-01",
  "agent": "shell",
  "kits": [
    "docker.io/sbx/shell@sha256:bb486f6e1e1b382d1b9c9a2175fed4df5c391c0d81695528a43e9a4ed7309f94"
  ],
  "state": "running",
  "created_version": "v0.55.0",
  "uptime": "1s",
  "image": "sandbox-kit-assembled:66872f3ba4a75f72",
  "image_digest": "sha256:bb486f6e1e1b382d1b9c9a2175fed4df5c391c0d81695528a43e9a4ed7309f94",
  "cpus": 1,
  "memory": "1g",
  "network": "sample-01",
  "network_policy": {
    "scope": "global"
  },
  "proxy": "172.17.0.0:3128",
  "mcp_gateway": true,
  "mcp_mode": "dynamic",
  "mcp_servers": [],
  "runtime_mounts": [],
  "sessions": 0,
  "daemon_version": "v0.55.0",
  "daemon_uptime": "1d",
  "host_mounts": [],
  "working_dir": "",
  "effective_working_dir": "/home/agent/workspace"
}
```

作成した sandbox の ID、名前、状態を確認する。

## 4. 停止する

```sh
sbx stop sample-01 --format json
sbx ls --format json
```

```json
[
  {
    "action": "stopped",
    "resource": "sandbox",
    "name": "sample-01"
  }
]
```

```json
[
  {
    "name": "sample-01",
    "id": "3b483bfb-7f9b-483e-acf4-67c8bc41a411",
    "agent": "shell",
    "status": "stopped",
    "last_used_at": "2026-12-05T22:58:49.215942Z",
    "cpus": 1,
    "memory": "1g",
    "memory_mib": 1024,
    "created_at": "2026-12-05T22:58:46Z"
  }
]
```

停止後も同じ sandbox が一覧に残ることを確認する。

## 5. 削除する

```sh
sbx rm sample-01 --format json
sbx ls --format json
```

```json
[
  {
    "action": "removed",
    "resource": "sandbox",
    "name": "sample-01"
  }
]
```

```json
[]
```

削除の確認が表示されたら、この手順で作成した sandbox の名前を確認して承認する。一覧から消えたら完了。
