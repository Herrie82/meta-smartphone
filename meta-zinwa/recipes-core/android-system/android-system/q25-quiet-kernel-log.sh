#!/bin/sh
# Zinwa Q25: switch off two sources of routine kernel log lines, at the drivers'
# own switches. Both are runtime settings and are back at the vendor's defaults
# after a reboot, so this runs at every boot.
#
# Measured on a Q25 on 2 Jan 2027 (screen on, on the charger, ten minutes
# each), kernel lines per minute in the journal: 23 from the logger and 20 from
# the gauge before, none from either after. In 11.75 h of journal the two were
# 4.2 MB and 0.8 MB of the kernel's 17.4 MB of message text.

log() { echo "q25-quiet-kernel-log: $*"; }

set_knob() {
    [ -w "$1" ] || { log "no $1, skipping"; return 0; }
    old=$(cat "$1" 2>/dev/null)
    if echo "$2" > "$1"; then
        log "$1: $old -> $2"
    else
        log "could not write $2 to $1"
    fi
}

# The low-power logger of mtk_lpm_dbg_common_v1 prints, every 5 s, the wake
# reason of the last idle state ("[SPM] system_bus wake up by ...", ~500 bytes)
# and the active wakeup sources ("Pending Wakeup Sources: ..."). The node takes
# the period in ms. 0 would stop the timer for good (nothing restarts it); one
# hour keeps a sample and can be undone by writing 5000. The wake reason of a
# real suspend is printed on resume by another path and is not affected.
set_knob /proc/mtk_lpm/lpm/logger/interval 3600000

# The fuel gauge. FG_daemon_log_level sets the level of the kernel driver's
# bm_err()/bm_debug() macros and sends the same level to fuelgauged, which
# writes its own lines to /dev/kmsg ("MTK_BH: ..."). The vendor default is 3,
# at which the driver logs every current reading ("[reg_to_current],
# is_charging=0") and a status block every minute. MediaTek prints all of that
# through bm_err(), so 2 also hides that driver's real error lines; write 3 to
# .../power_supply/battery/log_level afterwards to get the kernel half back.
#
# The command only reaches fuelgauged once it has registered with the kernel,
# and mtk-fuelgauged.service starts it after the container is up.
i=0
while [ $i -lt 60 ] && ! pidof fuelgauged >/dev/null 2>&1; do
    i=$((i + 1))
    sleep 1
done
sleep 5
for f in /sys/devices/platform/soc/*.pwrap/*/mt6358-gauge/FG_daemon_log_level; do
    set_knob "$f" 2
done
exit 0
