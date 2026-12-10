# talkman: the glance screen (a dim clock while the display is off) and double tap to wake,
# set from Settings > Display. talkman-glance in talkman-config keeps the panel lit for it.
FILESEXTRAPATHS:prepend:talkman := "${THISDIR}/${PN}:"
SRC_URI:append:talkman = " file://0001-CardShell-glance-clock-and-double-tap-to-wake-Lumia-.patch"
PACKAGE_ARCH:talkman = "${MACHINE_ARCH}"
