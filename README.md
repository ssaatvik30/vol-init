
# vol-init: Volume Initialization Script

`vol-init` is a powerful Bash script designed to automate the setup of **Logical Volume Manager (LVM)** and **software RAID** configurations on Linux systems. It simplifies the process of creating, formatting, and mounting various types of storage volumes, from simple linear volumes to complex RAID arrays.

---

##  Warning

**This script is destructive and will erase all data on the specified disks.** The disks you provide as arguments will be partitioned and formatted. Please double-check your disk names (`sdb`, `sdc`, etc.) before execution. Use this script with extreme caution and at your own risk.

---

## Features

-   **LVM Support**:
    -   Linear (standard) Logical Volumes (`-l`)
    -   Striped Logical Volumes (`-ls`)
    -   Mirrored Logical Volumes (`-lm`)
-   **RAID Support (via `mdadm`)**:
    -   RAID 0 (Striping) (`-r0`)
    -   RAID 1 (Mirroring) (`-r1`)
    -   RAID 5 (Striping with Distributed Parity) (`-r5`)
    -   RAID 6 (Striping with Double Distributed Parity) (`-r6`)
    -   RAID 10 (A Stripe of Mirrors) (`-r10`)
-   **Automatic Setup**:
    -   Automatically creates filesystems (e.g., `ext4`, `xfs`).
    -   Automatically creates the mount point directory if it doesn't exist.
    -   Mounts the final volume.

---

## Prerequisites

Before using `vol-init`, ensure the following are installed and configured on your system:

1.  **Root Privileges**: The script must be run as `root` or with `sudo`.
2.  **`mdadm`**: The toolset for managing software RAID.
    ```bash
    # For Debian/Ubuntu
    sudo apt-get update && sudo apt-get install mdadm

    # For CentOS/RHEL/Fedora
    sudo yum install mdadm
    ```
3.  **`lvm2`**: The toolset for the Logical Volume Manager.
    ```bash
    # For Debian/Ubuntu
    sudo apt-get update && sudo apt-get install lvm2

    # For CentOS/RHEL/Fedora
    sudo yum install lvm2
    ```

---

## Installation

1.  Clone the repository or download the `vol-init` script.
	```
	git clone https://github.com/ssaatvik30/volume-initializer.git
	cd vol-init 
	```
2.  Make the script executable:
    ```bash
    chmod +x vol-init
    ```

---

## Usage

The script follows two main syntaxes, one for LVM and one for RAID.

### LVM Syntax

For LVM options, you must specify a size for the logical volume.

```bash
sudo ./vol-init [option] [SIZE] [FILESYSTEM] [MOUNT_POINT] [disk1] [disk2] ...
```

-   `[lvm_option]`: The type of LVM setup.
    -   `-l`: Standard linear volume.
    -   `-ls`: Striped volume for increased performance.
    -   `-lm`: Mirrored volume for redundancy.
-   `[SIZE]`: The size of the logical volume (e.g., `10G`, `500M`).
-   `[FILESYSTEM]`: The filesystem to format the volume with (e.g., `ext4`, `xfs`).
-   `[MOUNT_POINT]`: The directory where the volume will be mounted (e.g., `/mnt/data`).
-   `[diskN]`: The short names of the physical disks to use (e.g., `sdb`, `sdc`).

### RAID Syntax

For RAID options, the size is determined by the array level and the disks used.

```bash
sudo ./vol-init <raid_option> <FILESYSTEM> <MOUNT_POINT> <disk1> [disk2] ...
```

-   `[raid_option]`: The RAID level to create.
    -   `-r0`, `-r1`, `-r5`, `-r6`, `-r10`
-   `[FILESYSTEM]`: The filesystem to format the array with (e.g., `ext4`, `xfs`).
-   `[MOUNT_POINT]`: The directory where the array will be mounted (e.g., `/mnt/raid`).
-   `[diskN]`: The short names of the physical disks to use (e.g., `sdb`, `sdc`).

---

## Examples

### Example 1: Create a Striped LVM Volume

Create a 50 GiB striped logical volume using `sdb` and `sdc`, format it with `ext4`, and mount it at `/mnt/striped_vol`.

```bash
sudo ./vol-init -ls 50G ext4 /mnt/striped_vol sdb sdc
```

### Example 2: Create a RAID 5 Array

Create a RAID 5 array using three disks (`sdb`, `sdc`, `sdd`), format it with `xfs`, and mount it at `/srv/storage`.

```bash
sudo ./vol-init -r5 xfs /srv/storage sdb sdc sdd
```

### Example 3: Create a RAID 1 (Mirror) Array

Create a RAID 1 mirror using two disks (`sde`, `sdf`) for redundancy, format it with `ext4`, and mount it at `/mnt/mirror`.

```bash
sudo ./vol-init -r1 ext4 /mnt/mirror sde sdf
```