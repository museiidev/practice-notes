# arch-cftbox：Arch Linux + Cloudflare Tunnel + sing-box 盒子

## 这是什么

这是一个运行在 v86 Arch Linux 虚拟机里的轻量网络盒子：

- 本地由 **sing-box** 提供 SOCKS5 代理，只监听本机地址；
- 对外由 **Cloudflare Tunnel（cloudflared）** 把一个域名接入本机服务，不需要在路由器或防火墙上开放入站端口；
- 整个盒子不保存、不提交任何密钥或令牌。

## 基础环境：v86 Arch Linux

本盒子基于 v86 的 Arch Linux 环境，关键配置如下：

```text
profile=archlinux
relay_url=fetch
net_device_type=virtio
```

- `profile=archlinux`：使用 v86 的 Arch Linux 系统镜像；
- `relay_url=fetch`：使用浏览器 `fetch()` 转发 HTTP 请求，使虚拟机 HTTP 出口与当前宿主机浏览器出口 IP 一致；
- `net_device_type=virtio`：网卡使用 `virtio-net`。

启动后在 Arch 终端执行：

```bash
./networking.sh
curl http://api.ipify.org
```

> **网络限制说明**：`relay_url=fetch` 仅支持将虚拟机内的 HTTP（80）请求转发给浏览器的 `fetch()`，直接连接 443/HTTPS 或任意原始 TCP/UDP/QUIC 端口会被拒绝。因此 `curl http://api.ipify.org` 可正常拿到与浏览器一致的出口 IP，但如果需要 `cloudflared` 直连外部 443/7844 端口，需评估或切换支持原始传输层的网络后端。

## 本目录的文件

| 文件 | 说明 |
| --- | --- |
| `README.md` | 本说明 |
| `sing-box.json` | sing-box 的最小配置：SOCKS 入站 + direct 出站 |
| `setup.sh` | 下载 sing-box 1.14.6（linux-386）、校验 SHA-256、启动 sing-box |

## 快速开始

### 1. 安装并启动 sing-box

在 `arch-cftbox` 目录中执行：

```bash
chmod +x setup.sh
./setup.sh
```

官方 SHA-256（`sing-box-1.14.6-linux-386.tar.gz`）：

```text
322ca7412c5a418c97d35b8539f2aa9efe53f8650fffa9a8c09d546fd5275357
```

### 2. 测试 SOCKS 代理

```bash
curl --socks5-hostname 127.0.0.1:1080 -I https://example.com
./sing-box-1.14.6-linux-386/sing-box version
```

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

## 安全与注意事项

- **本仓库不包含任何密钥、令牌、隧道凭证或密码**，也不要把它们加进来。
- 隧道凭证文件（例如 `*.json`）和 `cloudflared` 的登录信息只保存在本机，不提交。
- SOCKS 只监听 `127.0.0.1`，不要改成 `0.0.0.0`。
