#!/bin/sh
##############################################
#  SoundStream v4.8 - Installer for Enigma2
#  Usage:
#  wget -q "--no-check-certificate" https://raw.githubusercontent.com/<user>/<repo>/main/soundstream48.sh -O - | /bin/sh
##############################################

PLUGIN_NAME="SoundStream"
PLUGIN_VER="4.8"
URL="https://github.com/Ham-ahmed/SS48/raw/refs/heads/main/SoundStreamv48.tar.gz"
ARCHIVE="/tmp/SoundStreamv48.tar.gz"
PLUGIN_DIR="/usr/lib/enigma2/python/Plugins/Extensions/SoundStream"

# ---------- Colors ----------
G="\033[1;32m"; R="\033[1;31m"; Y="\033[1;33m"; C="\033[1;36m"; N="\033[0m"

line() { printf "${C}==================================================${N}\n"; }

cleanup() { rm -f "$ARCHIVE" 2>/dev/null; }
fail() {
    printf "${R}[ERROR] %s${N}\n" "$1"
    cleanup
    exit 1
}

# ---------- Receiver info ----------
get_model() {
    for f in /proc/stb/info/model /proc/stb/info/boxtype /proc/stb/info/hwmodel /proc/stb/info/gbmodel; do
        if [ -f "$f" ]; then
            m=$(cat "$f" 2>/dev/null | tr -d '\r\n')
            [ -n "$m" ] && { echo "$m"; return; }
        fi
    done
    [ -f /etc/hostname ] && { cat /etc/hostname | tr -d '\r\n'; return; }
    echo "Unknown"
}

get_image() {
    name=""; ver=""
    if [ -f /etc/image-version ]; then
        name=$(grep -i '^distro=' /etc/image-version | head -n1 | cut -d= -f2 | tr -d '\r\n')
        ver=$(grep -i '^imageversion=' /etc/image-version | head -n1 | cut -d= -f2 | tr -d '\r\n')
        [ -z "$ver" ] && ver=$(grep -i '^version=' /etc/image-version | head -n1 | cut -d= -f2 | tr -d '\r\n')
    fi
    if [ -z "$name" ] && [ -f /etc/os-release ]; then
        name=$(grep '^NAME=' /etc/os-release | head -n1 | cut -d= -f2 | tr -d '"\r\n')
        ver=$(grep '^VERSION=' /etc/os-release | head -n1 | cut -d= -f2 | tr -d '"\r\n')
    fi
    if [ -z "$name" ] && [ -f /etc/issue.net ]; then
        name=$(head -n1 /etc/issue.net | tr -d '\r\n')
    fi
    [ -z "$name" ] && name="Unknown"
    echo "$name $ver"
}

get_python() {
    if command -v python3 >/dev/null 2>&1; then
        python3 --version 2>&1
    elif command -v python >/dev/null 2>&1; then
        python --version 2>&1
    else
        echo "Not found"
    fi
}

MODEL=$(get_model)
IMAGE=$(get_image)
PYVER=$(get_python)

clear 2>/dev/null
line
printf "${Y}   %s v%s Installer${N}\n" "$PLUGIN_NAME" "$PLUGIN_VER"
line
printf "${G} Receiver Model :${N} %s\n" "$MODEL"
printf "${G} Image Name     :${N} %s\n" "$IMAGE"
printf "${G} Python Version :${N} %s\n" "$PYVER"
line

# ---------- Checks ----------
[ "$(id -u)" -ne 0 ] && fail "Please run this script as root."
command -v tar >/dev/null 2>&1 || fail "tar is not installed."

# ---------- Remove old version ----------
if [ -d "$PLUGIN_DIR" ]; then
    printf "${Y}[*] Removing old version...${N}\n"
    rm -rf "$PLUGIN_DIR"
fi
rm -f "$ARCHIVE" 2>/dev/null

# ---------- Download ----------
printf "${Y}[*] Downloading %s v%s ...${N}\n" "$PLUGIN_NAME" "$PLUGIN_VER"
if command -v wget >/dev/null 2>&1; then
    wget -q --no-check-certificate -O "$ARCHIVE" "$URL"
elif command -v curl >/dev/null 2>&1; then
    curl -k -L -s -o "$ARCHIVE" "$URL"
else
    fail "Neither wget nor curl is available."
fi

[ -s "$ARCHIVE" ] || fail "Download failed. Check your internet connection."
tar -tzf "$ARCHIVE" >/dev/null 2>&1 || fail "Downloaded file is corrupted or not a valid tar.gz."

# ---------- Extract ----------
printf "${Y}[*] Installing...${N}\n"
tar -xzf "$ARCHIVE" -C / >/dev/null 2>&1 || fail "Extraction failed."

# ---------- Cleanup ----------
cleanup
sync

# ---------- Verify ----------
if [ -d "$PLUGIN_DIR" ]; then
    line
    printf "${G}   %s v%s installed SUCCESSFULLY!${N}\n" "$PLUGIN_NAME" "$PLUGIN_VER"
    line
    printf "${Y}   Please RESTART your receiver (GUI) now.${N}\n"
    printf "${C}   Command: killall -9 enigma2${N}\n"
    line
else
    fail "Installation finished but plugin folder was not found at: $PLUGIN_DIR"
fi

exit 0
