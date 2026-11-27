#!/bin/bash
# DIY Part 2 - 在安装feeds之后、make defconfig之前执行
# 可以在这里修改配置或添加自定义文件

echo "Executing diy-part2.sh..."

# 修改默认IP (可选)
# sed -i 's/192.168.1.1/192.168.5.1/g' package/base-files/files/bin/config_generate

# 修改默认主机名
sed -i 's/OpenWrt/ZTE-E8820S/g' package/base-files/files/bin/config_generate

# 设置默认时区
sed -i "s/timezone='UTC'/timezone='CST-8'/" package/base-files/files/bin/config_generate
sed -i "/timezone='CST-8'/a \ \ \ \ \ \ \ \ set system.@system[-1].zonename='Asia/Shanghai'" package/base-files/files/bin/config_generate

# 设置默认语言为中文
echo "
# Set default language to Chinese
uci set luci.main.lang='zh_cn'
uci commit luci
" >> package/lean/default-settings/files/zzz-default-settings 2>/dev/null || true

echo "diy-part2.sh completed."
