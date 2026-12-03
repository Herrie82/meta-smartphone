FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

# Adreno 418 (MSM8992). Adds a chip id only; nothing changes for other GPUs.
SRC_URI += "file://0001-freedreno-add-Adreno-418.patch"
