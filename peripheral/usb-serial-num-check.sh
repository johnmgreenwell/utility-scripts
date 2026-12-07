#!/bin/bash
# Check serial number of attached USB serial device
# Usage: usb-serial-num-check.sh [SERIAL_DEVICE]

SERIAL_DEVICE=${1:-"/dev/ttyACM0"}

command -v udevadm >/dev/null 2>&1 || { echo "Command 'udevadm' not found."; exit 1; }

usage() {
  echo "Usage: $0 [SERIAL_DEVICE]"
  echo "Example: $0 /dev/ttyACM0"
  echo "If no device is specified, /dev/ttyACM0 is checked as a default."
}

if [ ! -e "$SERIAL_DEVICE" ]; then
  echo "Error: Device '$SERIAL_DEVICE' does not exist." >&2
  usage >&2
  exit 2
fi

if [ ! -c "$SERIAL_DEVICE" ]; then
  echo "Error: '$SERIAL_DEVICE' is not a character device." >&2
  exit 3
fi

if [ ! -r "$SERIAL_DEVICE" ]; then
  echo "Error encountered attempting to read '$SERIAL_DEVICE'." >&2
  exit 4
fi

SERIAL_NUMBER=$(udevadm info --query=property --name="$SERIAL_DEVICE" 2>/dev/null \
  | awk -F= '$1 == "ID_SERIAL_SHORT" { print $2; exit }')

if [ -z "$SERIAL_NUMBER" ]; then
  echo "Error: No serial number found for device '$SERIAL_DEVICE'." >&2
  exit 5
fi

echo "$SERIAL_NUMBER"
exit 0

# EOF
