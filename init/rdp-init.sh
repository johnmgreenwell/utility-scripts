#!/bin/bash
# Install and setup xrdp
# Usage: rdp-init.sh [PORT_NUM]

PORT_NUM="${1:-3389}"

usage() {
  echo "Usage: $0 [PORT_NUM]"
  echo "Example: sudo $0 3389"
}

[ $(id -u) -ne 0 ] && { echo "This script requires admin privileges."; usage; exit 1; }
[[ "$PORT_NUM" =~ ^[0-9]+$ ]] || { echo "Invalid port number format."; usage; exit 2; }

if which xrdp >/dev/null 2>&1; then
  echo "XRDP is already installed."
else
  echo "Installing XRDP."
  apt update || { echo "Failed package manager update. Exiting..."; exit 3; }
  apt install xrdp -y || { echo "Failed to install xrdp."; exit 4; }
  echo "gnome-session" > ~/.xsession
  adduser xrdp ssl-cert
  systemctl enable xrdp
  systemctl start xrdp
fi

if which xrdp >/dev/null 2>&2; then
  echo "Setting RDP firewall port allowance to $PORT_NUM..."
  ufw allow $PORT_NUM
  systemctl restart ssh
else
  echo "Failed to install xrdp."; exit 5
fi

exit 0

# EOF
