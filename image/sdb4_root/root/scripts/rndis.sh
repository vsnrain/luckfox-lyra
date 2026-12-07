#!/bin/bash
set -e

G=/sys/kernel/config/usb_gadget/rockchip
F=$G/functions/rndis.usb0
C=$G/configs/b.1
UDC=$(ls /sys/class/udc | head -n1)

modprobe libcomposite
modprobe usb_f_rndis

mountpoint -q /sys/kernel/config || \
    mount -t configfs none /sys/kernel/config

# Wait for ADB service to create the gadget/configuration
for i in $(seq 1 50); do
    if [ -d "$C" ] && [ -e "$C/ffs.adb" ]; then
        break
    fi
    sleep 0.1
done

if [ ! -d "$C" ]; then
    echo "ADB gadget configuration does not exist"
    exit 1
fi

mkdir -p "$F"

echo 02:12:34:56:78:9a > "$F/dev_addr"
echo 02:12:34:56:78:9b > "$F/host_addr"

if [ ! -e "$C/rndis.usb0" ]; then
    ln -s "$F" "$C/rndis.usb0"
fi

# Bind complete ADB + RNDIS gadget
echo "$UDC" > "$G/UDC"

# Configure USB network
ip link set usb0 up
ip addr flush dev usb0
ip addr add 192.168.7.1/24 dev usb0

echo "" > /sys/kernel/config/usb_gadget/rockchip/UDC
echo "ff740000.usb" > /sys/kernel/config/usb_gadget/rockchip/UDC

echo "USB network ready: 192.168.7.1/24"
echo "ADB + RNDIS bound to $UDC"

