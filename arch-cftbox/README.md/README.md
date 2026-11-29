# arch-cftbox：Arch Linux + Cloudflare Tunnel + sing-box 盒子

## 这是什么

这是一个运行在 v86 Arch Linux 虚拟机里的轻量网络盒子：

- 本地由 **sing-box** 提供 SOCKS5 代理，只监听本机地址；
- 对外由 **Cloudflare Tunnel（cloudflared）** 把一个域名接入本机服务，不需要在路由器或防火墙上开放入站端口；
- 整个盒子不保存、不提交任何密钥或令牌。

## 架构

```text
互联网
  │
  ▼
Cloudflare（域名，例如：<你的域名>）
  │  Cloudflare Tunnel
  ▼
cloudflared（运行在 Arch Linux 虚拟机里）
  │
  ▼
本机服务（例如：http://127.0.0.1:8080）

本机应用 ──▶ sing-box SOCKS5 代理 127.0.0.1:1080 ──▶ direct 出站 ──▶ 互联网
```

> 注意：SOCKS 代理只供本机应用使用，不要把它直接作为 Cloudflare Tunnel 的转发目标，也不要把它暴露到公网。

## 基础环境：v86 Arch Linux

本盒子基于 v86 的 Arch Linux 环境，关键配置如下：

```text
profile=archlinux
relay_url=fetch
net_device_type=virtio
```

- `profile=archlinux`：使用 v86 的 Arch Linux 系统镜像；
- `relay_url=fetch`：使用 `fetch` 方式作为中继；
- `net_device_type=virtio`：网卡使用 virtio 设备类型。

## 本目录的文件

| 文件 | 说明 |
| --- | --- |
| `README.md` | 本说明 |
| `sing-box.json` | sing-box 的最小配置：SOCKS 入站 + direct 出站 |
| `setup.sh` | 下载 sing-box 1.14.6（linux-386）、校验 SHA-256、启动 sing-box |

## sing-box 配置

`sing-box.json` 的要点：

- 入站：SOCKS，监听 `127.0.0.1:1080`；
- 出站：`direct`，直接连接目标，不经过上游代理；
- 版本：sing-box **1.14.6**，架构 **linux-386**。

## 快速开始

### 1. 安装并启动 sing-box

在 `arch-cftbox` 目录中执行：

```bash
chmod +x setup.sh
./setup.sh
```

`setup.sh` 会下载官方发布的 `sing-box-1.14.6-linux-386.tar.gz`，用 SHA-256 校验文件完整性，校验通过后解压，先用 `sing-box check` 检查 `sing-box.json`，再用 `sing-box run` 启动。

官方 SHA-256（`sing-box-1.14.6-linux-386.tar.gz`）：

```text
322ca7412c5e418c97d35b8539f2aa9efe53f8650fffa9a8c09d546fd5275357
```

### 2. 测试 SOCKS 代理

```bash
curl --socks5-hostname 127.0.0.1:1080 -I https://example.com
./sing-box-1.14.6-linux-386/sing-box version
```

能正常返回响应头，且版本号为 `1.14.6`，说明代理已工作。

### 3. 接入 Cloudflare Tunnel

在 Arch Linux 虚拟机里安装 `cloudflared`，在 Cloudflare 侧创建隧道后，在本机编写隧道配置文件（不要提交到仓库），例如：

```yaml
tunnel: <隧道名称>
credentials-file: /root/.cloudflared/<隧道 ID>.json

ingress:
  - hostname: <你的域名>
    service: http://127.0.0.1:8080
  - service: http_status:404
```

然后启动隧道：

```bash
cloudflared tunnel run <隧道名称>
```

把 `<你的域名>` 和 `<隧道名称>` 换成自己的实际值；`http://127.0.0.1:8080` 换成自己要对外提供的本机服务地址。

## 安全与注意事项

- **本仓库不包含任何密钥、令牌、隧道凭证或密码**，也不要把它们加进来。
- 隧道凭证文件（例如 `*.json`）和 `cloudflared` 的登录信息只保存在本机，不提交。
- SOCKS 只监听 `127.0.0.1`，不要改成 `0.0.0.0`。
- 升级 sing-box 时，请同步更新 `setup.sh` 里的版本号和 SHA-256，并以官方发布页为准。
