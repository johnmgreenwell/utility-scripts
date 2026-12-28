#!/bin/bash
# Install samba server and prepare its configuration and auto-start
# to a directory called 'shared/' in MOUNT_DIRECTORY
# Usage: ./samba-init.sh [USERNAME] [MOUNT_DIRECTORY] <DEVICE_FILE>

USER="${1:-pi}"
MOUNT="${2:-/mnt/hdd1}"
DEVICE="$3"

usage() {
  echo "Usage: $0 [USERNAME] [MOUNT_DIRECTORY] <DEVICE_FILE>"
  echo "Example: sudo $0 username /mnt/hdd /dev/sda1"
}

[ $(id -u) -ne 0 ] && { echo "This script requires admin privileges."; usage; exit 1; }

if which samba >/dev/null 2>&1; then
  echo "Samba is already installed."
  exit 0
else
  echo "Installing samba."
  apt install samba -y || { echo "Package manager failed to install samba."; exit 2; }
fi

mkdir -p "$MOUNT/shared"
echo "Updating smb.conf file with custom settings..."
read -r -d '' SETUP << EOM
# Place custom server details here
# https://ubuntu.com/tutorials/install-and-configure-samba#3-setting-up-samba
EOM
echo "$SETUP" | tee -a /etc/samba/smb.conf > /dev/null

if [ -n "$DEVICE" ]; then
  echo "Adding auto-mount on start..."
  if [ ! -f /etc/rc.local ]; then
    echo "#!/bin/bash" | tee /etc/rc.local > /dev/null
    chmod +x /etc/rc.local
  fi
  echo "sudo mount \"$DEVICE\" \"$MOUNT\"" | tee -a /etc/rc.local > /dev/null
  mount "$DEVICE" "$MOUNT"
fi

# Setup user/password to access the samba share and start it
smbpasswd -a "$USER"
systemctl restart smbd.service nmbd.service

echo "Setting firewall port allowance for Samba..."
ufw allow 137,138/udp
ufw allow 139,445/tcp

echo "Samba setup complete."

exit 0

# EOF
