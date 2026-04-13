#!/bin/bash

echo "===== SETUP SCRIPT START ====="
echo "Select mode:"
echo "1) Phone (Termux)"
echo "2) VPS"
read -p "Enter choice (1 or 2): " MODE

# =========================
# PHONE SETUP
# =========================
if [ "$MODE" == "1" ]; then
    echo "===== PHONE SETUP START ====="

    echo "[1] Updating packages..."
    pkg update -y && pkg upgrade -y

    echo "[2] Installing required packages..."
    pkg install -y openssh autossh termux-api

    echo "[3] Setting password for SSH"
    echo ">>> Enter a password (IMPORTANT)"
    passwd

    echo "[4] Starting SSH server..."
    pkill sshd 2>/dev/null
    sshd

    echo "[5] Checking SSH..."
    ss -tulpn | grep 8022 || echo "⚠️ SSH NOT RUNNING"

    echo "[6] Getting username..."
    USERNAME=$(whoami)
    echo ">>> Your username is: $USERNAME"

    echo ""
    echo "===== MANUAL STEP REQUIRED ====="
    echo "Run this to generate SSH key:"
    echo "ssh-keygen -t ed25519"
    echo ""
    echo "Then copy key to VPS:"
    echo "ssh-copy-id root@YOUR_VPS_IP"
    echo ""

    echo "[7] Creating boot script..."

    mkdir -p ~/.termux/boot

    cat << 'EOF' > ~/.termux/boot/start.sh
#!/data/data/com.termux/files/usr/bin/bash

termux-wake-lock

# UPDATE THESE VALUES
VPS_IP="YOUR_VPS_IP"
USER="root"

# Start SSH
sshd

# Start reverse tunnel
autossh -M 0 -N \
-R 0.0.0.0:9000:localhost:8000 \
-R 0.0.0.0:8022:localhost:8022 \
$USER@$VPS_IP
EOF

    chmod +x ~/.termux/boot/start.sh

    echo ""
    echo "===== IMPORTANT EDIT ====="
    echo "Edit this file and update VPS IP:"
    echo "nano ~/.termux/boot/start.sh"
    echo ""

    echo "[8] Done ✅"
    echo "Now manually run tunnel once:"
    echo "autossh -M 0 -N -R 0.0.0.0:9000:localhost:8000 -R 0.0.0.0:8022:localhost:8022 root@YOUR_VPS_IP"

fi

# =========================
# VPS SETUP
# =========================
if [ "$MODE" == "2" ]; then
    echo "===== VPS SETUP START ====="

    echo "[1] Updating system..."
    sudo apt update -y && sudo apt upgrade -y

    echo "[2] Installing required tools..."
    sudo apt install -y openssh-server ufw

    echo "[3] Configuring SSH..."

    sudo sed -i 's/#GatewayPorts no/GatewayPorts yes/g' /etc/ssh/sshd_config
    sudo sed -i 's/GatewayPorts no/GatewayPorts yes/g' /etc/ssh/sshd_config

    sudo sed -i 's/#AllowTcpForwarding yes/AllowTcpForwarding yes/g' /etc/ssh/sshd_config

    echo "[4] Restarting SSH..."
    sudo systemctl restart ssh

    echo "[5] Opening firewall ports..."
    sudo ufw allow 9000
    sudo ufw allow 8022
    sudo ufw reload

    echo "[6] Checking ports..."
    sudo ss -tulpn | grep ssh

    echo ""
    echo "===== READY ✅ ====="
    echo "After phone connects, test:"
    echo ""
    echo "Web:"
    echo "http://YOUR_VPS_IP:9000"
    echo ""
    echo "SSH:"
    echo "ssh PHONE_USER@YOUR_VPS_IP -p 8022"
    echo ""

fi

echo "===== SETUP COMPLETE ====="
