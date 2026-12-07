#!/bin/sh

G=/sys/kernel/config/usb_gadget/rockchip
F=$G/functions/ffs.adb
C=$G/configs/b.1
FFS=/dev/usb-ffs/adb

# USB gadget configfs
modprobe libcomposite

# Gadget
mkdir -p "$G"
echo 0x2207 > "$G/idVendor"
echo 0x0006 > "$G/idProduct"
echo 0x0200 > "$G/bcdUSB"

mkdir -p "$G/strings/0x409"
echo rockchip > "$G/strings/0x409/manufacturer"
echo rk3xxx > "$G/strings/0x409/product"
echo 0123456789ABCDEF > "$G/strings/0x409/serialnumber"

# FunctionFS
mkdir -p "$F"
mkdir -p "$FFS"
mountpoint -q "$FFS" || mount -t functionfs adb "$FFS"

# adbd must initialize FunctionFS before binding the gadget
adbd &
sleep 1

# Configuration
mkdir -p "$C/strings/0x409"
echo adb > "$C/strings/0x409/configuration"
ln -sf "$F" "$C/ffs.adb"

# Bind UDC
UDC=$(ls /sys/class/udc | head -n1)
echo "$UDC" > "$G/UDC"

