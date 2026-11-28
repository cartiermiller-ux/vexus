#!/bin/bash
set -u
LOG=/www/vexus/logs/healthcheck.log
STATE=/www/vexus/run/health_alert.last
MAINT=/www/vexus/run/maintenance
EMAIL="REPLACE_ME_ALERT_EMAIL"
TS=$(date '+%F %T')
fail=0
msg=""

mark() { fail=1; msg="$msg[FAIL] $1\n"; }

# 维护模式：只记录不告警
if [ -f "$MAINT" ]; then
  echo "$TS MAINTENANCE $(cat "$MAINT")" >> "$LOG"
  exit 0
fi

# 1) 首页
code=$(curl -sk -o /dev/null -m 20 --resolve vexus.us.com:443:127.0.0.1 -w '%{http_code}' https://vexus.us.com/ 2>/dev/null)
[ "$code" = "200" ] || mark "site home http=$code"
# 2) API
code=$(curl -sk -o /dev/null -m 20 --resolve vexus.us.com:443:127.0.0.1 -w '%{http_code}' "https://vexus.us.com/api/item!list.action" 2>/dev/null)
[ "$code" = "200" ] || mark "site api http=$code"
# 3) 后台登录页
code=$(curl -sk -o /dev/null -m 20 --resolve vexus.us.com:443:127.0.0.1 -w '%{http_code}' https://vexus.us.com/admin/login.jsp 2>/dev/null)
[ "$code" = "200" ] || mark "admin login http=$code"
# 4) Tomcat 进程
pgrep -f 'catalina.base=/opt/vexus/tomcat9' >/dev/null || mark "tomcat process missing"
# 5) MySQL
/www/server/mysql/bin/mysqladmin --defaults-file=/root/.my.cnf ping >/dev/null 2>&1 || mark "mysql ping fail"
# 6) Redis 6382
/www/server/redis/src/redis-cli -p 6382 ping 2>/dev/null | grep -q PONG || mark "redis 6382 fail"
# 7) 磁盘
root_use=$(df / | awk 'NR==2{gsub("%","",$5);print $5}')
[ "${root_use:-0}" -lt 90 ] || mark "disk / use=${root_use}%"
www_avail=$(df -m /www | awk 'NR==2{print $4}')
[ "${www_avail:-0}" -gt 5000 ] || mark "disk /www avail=${www_avail}MB"
# 8) 内存
avail=$(free -m | awk '/Mem:/{print $7}')
[ "${avail:-0}" -gt 300 ] || mark "mem available=${avail}MB"

if [ $fail -eq 0 ]; then
  echo "$TS OK" >> "$LOG"
else
  echo "$TS ALERT $msg" >> "$LOG"
  # 30 分钟内不重复发邮件
  last=0
  [ -f "$STATE" ] && last=$(cat "$STATE")
  now=$(date +%s)
  if [ $((now - last)) -gt 1800 ]; then
    printf "From: Vexus Monitor <noreply@vexus.us.com>\nTo: %s\nSubject: [VEXUS ALERT] %s 异常\n\n服务器时间: %s\n主机: %s\n\n%s\n\n请登录服务器检查: /www/vexus/logs/healthcheck.log\n" \
      "$EMAIL" "$(hostname)" "$TS" "$(hostname)" "$msg" | /usr/sbin/sendmail -t 2>/tmp/health_mail.err
    echo "$now" > "$STATE"
  fi
fi
