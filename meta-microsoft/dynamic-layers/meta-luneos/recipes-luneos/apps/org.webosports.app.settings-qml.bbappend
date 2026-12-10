# talkman: Glance Screen and Double Tap to Wake switches in Settings > Display, for the
# shell's glance screen (luna-next-cardshell.bbappend).
FILESEXTRAPATHS:prepend:talkman := "${THISDIR}/${PN}:"
SRC_URI:append:talkman = " file://0001-Display-Glance-Screen-and-Double-Tap-to-Wake-switche.patch"
PACKAGE_ARCH:talkman = "${MACHINE_ARCH}"
