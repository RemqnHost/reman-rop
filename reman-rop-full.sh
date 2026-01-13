#!/bin/bash
# =====================================================
#  ROP REMAN STORE - FULL AUTO WINDOWS INSTALLER
#  Version : 2.0 FULL
#  Author  : Reman Store
# =====================================================

set -e

clear
echo "=============================================="
echo "     ROP REMAN STORE - FULL AUTO INSTALLER"
echo "=============================================="
echo "  Windows Auto Install + Internet Auto Fix"
echo "----------------------------------------------"
echo ""

# ===== ROOT CHECK =====
if [ "$EUID" -ne 0 ]; then
  echo "[ERROR] Jalankan sebagai root"
  exit 1
fi

# ===== OS CHECK =====
if ! grep -qi ubuntu /etc/os-release; then
  echo "[ERROR] OS harus Ubuntu 20.04 / 22.04"
  exit 1
fi

# ===== INTERNET CHECK =====
echo "[*] Cek koneksi internet..."
if ! ping -c 2 8.8.8.8 >/dev/null 2>&1; then
  echo "[ERROR] VPS tidak ada internet"
  exit 1
fi
echo "[OK] Internet aktif"

# ===== RAM & DISK CHECK =====
RAM=$(free -m | awk '/Mem:/ {print $2}')
DISK=$(df / | awk 'NR==2 {print $4}')

if [ "$RAM" -lt 3500 ]; then
  echo "[ERROR] RAM kurang (minimal 4GB)"
  exit 1
fi

if [ "$DISK" -lt 50000000 ]; then
  echo "[ERROR] Disk kurang (minimal 50GB)"
  exit 1
fi

# ===== DEPENDENCIES =====
echo "[*] Install dependencies..."
apt update -y >/dev/null
apt install -y curl wget sudo screen net-tools >/dev/null

# ===== MENU =====
menu() {
echo ""
echo "========== MENU REMAN STORE =========="
echo "1) Install Windows (FULL AUTO)"
echo "2) Reset / Hapus Windows"
echo "3) Cek Log Installer"
echo "x) Exit"
echo "====================================="
read -p "Pilih menu: " pilih
}

install_windows() {
  clear
  echo "========== INSTALL WINDOWS =========="
  echo "Pilih versi Windows:"
  echo "------------------------------------"
  echo "win10    | Windows 10 Pro (STABIL)"
  echo "ltsc10   | Windows 10 LTSC (RINGAN)"
  echo "win11    | Windows 11 Pro (RAM >= 6GB)"
  echo "2022     | Windows Server 2022"
  echo "------------------------------------"
  read -p "Masukkan kode: " WIN

  read -p "Username Windows : " WUSER
  read -s -p "Password Windows : " WPASS
  echo ""

  echo "[*] Download core installer..."
  curl -fsSL https://raw.githubusercontent.com/azimstech/rop/main/rop.sh -o /tmp/rop-core.sh

  if [ ! -f /tmp/rop-core.sh ]; then
    echo "[ERROR] Gagal download installer utama"
    exit 1
  fi

  chmod +x /tmp/rop-core.sh

  export ROP_WIN="$WIN"
  export ROP_USER="$WUSER"
  export ROP_PASS="$WPASS"

  echo "[*] Memulai instalasi Windows..."
  sleep 2

  bash /tmp/rop-core.sh | tee /opt/rop-install.log

  echo ""
  echo "[OK] Instalasi selesai"
  echo "RDP : IP_VPS:3389"
  echo "User: $WUSER"
  echo "Pass: (sesuai input)"
}

reset_windows() {
  clear
  echo "[PERINGATAN] VPS akan di-reset!"
  read -p "Ketik YES untuk lanjut: " yn
  if [ "$yn" == "YES" ]; then
    rm -rf /opt/rop*
    rm -f /tmp/rop-core.sh
    reboot
  else
    echo "Dibatalkan"
  fi
}

cek_log() {
  clear
  if [ -f /opt/rop-install.log ]; then
    tail -f /opt/rop-install.log
  else
    echo "Belum ada log"
  fi
}

while true; do
  menu
  case $pilih in
    1) install_windows ;;
    2) reset_windows ;;
    3) cek_log ;;
    x) exit ;;
    *) echo "Pilihan tidak valid"; sleep 1 ;;
  esac
done
