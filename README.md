# 个人练习项目（practice-notes）

这是一个用于记录学习与练习的小项目，包含基于浏览器 v86 Arch Linux 的在线演示页与 `arch-cftbox` 练习配置。

## 目录结构

- `index.html`：Arch v86 在线启动页（支持 `copy.sh/v86` 托管模式与 `libv86.js` 自托管真实状态检测模式）
- `arch-cftbox/README.md`：`arch-cftbox` 说明文档
- `arch-cftbox/sing-box.json`：`sing-box` 最小 SOCKS5 配置
- `arch-cftbox/setup.sh`：`sing-box` 下载、SHA-256 校验与启动脚本

## 重构改动说明

1. **移除 `index.html` 中的假定时就绪逻辑**：删掉了原版 iframe `load` 后按 3 秒 / 6 秒推进到“已就绪”的 `setTimeout` 定时器。
2. **明确区分托管 iframe 模式与自托管真检测模式**：
   - 托管模式（默认）：保留 `https://copy.sh/v86/?profile=archlinux&relay_url=fetch&net_device_type=virtio`，仅真实反馈 iframe 容器加载状态，提供 `./networking.sh` 与 `curl http://api.ipify.org` 一键复制及手动确认按钮。
   - 自托管模式：支持直接通过 `libv86.js` 实例化 `new V86({ net_device: { type: 'virtio', relay_url: 'fetch' } })`，监听 `emulator-ready` 与 `serial0-output-byte` 串口输出，真正检测 Arch 启动与联网完成。
3. **修复 `arch-cftbox/` 嵌套同名目录问题**：将原仓库中 `arch-cftbox/README.md/README.md` 等双层同名目录扁平化为标准文件路径，确保页面链接与 `./setup.sh` 正常运行。
