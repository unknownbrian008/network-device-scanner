#!/bin/bash
#
# Network Device Scanner (LAN Discovery + OS Detection)
# Safe, legal, and only scans your own local network.
#
# Requirements:
#   sudo apt install nmap
#
# Usage:
#   ./network-device-scanner.sh
#

set -e

echo "----------------------------------------------------"
echo " Network Device Scanner (LAN + OS Detection)"
echo "----------------------------------------------------"
echo

# -------------------------
# Check for nmap
# -------------------------
if ! command -v nmap >/dev/null 2>&1; then
    echo "Error: nmap is not installed."
    echo "Install it with: sudo apt install nmap"
    exit 1
fi

# -------------------------
# Detect default network interface
# -------------------------
echo "[+] Detecting active network interface..."

IFACE=$(ip route | grep default | awk '{print $5}')

if [[ -z "$IFACE" ]]; then
    echo "Error: Could not detect default network interface."
    exit 1
fi

echo "    Interface: $IFACE"

# -------------------------
# Get local subnet (CIDR)
# -------------------------
IP_CIDR=$(ip -o -f inet addr show "$IFACE" | awk '{print $4}')

if [[ -z "$IP_CIDR" ]]; then
    echo "Error: Could not detect local IP/subnet."
    exit 1
fi

echo "    Local Network: $IP_CIDR"
echo

# -------------------------
# Start scan
# -------------------------
echo "[+] Starting network scan..."
echo "    This may take 20–40 seconds."
echo "    OS detection requires root privileges."
echo

sudo nmap -sn "$IP_CIDR" > /tmp/ping-scan.txt

echo "[+] Devices detected. Running OS detection..."
sudo nmap -O -sV -T4 "$IP_CIDR" -oN scan_results.txt

echo
echo "----------------------------------------------------"
echo " Scan Complete — Devices Found"
echo "----------------------------------------------------"
echo

grep -E "Nmap scan report for|MAC Address|OS details|OS guesses" -A2 scan_results.txt

echo
echo "----------------------------------------------------"
echo " Full results saved to: scan_results.txt"
echo "----------------------------------------------------"
echo " Done."
