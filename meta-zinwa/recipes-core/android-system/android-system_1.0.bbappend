FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

# The Q25's list of container services to stub out, under the per-codename directory 50-stub-services reads:
# the hook runs before the property service exists and takes the codename from the vendor build.prop, where
# ro.product.vendor.device is "Q25".
SRC_URI:append:q25 = " file://stubbed-services-q25"

# The health HAL without its 10-minute wake alarm, under the per-codename directory 65-extra-init reads
# (see the file itself).
SRC_URI:append:q25 = " file://health-no-wake-alarm-q25.rc"

# Two sources of routine kernel log lines switched off at the drivers' own
# runtime switches, after every boot (see the script): the low-power logger's
# 5 s wake-reason line and the fuel gauge's readings.
SRC_URI:append:q25 = " file://q25-quiet-kernel-log.sh file://q25-quiet-kernel-log.service"

# PACKAGE_ARCH is MACHINE_ARCH, so this bumps the revision of the q25 package alone.
PR:append:q25 = ".3"

do_install:append:q25() {
    install -d ${D}${localstatedir}/lib/lxc/android/stubbed-services.d
    install -m 0644 ${UNPACKDIR}/stubbed-services-q25 \
        ${D}${localstatedir}/lib/lxc/android/stubbed-services.d/Q25
    install -d ${D}${localstatedir}/lib/lxc/android/extra-init.d/Q25
    install -m 0644 ${UNPACKDIR}/health-no-wake-alarm-q25.rc \
        ${D}${localstatedir}/lib/lxc/android/extra-init.d/Q25/health-no-wake-alarm.rc

    install -d ${D}${sbindir}
    install -m 0755 ${UNPACKDIR}/q25-quiet-kernel-log.sh ${D}${sbindir}/q25-quiet-kernel-log.sh
    # Enabled by a link, as the recipe does for mnt.mount: the recipe keeps
    # SYSTEMD_SERVICE empty so that an upgrade never restarts the container.
    install -m 0644 ${UNPACKDIR}/q25-quiet-kernel-log.service \
        ${D}${systemd_system_unitdir}/q25-quiet-kernel-log.service
    install -d ${D}${sysconfdir}/systemd/system/multi-user.target.wants
    ln -sf ${systemd_system_unitdir}/q25-quiet-kernel-log.service \
        ${D}${sysconfdir}/systemd/system/multi-user.target.wants/q25-quiet-kernel-log.service
}

FILES:${PN}:append:q25 = " ${sbindir}/q25-quiet-kernel-log.sh ${systemd_system_unitdir}/q25-quiet-kernel-log.service"
