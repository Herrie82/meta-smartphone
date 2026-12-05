FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

# The Xperia X's Bluetooth address path, which LineageOS sets in a system
# property file the Halium GSI does not carry; see the .rc file. Installed under
# the per-codename directory 65-extra-init reads (ro.product.vendor.device=suzu).
SRC_URI:append:suzu = " file://bt-bdaddr-suzu.rc"

# PACKAGE_ARCH is MACHINE_ARCH, so this bumps the revision of the suzu package
# alone.
PR:append:suzu = ".1"

do_install:append:suzu() {
    install -d ${D}${localstatedir}/lib/lxc/android/extra-init.d/suzu
    install -m 0644 ${UNPACKDIR}/bt-bdaddr-suzu.rc \
        ${D}${localstatedir}/lib/lxc/android/extra-init.d/suzu/bt-bdaddr.rc
}
