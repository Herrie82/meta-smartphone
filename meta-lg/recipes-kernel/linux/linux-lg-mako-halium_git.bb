require recipes-kernel/linux/linux.inc
require recipes-kernel/linux/halium-kernel.inc
require recipes-kernel/linux/halium-kernel-3.4.inc
require recipes-kernel/linux/waydroid-kernel.inc

SECTION = "kernel"

# Mark archs/machines that this kernel supports
COMPATIBLE_MACHINE = "mako-halium"

DESCRIPTION = "Linux kernel for the LG Mako (Nexus 4) device based on the offical \
source from Google/LG"

ANDROID_BOOTIMG_CMDLINE = "console=ttyHSL0,115200,n8 androidboot.hardware=mako lpj=67677 user_debug=31 vmalloc=340M"
ANDROID_BOOTIMG_KERNEL_RAM_BASE = "0x80208000"
ANDROID_BOOTIMG_RAMDISK_RAM_BASE = "0x81800000"
ANDROID_BOOTIMG_SECOND_RAM_BASE = "0x81100000"
ANDROID_BOOTIMG_TAGS_RAM_BASE = "0x80200100"

inherit kernel_android

# kernel.bbclass sets S = "${STAGING_KERNEL_DIR}", and do_symlink_kernsrc only
# moves the unpacked tree there when the recipe points S somewhere else.
S = "${UNPACKDIR}/${BP}"

SRC_URI = "git://github.com/shr-distribution/linux.git;branch=mako/3.4/halium-9.0;protocol=https"

do_configure:prepend() {
    cp -v -f ${S}/arch/arm/configs/lineageos_mako_defconfig ${WORKDIR}/defconfig
}

# Commits on top of the branch's base: renameat2 and clock_gettime64/clock_getres_time64
# (halium-kernel-3.4.inc's two patches, as commits), and
# "pty: open a ptmx outside devpts on the devpts beside it": Waydroid bind-mounts the container's
# /dev/ptmx from outside its devpts, and on kernels before 4.7 every pty opened there landed in the
# host's devpts instead.
# "mm: shmem: memfd_create() and file sealing, with F_SEAL_FUTURE_WRITE", which Android 17's hwui
# and libcutils use for bitmaps and shared memory.
# "rtnetlink: skip attributes the kernel does not know" and "ipv4, ipv6: report address flags in
# IFA_FLAGS": Android's network stack sends IFA_FLAGS when it sets an address and ignores address
# messages without it, so Waydroid's Android had no IPv4 address and no route.
SRCREV = "93d9d2166acd4d8f936d83269392fa3fd98946b0"
KERNEL_HAS_RENAMEAT2 = "1"

LINUX_VERSION = "3.4.113"
PV = "${LINUX_VERSION}+git"
# for bumping PR bump MACHINE_KERNEL_PR in the machine config
inherit machine_kernel_pr

do_install:append() {
    # make headers_install leaves kbuild's ..install.cmd bookkeeping behind, and
    # linux.inc ships everything under ${exec_prefix}/src/linux* as kernel-headers.
    # Those files record absolute command lines, which wrynose rejects as
    # "contains reference to TMPDIR [buildpaths]".
    find ${D}${exec_prefix}/src -name '..install.cmd' -delete 2>/dev/null || true
}
