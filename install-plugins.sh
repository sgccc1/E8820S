#!/bin/sh
# ZTE E8820S OpenWrt 24.10 插件安装脚本
# 刷入基础固件后，通过SSH登录路由器执行此脚本安装插件
# 使用方法: sh install-plugins.sh

set -e

echo "=========================================="
echo " ZTE E8820S OpenWrt 插件安装脚本"
echo "=========================================="

# 配置国内镜像源(加速下载)
echo "[1/6] 配置软件源..."
sed -i 's_downloads.openwrt.org_mirrors.tuna.tsinghua.edu.cn/openwrt_g' /etc/opkg/distfeeds.conf

# 更新软件包列表
echo "[2/6] 更新软件包列表..."
opkg update

# 安装中文语言包
echo "[3/6] 安装中文语言包..."
opkg install luci-i18n-base-zh-cn \
            luci-i18n-firewall-zh-cn \
            luci-i18n-opkg-zh-cn

# 安装 Terminal (ttyd 网页终端)
echo "[4/6] 安装 Terminal (ttyd)..."
opkg install ttyd luci-app-ttyd luci-i18n-ttyd-zh-cn

# 安装 Wake on LAN (网络唤醒)
echo "[5/6] 安装 Wake on LAN..."
opkg install etherwake luci-app-wol luci-i18n-wol-zh-cn

# 安装 Docker (注意: MT7621性能有限，建议外接USB存储)
echo "[6/6] 安装 Docker..."
opkg install dockerd docker docker-compose \
            luci-app-dockerman luci-i18n-dockerman-zh-cn \
            luci-lib-docker \
            kmod-br-netfilter kmod-ip6tables kmod-ipt-conntrack \
            kmod-ipt-extra kmod-ipt-nat kmod-ipt-physdev \
            kmod-nf-ipt6 kmod-nf-ipvs kmod-veth \
            cgroupfs-mount fuse-overlayfs \
            iptables-mod-extra iptables-mod-physdev

# 配置中文语言和时区
echo ""
echo "配置中文界面和时区..."
uci set luci.main.lang='zh_cn'
uci set system.@system[0].timezone='CST-8'
uci set system.@system[0].zonename='Asia/Shanghai'
uci commit

# 配置Docker使用USB存储(可选)
echo ""
echo "Docker已安装。注意："
echo "- 路由器闪存空间有限，建议挂载USB设备作为Docker数据目录"
echo "- 如需配置Docker数据目录，编辑 /etc/docker/daemon.json"
echo "- MT7621性能有限，不建议运行较重的容器"

echo ""
echo "=========================================="
echo " 插件安装完成！"
echo "建议执行 reboot 重启路由器使所有插件生效"
echo "=========================================="
