# ZTE E8820S OpenWrt 24.10.8 固件编译项目

## 概述

本项目用于为 **ZTE E8820S** 路由器编译定制化的 **OpenWrt 24.10.8** 固件。

**设备硬件规格**:
- CPU: MediaTek MT7621AT (MIPS 1004Kc, 双核880MHz)
- 内存: 256MB DDR3
- 闪存: 128MB NAND Flash
- 2.4G: MT7603EN (802.11n, 300Mbps)
- 5G: MT7612EN (802.11ac, 867Mbps)
- 网口: 1 WAN + 4 LAN 千兆
- USB: USB 2.0

---

## 预置插件

### 基础功能
- ✅ LuCI Web管理界面
- ✅ 完整中文语言包 (zh-cn)
- ✅ PPPoE/静态IP/DHCP
- ✅ firewall4 防火墙 + NAT硬件加速
- ✅ WiFi驱动 (kmod-mt7603 + kmod-mt7612e)
- ✅ USB存储支持

### 用户指定插件
| 插件 | 包名 | 功能 |
|------|------|------|
| 1. Terminal | ttyd + luci-app-ttyd | 网页终端 |
| 2. Docker | dockerd + luci-app-dockerman | Docker容器管理 |
| 3. Wake on LAN | etherwake + luci-app-wol | 网络唤醒 |

### 额外工具
- htop, nano, curl, wget-ssl
- openssh-sftp-server
- UPnP (miniupnpd)
- ext4/vfat文件系统支持
- fdisk, block-mount
- iperf3, tcpdump

---

## 🚀 快速编译：GitHub Actions云编译（推荐）

**无需本地环境，利用GitHub免费服务器编译，约1-2小时完成。**

### 步骤

1. **Fork本项目**
   - 在GitHub创建一个新仓库，或Fork现有的编译项目
   - 将本项目中的所有文件上传到你的GitHub仓库

2. **启用Actions**
   - 进入你的GitHub仓库页面
   - 点击 **Actions** 标签页
   - 点击 **I understand my workflows, go ahead and enable them**

3. **开始编译**
   - 在Actions页面左侧选择 **Build ZTE E8820S OpenWrt Firmware**
   - 点击 **Run workflow** 按钮
   - 选择main分支，点击 **Run workflow** 开始编译

4. **下载固件**
   - 等待编译完成（约1-2小时）
   - 编译完成后，进入对应的Workflow run
   - 在页面底部的 **Artifacts** 区域下载 `openwrt-24.10-zte-e8820s-firmware`
   - 解压后即可获得固件文件

---

## 🔧 本地编译（Ubuntu/Debian）

### 环境要求
- Ubuntu 20.04+ / Debian 11+
- 至少4GB RAM
- 至少15GB可用磁盘空间
- 良好的网络环境

### 一键编译

```bash
# 1. 下载或克隆本项目文件到本地
cd e8820s-openwrt

# 2. 运行一键编译脚本
chmod +x build.sh
bash build.sh
```

### 手动编译步骤

```bash
# 1. 安装编译依赖
sudo apt update
sudo apt install -y build-essential clang flex bison g++ gawk gcc-multilib \
    gettext git libncurses-dev libssl-dev python3-distutils python3-setuptools \
    rsync swig unzip zlib1g-dev file wget xsltproc

# 2. 克隆OpenWrt 24.10.8源码
git clone --depth 1 --branch v24.10.8 https://git.openwrt.org/openwrt/openwrt.git
cd openwrt

# 3. 添加ZTE E8820S设备支持
cp ../mt7621_zte_e8820s.dts target/linux/ramips/dts/

# 将 mt7621.mk.patch 中的内容追加到 target/linux/ramips/image/mt7621.mk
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

# 4. 更新feeds
./scripts/feeds update -a
./scripts/feeds install -a

# 5. 应用配置
cp ../e8820s.config .config
make defconfig

# 6. 开始编译（-j后面的数字根据CPU核心数调整）
make download -j$(nproc)
make -j$(nproc) V=s
```

