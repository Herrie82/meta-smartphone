DESCRIPTION = "Mainline kernel for the Lumia 950 (talkman): the Android4Lumia950 fork with the patches of this port"
LIC_FILES_CHKSUM = "file://COPYING;md5=6bc538ed5bd9a7fc9398086aedcd7e46"
SECTION = "kernel"

inherit kernel
require recipes-kernel/linux/linux-yocto.inc

# Mark archs/machines that this kernel supports
COMPATIBLE_MACHINE = "talkman"

LINUX_VERSION ?= "7.3-rc2"
LINUX_VERSION_EXTENSION = "-luneos"
LINUX_KMETA_BRANCH = "yocto-6.18"
KMETA = "kernel-meta"

# Android4Lumia950/linux master: 7.3-rc2 with the Lumia 950/950 XL support
# (UC120, PMI8994 charger and fuel gauge, display, sound).
SRCREV_machine = "eb871dc826f40143a644e782148adae3fb08f331"
SRCREV_meta = "03eefba5e2b51af531fee31cf9705613a45d3688"
SRCREV_FORMAT = "machine"

SRC_URI = " \
    git://github.com/Android4Lumia950/linux.git;branch=master;protocol=https;name=machine \
    git://git.yoctoproject.org/yocto-kernel-cache;type=kmeta;name=meta;branch=${LINUX_KMETA_BRANCH};destsuffix=${KMETA} \
    file://defconfig \
"

# MSM8992 support ported from the Nexus 5X (bullhead) and OnePlus 2 mainline
# projects, see each patch for its author.
SRC_URI += " \
    file://0001-thermal-drivers-qcom-tsens-add-MSM8992.patch \
    file://0002-clk-qcom-add-MSM8992-CPU-cluster-clocks.patch \
    file://0003-soc-qcom-add-MSM8992-CPR-open-loop-voltages.patch \
    file://0004-clk-qcom-gcc-msm8994-PCIe0-pipe-clock-from-the-PHY.patch \
    file://0005-clk-qcom-gcc-msm8994-PCIe-PHY-pipe-resets.patch \
    file://0006-clk-qcom-gcc-msm8994-give-the-PCIe-aux-RCGs-a-parent.patch \
    file://0007-clk-qcom-gcc-msm8994-do-not-wait-for-the-PCIe-aux-br.patch \
    file://0008-phy-qcom-add-the-MSM8994-MSM8992-PCIe-PHY-20nm-QMP.patch \
    file://0009-PCI-qcom-add-MSM8994-MSM8992.patch \
    file://0010-bluetooth-hci_qca-pulse-BT_EN-low-50ms-on-ROME-power.patch \
    file://0011-bt-hci-qca-version-at-init-baud.patch \
    file://0012-remoteproc-pas-scm-ce1-clk.patch \
    file://0013-iio-imu-add-InvenSense-ICM-20648.patch \
    file://0014-power-supply-qcom-smbchg-DC-input.patch \
    file://0015-remoteproc-qcom_q6v5_mss-add-MSM8994.patch \
    file://0016-net-ipa2-lite-add-the-driver-with-IPA-v2.0-MSM8992-M.patch \
    file://0017-net-ipa2-lite-install-the-modem-s-uplink-filter-rule.patch \
    file://0018-talkman-device-tree-nodes-and-driver-fixes.patch \
    file://0019-usb-dwc3-qcom-legacy-set-up-the-MSM8994-MSM8992-HS-P.patch \
    file://0020-arm64-dts-qcom-msm8994-add-the-TCSR-syscon.patch \
    file://0021-arm64-dts-qcom-msm8992-talkman-let-the-kernel-set-up.patch \
    file://0022-net-ipa2-lite-IPv6-catch-all-filter-rule-on-the-WAN-route.patch \
    file://0023-iommu-qcom-msm8994-gpu-no-tbu-clock-before-gx.patch \
    file://0024-Input-add-Qualcomm-SPMI-haptics-driver.patch \
    file://0025-Input-qcom-spmi-haptics-PMI8994-ERM-actuators-and-vm.patch \
    file://0026-dt-bindings-input-Qualcomm-PMI8998-PMI8994-haptics.patch \
    file://0027-arm64-dts-qcom-pmi8994-add-the-haptics-block.patch \
    file://0028-arm64-dts-qcom-msm8992-talkman-enable-the-vibration-.patch \
    file://0029-ASoC-codecs-wcd9330-earpiece-DMIC-capture-and-TomTom.patch \
    file://0030-ASoC-qcom-msm8994-SLIMBUS_0_TX-capture-and-a-mono-ea.patch \
    file://0031-arm64-dts-qcom-msm8992-talkman-SLIMbus-WCD9330-codec.patch \
"

KBUILD_DEFCONFIG = ""
KCONFIG_MODE = "alldefconfig"

PV = "${LINUX_VERSION}+git"
# for bumping PR bump MACHINE_KERNEL_PR in the machine config
inherit machine_kernel_pr
