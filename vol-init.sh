#!/bin/bash

OPTION=$1
if [[ "$OPTION" == -r* ]]; 
then
	FS=$2
	MOUNT=$3
	shift 3
else
	SIZE=$2
	FS=$3
	MOUNT=$4
	shift 4
fi

full_disk_path=()
for short_disk in "$@"; 
do
	full_disk_path+=("/dev/$short_disk")
done

main() {
	options "$@"
}

usage() {
	echo "vol-init requires a valid option, arguments
              Usage -l: for lvm
	      	    -ls: for striped lvm
		    -lm: for mirrored lvm
		    -r0: for RAID 0
                    -r1: for RAID 1
		    -r5: for RAID 5
		    -r6: for RAID 6
		    -r10: for RAID 10
              Or check man page for vol-init."
}

options() {
	case $OPTION in
		-l) lvm "$@" ;;
		-ls) lvm_striped "$@" ;;
		-lm) lvm_mirrored "$@" ;;
        -r0) raid_0 "$@" ;;
		-r1) raid_1 "$@" ;;
		-r5) raid_5 "$@" ;;
		-r6) raid_6 "$@" ;;
		-r10) raid_10 "$@" ;;
                *) usage "$@" ;;
	esac
}

setup_mount() {
	local disk=$1
	mkfs.$FS "$disk" > /dev/null 2>&1 || mkfs.$FS -f "$disk"
	if [ -n "$MOUNT" ];
	then
		mount "$disk" $MOUNT
		if [ $? -ne 0 ];
		then	
			mkdir -p $MOUNT
			mount "$disk" $MOUNT
		fi
	fi

}
lvm() {
	pvcreate "${full_disk_path[@]}"
	vgcreate my_vg "${full_disk_path[@]}"
	lvcreate -L $SIZE -n my_lv my_vg
	setup_mount "/dev/my_vg/my_lv"
}

lvm_striped() {
	pvcreate "${full_disk_path[@]}"
	vgcreate my_vg "${full_disk_path[@]}"
	lvcreate -i ${#full_disk_path[@]} -I 64 -L $SIZE -n my_lv my_vg
	setup_mount "/dev/my_vg/my_lv"
}

lvm_mirrored() {
	local mirror_count=$(( ${#full_disk_path[@]} - 1 ))
	pvcreate "${full_disk_path[@]}"
	vgcreate my_vg "${full_disk_path[@]}"
	lvcreate  -L $SIZE -m"$mirror_count" -n my_lv my_vg
	setup_mount "/dev/my_vg/my_lv"
}

raid_0() {
	mdadm --create /dev/md0 --level=0 --raid-devices=${#full_disk_path[@]} "${full_disk_path[@]}"
	setup_mount "/dev/md0"
}

raid_1() {
	mdadm --create /dev/md0 --level=1 --raid-devices=${#full_disk_path[@]} "${full_disk_path[@]}"
	setup_mount "/dev/md0"
}

raid_5() {
	mdadm --create /dev/md0 --level=5 --raid-devices=${#full_disk_path[@]} "${full_disk_path[@]}"
	setup_mount "/dev/md0"
}

raid_6() {
	mdadm --create /dev/md0 --level=6 --raid-devices=${#full_disk_path[@]} "${full_disk_path[@]}"
	setup_mount "/dev/md0"
}

raid_10() {
	mdadm --create /dev/md0 --level=10 --raid-devices=${#full_disk_path[@]} "${full_disk_path[@]}"
	setup_mount "/dev/md0"
}

main "$@"