### 编译产物位置
```
openwrt/bin/targets/ramips/mt7621/
├── openwrt-24.10.8-ramips-mt7621-zte_e8820s-squashfs-factory.bin   # 首次刷机
└── openwrt-24.10.8-ramips-mt7621-zte_e8820s-squashfs-sysupgrade.bin # 系统升级
```

---

## 📱 刷机教程

### 前置条件
- 已刷入Breed不死引导（推荐 [breed-mt7621-zte-e8820s.bin](https://breed.hackpascal.net/breed-mt7621-zte-e8820s.bin)）
- 已备份原厂固件和EEPROM

### 刷机步骤

1. **进入Breed**: 按住Reset键→通电→等待10秒后松开Reset
2. **连接Breed**: 电脑网线连LAN口，浏览器访问 `http://192.168.1.1`
3. **备份**（重要!）: 备份所有固件和EEPROM
4. **修改MAC**: LAN MAC为路由器底部标签地址，WAN MAC = LAN MAC末位+1
5. **刷入固件**:
   - 固件更新 → 选择 `*-factory.bin`
   - 闪存分区选择: **极路由 HC5962/B70**（NAND布局兼容）
   - 勾选"自动重启"，点击上传
6. **等待启动**（约2-3分钟）
7. **登录系统**: 浏览器访问 `http://192.168.1.1`，用户名 `root`，默认无密码或 `password`

### 升级固件
在OpenWrt系统内进入 **系统 → 固件备份/升级**，选择 `*-sysupgrade.bin` 文件升级即可。

---

## 📝 刷机后配置

首次登录后建议执行以下操作：

```bash
# 通过SSH登录路由器（192.168.1.1）
# 用户名: root

# 如需设置密码
passwd root

# 设置中文界面（如未默认中文）
uci set luci.main.lang='zh_cn'
uci commit luci

# 重启
reboot
```

---

## ⚠️ 注意事项

1. **Docker使用提示**:
   - MT7621为MIPS架构，性能有限，不建议运行较重的容器
   - 128MB闪存中系统分区有限，建议挂载USB存储作为Docker数据目录
   - 可通过编辑 `/etc/docker/daemon.json` 修改Docker数据根目录

2. **NAND Flash已知问题**:
   - 执行重置后有概率出现WiFi驱动加载异常（MT7621 NAND通病）
   - 如遇问题建议重新刷入固件

3. **内存优化建议**:
   - 如需运行Docker，建议通过USB外接存储创建swap分区
   - 不建议同时启用大量插件

---

## 📂 项目文件说明

```
e8820s-openwrt/
├── .github/workflows/build.yml    # GitHub Actions云编译配置
├── script/
│   ├── diy-part1.sh               # 自定义脚本1 (feeds更新前)
│   └── diy-part2.sh               # 自定义脚本2 (编译前)
├── mt7621_zte_e8820s.dts          # 设备树文件 (硬件引脚定义)
├── mt7621.mk.patch                # 设备编译定义
├── e8820s.config                  # OpenWrt编译配置（含所有插件）
├── build.sh                       # 本地一键编译脚本
├── install-plugins.sh             # 插件安装脚本（基础固件后装插件用）
├── .gitignore                     # Git忽略文件
└── README.md                      # 本说明文档
```

---

## ❓ 常见问题

**Q: 为什么官方OpenWrt源码不支持E8820S？**
A: ZTE E8820S是运营商定制机型，未进入官方OpenWrt支持列表，需要手动添加dts设备树文件来适配。

**Q: 编译失败怎么办？**
A: 检查编译环境依赖是否完整，尝试使用单线程编译 `make -j1 V=s` 查看具体错误。

**Q: 可以在Windows/Mac上编译吗？**
A: 推荐使用WSL2 (Windows) 或虚拟机安装Ubuntu编译，或直接使用GitHub Actions云编译。

**Q: 刷完无法启动？**
A: 确认使用的是factory.bin而非sysupgrade.bin，确认Breed中闪存分区选择正确，尝试重新刷入。
