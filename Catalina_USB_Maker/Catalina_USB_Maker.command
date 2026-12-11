#!/bin/bash
# Bootable macOS Catalina 10.15.7 USB creator. Run on a Mac.
set -u
VERSION="10.15.7"
APP="/Applications/Install macOS Catalina.app"
CIM="$APP/Contents/Resources/createinstallmedia"
MIN_BYTES=15000000000

clear
echo "macOS Catalina 10.15.7 USB Installer Maker"
echo "WARNING: The selected external USB drive will be erased."
if [ "$(uname -s)" != "Darwin" ]; then
  echo "ERROR: Run this utility on macOS, not Windows/Linux."
  read -r -p "Press Return to exit..."
  exit 1
fi
if [ "$(id -u)" -eq 0 ]; then
  echo "Run as your normal Mac user, not root."
  read -r -p "Press Return to exit..."
  exit 1
fi

if [ ! -x "$CIM" ]; then
  echo "Downloading official full Catalina $VERSION installer..."
  sudo softwareupdate --fetch-full-installer --full-installer-version "$VERSION"
  if [ $? -ne 0 ]; then
    echo "Automatic download failed. Download Catalina from Apple Support,"
    echo "put Install macOS Catalina.app in /Applications, then rerun."
    read -r -p "Press Return to exit..."
    exit 1
  fi
fi
if [ ! -x "$CIM" ]; then
  echo "ERROR: createinstallmedia not found in the Catalina installer."
  read -r -p "Press Return to exit..."
  exit 1
fi

echo
echo "External physical disks:"
diskutil list external physical
echo
echo "Mounted volumes:"
ls -1 /Volumes
echo
read -r -p "Exact USB volume name: " USBNAME
VOL="/Volumes/$USBNAME"
if [ ! -d "$VOL" ]; then
  echo "ERROR: Volume not found: $VOL"
  read -r -p "Press Return to exit..."
  exit 1
fi

INFO="$(diskutil info "$VOL" 2>/dev/null)"
WHOLE="$(printf '%s\n' "$INFO" | awk -F': *' '/Part of Whole/ {print $2; exit}')"
if [ -z "$WHOLE" ]; then
  echo "ERROR: Cannot identify the physical disk. Nothing erased."
  read -r -p "Press Return to exit..."
  exit 1
fi
DISKINFO="$(diskutil info "/dev/$WHOLE" 2>/dev/null)"
if ! printf '%s\n' "$DISKINFO" | grep -Eqi 'Device Location:.*External|Protocol:.*USB'; then
  echo "ERROR: This does not appear to be an external USB disk."
  echo "Nothing erased."
  read -r -p "Press Return to exit..."
  exit 1
fi
SIZE="$(printf '%s\n' "$DISKINFO" | awk -F'[()]' '/Disk Size/ {gsub(/,/, "", $2); split($2,a," "); print a[1]; exit}')"
if [ -z "$SIZE" ] || [ "$SIZE" -lt "$MIN_BYTES" ] 2>/dev/null; then
  echo "ERROR: Need a verified USB disk of at least 16 GB (32 GB recommended)."
  read -r -p "Press Return to exit..."
  exit 1
fi

echo
echo "USB volume: $USBNAME"
echo "Physical disk: /dev/$WHOLE"
echo "Size: $SIZE bytes"
echo "EVERYTHING ON THIS USB WILL BE ERASED."
read -r -p "Type exactly ERASE to continue: " CONFIRM
if [ "$CONFIRM" != "ERASE" ]; then
  echo "Cancelled. Nothing erased."
  read -r -p "Press Return to exit..."
  exit 0
fi

echo "Creating bootable installer. Keep the Mac connected to power."
sudo "$CIM" --volume "$VOL" --nointeraction
RESULT=$?
if [ "$RESULT" -eq 0 ]; then
  echo "SUCCESS. On the 2012 MacBook Pro, start while holding Option (Alt),"
  echo "then choose Install macOS Catalina."
else
  echo "ERROR: createinstallmedia failed (exit $RESULT)."
fi
read -r -p "Press Return to close..."
exit "$RESULT"
