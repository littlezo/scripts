#!/bin/bash
# WS 高并发内核优化应用脚本（2026-08-12）
# 用法：sudo bash ws-tune.sh（备份 /etc/sysctl.conf → 应用 ws-sysctl.conf → 持久化 → 校验）
set -e

CONF_DIR="$(cd "$(dirname "$0")/../conf.d" && pwd)"
WS_CONF="$CONF_DIR/ws-sysctl.conf"
BACKUP_DIR="$CONF_DIR/backup"
mkdir -p "$BACKUP_DIR"

if [ ! -f "$WS_CONF" ]; then
    echo "错误: $WS_CONF 不存在"; exit 1
fi

# 1. 备份当前 /etc/sysctl.conf
BAK="$BACKUP_DIR/sysctl.conf.bak-$(date +%Y%m%d%H%M%S)"
if [ -f /etc/sysctl.conf ]; then
    cp /etc/sysctl.conf "$BAK"
    echo "已备份 /etc/sysctl.conf → $BAK"
else
    echo "警告: /etc/sysctl.conf 不存在（跳过备份）"
fi

# 2. 应用 ws-sysctl.conf（即时生效 + 持久化去重）
echo "== 应用 $WS_CONF =="
while IFS='=' read -r key val; do
    key=$(echo "$key" | xargs)
    # 跳过空行/注释
    [ -z "$key" ] || [[ "$key" == \#* ]] && continue
    val=$(echo "$val" | xargs)
    echo "  $key = $val"
    sysctl -w "$key=$val"
    # 持久化（存在则替换，否则追加）
    if grep -qE "^${key//./\\.}\s*=" /etc/sysctl.conf 2>/dev/null; then
        sed -i -E "s|^${key//./\\.}\s*=.*|$key = $val|" /etc/sysctl.conf
    else
        echo "$key = $val" >> /etc/sysctl.conf
    fi
done < "$WS_CONF"

# 3. 校验
echo "== 校验 =="
for key in net.ipv4.tcp_fin_timeout net.netfilter.nf_conntrack_max \
           net.netfilter.nf_conntrack_tcp_timeout_time_wait \
           net.ipv4.tcp_keepalive_time net.ipv4.ip_local_port_range; do
    echo "  $key = $(sysctl -n "$key" 2>/dev/null)"
done
echo "== 完成（持久化于 /etc/sysctl.conf，备份于 $BACKUP_DIR）=="
