#!/bin/bash
# ============================================================================
# Vexus 在线标记清理脚本（2026-11-29）
# 背景：登录/注册会写 Redis 键 ONLINEUSER_PARTYID_<uuid>，原逻辑永不过期，
#       导致注册过的账号长期显示「在线」。本脚本清理超过 N 小时没有重新登录的标记。
# 用法：bash online_cleanup.sh [小时数]     默认 12 小时
# 部署：/etc/cron.d/vexus-online-cleanup
#        */10 * * * * root /bin/bash /www/vexus/bin/online_cleanup.sh >> /www/vexus/logs/online_cleanup.log 2>&1
# ============================================================================
HOURS="${1:-12}"
REDIS="/www/server/redis/src/redis-cli -p 6382 -n 0"
NOW_MS=$(date +%s%3N)
THRESH=$((HOURS * 3600 * 1000))
DEL=0

for k in $($REDIS --raw keys 'ONLINEUSER_PARTYID_*' 2>/dev/null); do
  v=$($REDIS --raw get "$k" 2>/dev/null)
  ms=$(printf '%s' "$v" | grep -oE '[0-9]{13}' | head -1)
  [ -z "$ms" ] && continue
  if [ $((NOW_MS - ms)) -gt $THRESH ]; then
    $REDIS del "$k" >/dev/null 2>&1
    DEL=$((DEL + 1))
  fi
done
echo "$(date '+%F %T') online_cleanup checked, deleted=$DEL"
