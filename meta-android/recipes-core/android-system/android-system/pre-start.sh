#!/bin/sh

if [ -e /android/init ]; then
	# --- writable tmpfs overlay on the container root (opt-in via marker) ------
	# A GSI is loop-mounted read-only, so a device whose vendor needs root-level
	# paths the stock GSI lacks (MediaTek /protect_f, /protect_s) had to bake
	# symlinks into the GSI image. Instead give the root a tmpfs overlay: the GSI
	# stays pristine (writes go to RAM, dropped each boot) and the links are made
	# below. lowerdir is a private bind of the bare rootfs, distinct from the
	# overlay mountpoint. Done before the sub-mounts are bound in.
	if [ -e /var/lib/lxc/android/.writable-root-overlay ] && ! mountpoint -q /run/aroot/lower; then
		mkdir -p /run/aroot/lower /run/aroot/upper /run/aroot/work
		mount --bind "$LXC_ROOTFS_PATH" /run/aroot/lower &&
		mount -t overlay android-root -o lowerdir=/run/aroot/lower,upperdir=/run/aroot/upper,workdir=/run/aroot/work "$LXC_ROOTFS_PATH" &&
		echo "pre-start: writable tmpfs overlay on container root" ||
		echo "pre-start: WARNING root overlay failed; continuing read-only"
	fi
	echo "System-as-root, only bind-mounting sub-mounts of /android/"
	cat /proc/self/mounts | while read line; do
		set -- $line
		# Skip any unwanted entry
		echo $2 | egrep -q "^/android/" || continue
		desired_mount=${2/\/android/}
		mount --bind $2 $LXC_ROOTFS_PATH/$desired_mount
	done

	# MediaTek factory partitions the stock GSI has no directory for. mount-android.sh
	# has mounted them under /mnt/vendor; link them at the root (into the overlay upper).
	if mountpoint -q /run/aroot/lower 2>/dev/null; then
		for p in protect_f protect_s; do
			if mountpoint -q "/mnt/vendor/$p" 2>/dev/null; then
				rm -rf "$LXC_ROOTFS_PATH/$p" 2>/dev/null
				ln -s "/mnt/vendor/$p" "$LXC_ROOTFS_PATH/$p" && echo "pre-start: linked /$p -> /mnt/vendor/$p"
			fi
		done
	fi

	rm -rf /dev/__properties__
	mkdir -p /dev/__properties__

	# The container config binds /dev/socket in from the host, so the host
	# directory has to exist before LXC sets the mounts up - otherwise the
	# container's init has nowhere to put property_service and the other
	# sockets, and nothing on the host can reach them. Droidian does the same
	# in its Halium 9+ branch; ours only did it on the legacy path, so on a
	# system-as-root image it was never created and we relied on a vendor HAL
	# happening to make it first.
	mkdir -p /dev/socket
	if [ -e /dev/disk/by-partlabel/persist ]; then
		mkdir -p /mnt/vendor/persist && mount /dev/disk/by-partlabel/persist /mnt/vendor/persist
	fi
else
	for mountpoint in /android/*; do
		mount_name=$(basename $mountpoint)
		desired_mount=$LXC_ROOTFS_PATH/$mount_name
	
		# Remove symlinks, for example bullhead has /vendor -> /system/vendor
		[ -L $desired_mount ] && rm $desired_mount

		[ -d $desired_mount ] || mkdir $desired_mount
		mount --bind $mountpoint $desired_mount
	done

	[ ! -e $LXC_ROOTFS_PATH/dev/null ] && mknod -m 666 $LXC_ROOTFS_PATH/dev/null c 1 3

	# Create /dev/pts if missing
	mkdir -p $LXC_ROOTFS_PATH/dev/pts

	# Pass /sockets through
	mkdir -p /dev/socket $LXC_ROOTFS_PATH/socket
	mount -n -o bind,rw /dev/socket $LXC_ROOTFS_PATH/socket

	rm $LXC_ROOTFS_PATH/sbin/adbd

	sed -i '/on early-init/a \    mkdir /dev/socket\n\    mount none /socket /dev/socket bind' $LXC_ROOTFS_PATH/init.rc

	sed -i "/mount_all /d" $LXC_ROOTFS_PATH/init.*.rc
	sed -i "/swapon_all /d" $LXC_ROOTFS_PATH/init.*.rc
	sed -i "/on nonencrypted/d" $LXC_ROOTFS_PATH/init.rc

fi

# Config snippet scripts.
#
# These used to live inside the legacy branch above, so on a system-as-root
# image - which is what every GSI is - none of them ran at all. Ubuntu Touch
# runs seven hooks here on every layout (no-adbd, no-surface-flinger,
# process-overrides and friends) and Droidian does the same; LuneOS silently ran
# zero. Device adaptations have nowhere else to hook in, so run them in both
# layouts.
#
# Hooks that rewrite init.rc can only work when the Android image is writable.
# A GSI is loop-mounted read-only unless .writable_device_image is set, so tell
# the hooks which case they are in rather than letting each one fail at sed.
if [ -e /var/lib/lxc/android/.writable-root-overlay ]; then
    # The root overlay exists only to carry the vendor's root symlinks above.
    # Leave init.rc behaviour as on a read-only GSI (the GSI image is untouched),
    # so the init.rc-patching hooks still skip and Android remounts / ro itself.
    LXC_ROOTFS_WRITABLE=0
elif [ -w "$LXC_ROOTFS_PATH/init.rc" ]; then
    LXC_ROOTFS_WRITABLE=1
else
    LXC_ROOTFS_WRITABLE=0
    echo "Android rootfs is read-only; hooks that patch init.rc will skip"
fi
export LXC_ROOTFS_WRITABLE LXC_ROOTFS_PATH

run-parts /var/lib/lxc/android/pre-start.d || true