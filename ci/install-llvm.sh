#!/usr/bin/env bash
# Durable architecture-specific toolchains; no compiler build in wheel jobs.
set -euo pipefail
arch=$(uname -m)
case "$arch" in
  x86_64) sha=29bf8646a1a0280a9eb6ffe07648f67aa38d811fbd16cd54cef25e00d4884271 ;;
  aarch64) sha=6764db68900db5e2b75aa585af7c01828c8e38a588796e2bd53916bd55ace98a ;;
  *) echo "Unsupported LLVM architecture: $arch" >&2; exit 1 ;;
esac
url="https://github.com/compiler-team-ru/asctile/releases/download/llvm-ca7933e-manylinux_2_28-v1/llvm-${arch}.tar.xz"
curl -fL --retry 3 "$url" -o /tmp/llvm.tar.xz
printf '%s  /tmp/llvm.tar.xz\n' "$sha" | sha256sum -c -
mkdir -p /opt/llvm /opt/licenses
tar -xJf /tmp/llvm.tar.xz -C /opt/llvm --strip-components=1
rm /tmp/llvm.tar.xz
cp /opt/llvm/LICENSE.TXT /opt/licenses/LLVM.txt
grep -F 'ca7933e47d3a3451d81e72ac174dcb5aa28b59d1' /opt/llvm/include/llvm/Support/VCSRevision.h
test "$(/opt/llvm/bin/llvm-config --version)" = 22.1.8
