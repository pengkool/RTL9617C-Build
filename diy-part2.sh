#!/bin/bash
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#
# Copyright (c) 2019-2024 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#

# Modify default IP
#sed -i 's/192.168.1.1/192.168.50.5/g' package/base-files/files/bin/config_generate

# Modify default theme

#sed -i 's/luci-theme-bootstrap/luci-theme-argon/g' feeds/luci/collections/luci/Makefile

# Modify hostname
#sed -i 's/OpenWrt/P3TERX-Router/g' package/base-files/files/bin/config_generate

# ---------------------------------------------------------------------------
# Fix: Rust 1.96.1 "failed to download llvm from ci" (curl 404 -> exit code 2)
# 根因：Rust 新版 bootstrap 默认去 ci-artifacts.rust-lang.org 下载预编译 LLVM，
#       该构建产物已被官方清理（404）。feed 里的 --set 只写在 configure 阶段，
#       实际执行的 x.py dist 命令没有这个参数，导致设置失效。
# 修复：在真正执行的 x.py 命令里强制加 --set=llvm.download-ci-llvm=false，
#       让 bootstrap 改为本地编译 LLVM（不再从 CI 下载）。
# ---------------------------------------------------------------------------
RUST_MK="feeds/packages/lang/rust/Makefile"
if [ -f "$RUST_MK" ]; then
    # 在 Host/Compile 的 x.py 命令中注入 --set（若尚未包含）
    if ! grep -q -- '--set=llvm.download-ci-llvm=false' "$RUST_MK"; then
        sed -i 's|--build-dir $(HOST_BUILD_DIR)/build \\|--set=llvm.download-ci-llvm=false \\\n\t\t--build-dir $(HOST_BUILD_DIR)/build \\|' "$RUST_MK"
    fi
    echo "Patched: $RUST_MK (download-ci-llvm=false, build LLVM locally)"
else
    echo "WARN: $RUST_MK not found, skip rust fix"
fi

# ---------------------------------------------------------------------------
# Fix: rtl9617c-wfo PE 固件校验失败
# 报错：ValueError: unvalidated PE instruction(s): 0xbfc01484: 0x00200008 (jr $at)
# 根因：ImmortalWrt 的 init_build_environment.sh 在 ubuntu-22.04 安装了 clang-22，
#       rtl9617c-wfo/firmware/Makefile 只查找 clang-17/18/19/20/21，于是回退到
#       /usr/bin/clang（实际是 clang-22）。clang 19+ 会为 PE0 RX 代码生成跳转表
#       (lw $1, $JTI...; jr $1)，而 Taroko PE ISA 校验脚本 check_pe_isa.py
#       禁止除入口跳板外的所有间接 jr，导致固件编译在校验阶段失败。
# 修复：给 PE 固件 CFLAGS 加 -fno-jump-tables（等价于 clang 18 的默认行为），
#       让 clang 22 生成直接分支，通过 ISA 校验。
# ---------------------------------------------------------------------------
WFO_FW_MK="feeds/rtl9617c/rtl9617c-wfo/firmware/Makefile"
if [ -f "$WFO_FW_MK" ]; then
    if ! grep -q -- '-fno-jump-tables' "$WFO_FW_MK"; then
        sed -i 's|-fno-unroll-loops \\|-fno-unroll-loops -fno-jump-tables \\|' "$WFO_FW_MK"
    fi
    echo "Patched: $WFO_FW_MK (-fno-jump-tables for clang>=19)"
else
    echo "WARN: $WFO_FW_MK not found, skip PE ISA fix"
fi

#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#
# Copyright (c) 2019-2024 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#

# Modify default IP
#sed -i 's/192.168.1.1/192.168.50.5/g' package/base-files/files/bin/config_generate

# Modify default theme
#sed -i 's/luci-theme-bootstrap/luci-theme-argon/g' feeds/luci/collections/luci/Makefile

# Modify hostname
#sed -i 's/OpenWrt/P3TERX-Router/g' package/base-files/files/bin/config_generate
