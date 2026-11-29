#!/bin/bash
# arch-cftbox 安装脚本
# 用途：下载 sing-box 1.14.6（linux-386），校验 SHA-256，检查配置并启动 sing-box。
# 本脚本不包含任何密钥、令牌或隧道凭证。
# 用法：在 arch-cftbox 目录中执行：chmod +x setup.sh && ./setup.sh
set -euo pipefail

cd "$(dirname "$0")"

VERSION="1.14.6"
ARCH="linux-386"
FILE="sing-box-${VERSION}-${ARCH}.tar.gz"
# 官方发布页给出的 sing-box-1.14.6-linux-386.tar.gz 的 SHA-256
SHA256="322ca7412c5e418c97d35b8539f2aa9efe53f8650fffa9a8c09d546fd5275357"
URL="https://github.com/SagerNet/sing-box/releases/download/v${VERSION}/${FILE}"

if [ ! -f sing-box.json ]; then
  echo "错误：在当前目录中找不到 sing-box.json，请先进入 arch-cftbox 目录再执行本脚本。" >&2
  exit 1
fi

# 下载官方发布包
echo "正在下载 ${URL} ..."
curl -L -o "${FILE}" "${URL}"

# 校验 SHA-256，校验失败会立即退出，不会继续解压和启动
echo "正在校验 SHA-256 ..."
echo "${SHA256}  ${FILE}" | sha256sum -c -

# 解压
tar -xzf "${FILE}"

BIN="./sing-box-${VERSION}-${ARCH}/sing-box"
"${BIN}" version

# 先检查配置，再启动
"${BIN}" check -c sing-box.json

echo "配置检查通过，正在启动 sing-box（SOCKS 监听 127.0.0.1:1080）..."
exec "${BIN}" run -c sing-box.json
