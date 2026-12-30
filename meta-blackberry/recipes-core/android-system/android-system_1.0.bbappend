FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

PR:append:athena = ".1"

# The KEY2's list for 50-stub-services, under the per-codename directory the
# hook looks in. The hook takes the codename from the vendor's build.prop, and
# the LineageOS 22.2 vendor says bbf100, not athena (an older vendor image did
# say athena), so the list is installed under both names.
#
# The file carries the device in its name because other layers ship lists from
# the same recipe and the same FILESEXTRAPATHS scheme: two layers both adding
# file://stubbed-services would resolve to whichever layer is searched first.
SRC_URI:append:athena = " file://stubbed-services-athena"

do_install:append:athena() {
    install -d ${D}${localstatedir}/lib/lxc/android/stubbed-services.d
    install -m 0644 ${UNPACKDIR}/stubbed-services-athena \
        ${D}${localstatedir}/lib/lxc/android/stubbed-services.d/bbf100
    ln -sf bbf100 ${D}${localstatedir}/lib/lxc/android/stubbed-services.d/athena
}
