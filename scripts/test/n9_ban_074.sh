#!/bin/bash
# % CPU cua luong giao dien va cua ca app moi 5 giay sau khi mo (de biet app ban bao lau). $1 = ban dung, $2 = so giay
. scripts/test/n9_074.sh
$A shell "am force-stop com.yomihub.app; sleep 1; am start -W -n com.yomihub.app/com.kodjodevf.mangayomi.MainActivity >/dev/null; P=\$(pidof com.yomihub.app); a=0;b=0;t=0; while [ \$t -le ${2:-80} ]; do set -- \$(cat /proc/\$P/task/\$P/stat | sed 's/.*) //'); m=\$((\${12}+\${13})); set -- \$(cat /proc/\$P/stat | sed 's/.*) //'); p=\$((\${12}+\${13})); echo \"\$t \$(((m-a)/5)) \$(((p-b)/5))\"; a=\$m; b=\$p; sleep 5; t=\$((t+5)); done" | tr -d '\r' | awk -v b="$1" 'BEGIN{printf "%s giay:giaodien%%/tong%% ",b} {printf "%s:%s/%s ",$1,$2,$3} END{print ""}' | tee -a "$EV/ban_sau_mo_$1.txt"
