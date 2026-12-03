SUMMARY = "Firmware for the Lumia 950 (talkman)"
DESCRIPTION = "Modem (MBA and MPSS), ADSP, Adreno 420/418, QCA6174 Wi-Fi and Bluetooth, \
and the iCE5LP calibration of this device. These files may not be redistributed, \
so they are not in this layer: set TALKMAN_FIRMWARE in local.conf to a tarball \
of them, taken from the phone's own partitions (paths as under /lib/firmware)."
LICENSE = "CLOSED"

TALKMAN_FIRMWARE ??= ""

python () {
    if not d.getVar('TALKMAN_FIRMWARE'):
        raise bb.parse.SkipRecipe('set TALKMAN_FIRMWARE to a tarball of the talkman firmware')
}

SRC_URI = "file://${TALKMAN_FIRMWARE};subdir=firmware"
S = "${UNPACKDIR}/firmware"

COMPATIBLE_MACHINE = "talkman"
PACKAGE_ARCH = "${MACHINE_ARCH}"

do_install() {
    install -d ${D}${nonarch_base_libdir}/firmware
    cp -r --no-preserve=ownership ${S}/. ${D}${nonarch_base_libdir}/firmware/
}

FILES:${PN} = "${nonarch_base_libdir}/firmware"
INSANE_SKIP:${PN} = "arch already-stripped"
