#!/bin/bash

# Wake-on-LAN using etherwake
MAC_ADDRESS="${1:?usage: WAKE.sh <mac-address>}"

# Run the etherwake command with sudo
sudo etherwake -b $MAC_ADDRESS

# Print that the script ran
echo "Wake-on-LAN script ran to wake device with MAC address $MAC_ADDRESS"
