# v86-env2-node

v86 + sing-box 浏览器节点：Arch + fetch + virtio，Env2 住宅出口。

## 已验证的可用配置

- 虚拟机：v86，Arch Linux（`profile=archlinux`）
- 中继：`fetch`（`relay_url=fetch`）
- 网卡：virtio（`net_device_type=virtio`）
- 出口：宿主机上的 sing-box，Env2 住宅出口
- 打开地址：

  <https://copy.sh/v86/?profile=archlinux&relay_url=fetch&net_device_type=virtio>

## 验证结果

- 在浏览器里的 Arch Linux 虚拟机中查询出口 IP，与宿主机出口 IP 一致。
- 虚拟机流量走宿主机 sing-box 的 Env2 住宅出口，不再是数据中心 / 默认出口。

## 使用方法

1. 在宿主机上启动 sing-box，并确认其出口为 Env2 住宅 IP。
2. 用浏览器打开上面的 v86 链接，等待 Arch Linux 启动并联网。
3. 在虚拟机里查询出口 IP（例如访问 IP 查询页或用 `curl` 查询），与宿主机出口 IP 对照。
4. 两者一致，即说明节点已按预期工作。

## 说明

- 关键在三项参数组合：Arch 镜像 + fetch 中继 + virtio 网卡。
- 若更换镜像、中继或网卡类型，需要重新验证出口 IP 是否仍与宿主机一致。
