#!/bin/bash
# OpenWrt 24.10 ZTE E8820S 自动编译脚本
# 使用方法: bash build.sh

set -e

echo "=========================================="
echo " OpenWrt 24.10 ZTE E8820S 固件编译脚本"
echo "=========================================="

# 1. 安装编译依赖
echo "[1/6] 安装编译依赖..."
sudo apt update
sudo apt install -y build-essential clang flex bison g++ gawk gcc-multilib \
    gettext git libncurses-dev libssl-dev python3-distutils python3-setuptools \
    rsync swig unzip zlib1g-dev file wget xsltproc

# 2. 克隆OpenWrt 24.10源码
echo "[2/6] 克隆OpenWrt 24.10源码..."
if [ ! -d "openwrt" ]; then
    git clone --depth 1 --branch v24.10.8 https://git.openwrt.org/openwrt/openwrt.git openwrt
fi
cd openwrt

# 3. 添加ZTE E8820S设备支持
echo "[3/6] 添加ZTE E8820S设备支持..."
# 复制dts文件
cp ../mt7621_zte_e8820s.dts target/linux/ramips/dts/

# 添加到Makefile
if ! grep -q "zte_e8820s" target/linux/ramips/image/mt7621.mk; then
    cat >> target/linux/ramips/image/mt7621.mk << 'EOF'

define Device/zte_e8820s
  $(Device/dsa-migration)
  $(Device/uimage-lzma-loader)
  BLOCKSIZE := 128k
  PAGESIZE := 2048
  KERNEL_SIZE := 4096k
  IMAGE_SIZE := 125184k
  UBINIZE_OPTS := -E 5
  IMAGES += factory.bin
  IMAGE/factory.bin := append-kernel | pad-to $$(KERNEL_SIZE) | append-ubi | check-size
  IMAGE/sysupgrade.bin := sysupgrade-tar | append-metadata
  DEVICE_VENDOR := ZTE
  DEVICE_MODEL := E8820S
  DEVICE_PACKAGES := kmod-mt7603 kmod-mt7612e kmod-usb2 kmod-usb-storage uboot-envtools
  SUPPORTED_DEVICES += zte,e8820s
endef
TARGET_DEVICES += zte_e8820s
EOF
fi

# 4. 更新feeds
echo "[4/6] 更新并安装feeds..."
./scripts/feeds update -a
./scripts/feeds install -a

# 5. 配置编译选项
echo "[5/6] 配置编译选项..."
cp ../e8820s.config .config
make defconfig

# 6. 开始编译
echo "[6/6] 开始编译固件 (使用$(nproc)线程)..."
echo "编译可能需要1-3小时，请耐心等待..."
make download -j$(nproc)
make -j$(nproc) V=s

echo "=========================================="
echo " 编译完成!"
echo " 固件位于: bin/targets/ramips/mt7621/"
echo "=========================================="
ls -lh bin/targets/ramips/mt7621/*e8820s* 2>/dev/null || echo "未找到e8820s固件文件，请检查编译日志"
