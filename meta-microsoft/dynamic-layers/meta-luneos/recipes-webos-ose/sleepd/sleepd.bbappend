# talkman: kernel suspend (s2idle) resets the phone - three times in a day of use
# (2026-12-09), each right after sleepd suspended the audio sinks, with nothing in
# pstore after. Until that is found, sleepd does not start suspend on talkman: the
# display still blanks and the phone stays awake (it has no CPU idle states
# described yet, so s2idle saves little over that anyway).
do_install:append:talkman() {
    sed -i 's/^enable_idle_check_thread = true$/enable_idle_check_thread = false/' \
        ${D}${sysconfdir}/default/sleepd.conf
    grep -q '^enable_idle_check_thread = false$' ${D}${sysconfdir}/default/sleepd.conf
}
