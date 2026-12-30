#!/bin/bash
# Install openssh clinet and server and allow it through the firewall
# Usage: ssh-init.sh <PORT_NUM>

PORT_NUM="${1:-22}"

usage() {
  echo "Usage: $0 <PORT_NUM>"
  echo "Example: sudo $0 22"
}

[ $(id -u) -ne 0 ] && { echo "This script requires admin privileges."; usage; exit 1; }

if which ssh >/dev/null 2>&1; then
  echo "OpenSSH is already installed."
else
  echo "Installing OpenSSH."
  apt update || { echo "Package manager failed to update. Exiting..."; exit 2; }
  apt install openssh-client -y && apt install openssh-server -y || { echo "Package manager failed to install openssh. Exiting..."; exit 3; }
fi

echo "Setting SSH firewall port allowance to $PORT_NUM..."
ufw delete allow 22/tcp
ufw allow $PORT_NUM/tcp
systemctl restart ssh

echo "Operation complete."

exit 0

# EOF
