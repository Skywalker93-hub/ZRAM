#! /bin/bash
# This script is used to install zram on a Linux system.

set -e

# Check if the script is run as a root

if [[ $(id -u) -ne 0 ]]; then
    echo "Please run the script as a root user to continue."
    exit 1
fi

# Check if ZRAM module is already installed in the current kernel. If it isn't installed, the script will continue to install the module.  

if ! lsmod | grep -q "^zram"; then
    apt update && apt install -y linux-modules-extra-$(uname -r) 
    modprobe zram
fi

# Install Zram-tools

if ! dpkg -l | grep -q "^zram-tools"; then
    apt update && apt install -y zram-tools  
fi
 
# Configure ZRAM configuration file 

tee /etc/default/zramswap > /dev/null <<EOL
ALGO=lz4
PERCENT=50 
PRIORITY=100
EOL

# Enable and start the zram-swap service

systemctl restart zramswap.service 
systemctl enable zramswap.service

echo "------ STATUS ------"
zramctl
swapon --show