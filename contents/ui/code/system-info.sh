#!/bin/sh
# NVazenMenu — collecte des informations système pour le volet « Système ».
# Sortie : 13 champs séparés par des tabulations, lus par KdeConnectPanel.qml (section « Système ») :
#   distro, kernel, plasma, session, hostname, user, cpu, memTotal, memUsed, gpu, disk, uptime, arch
. /etc/os-release 2>/dev/null

DISTRO="${PRETTY_NAME:-Unknown distribution}"
KERNEL="$(uname -r)"
PLASMA="$(plasmashell --version 2>/dev/null | awk '{print $2}')"
SESSION="${XDG_SESSION_TYPE:-unknown}"
HOST="$(hostname 2>/dev/null || cat /etc/hostname 2>/dev/null)"
USERNAME="${USER:-$(id -un 2>/dev/null)}"
CPU="$(lscpu 2>/dev/null | awk -F': +' '/Model name/{print $2; exit}')"
MEMTOT="$(awk '/MemTotal/{printf "%.0f", $2/1048576}' /proc/meminfo 2>/dev/null)"
MEMUSED="$(awk '/MemTotal/{t=$2}/MemAvailable/{a=$2}END{if(t>0)printf "%.0f", (t-a)/1048576}' /proc/meminfo 2>/dev/null)"
GPU="$(lspci 2>/dev/null | grep -iE 'vga|3d|display' | head -n1 | sed 's/^[0-9a-f:.]* //; s/ *(rev.*)$//; s/^VGA compatible controller: //; s/^3D controller: //; s/^Display controller: //; s/ Corporation//')"
DISK="$(df -h --output=pcent,target / 2>/dev/null | tail -n1 | awk '{print $1, $2}')"
UPTIME="$(uptime -p 2>/dev/null | sed 's/^up //')"
ARCH="$(uname -m)"

[ -z "$PLASMA" ] && PLASMA="?"
[ -z "$HOST" ] && HOST="?"
[ -z "$USERNAME" ] && USERNAME="?"
[ -z "$CPU" ] && CPU="?"
[ -z "$MEMTOT" ] && MEMTOT="0"
[ -z "$MEMUSED" ] && MEMUSED="0"
[ -z "$GPU" ] && GPU="?"
[ -z "$DISK" ] && DISK="? /"
[ -z "$UPTIME" ] && UPTIME="?"
[ -z "$ARCH" ] && ARCH="?"

printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
    "$DISTRO" "$KERNEL" "$PLASMA" "$SESSION" "$HOST" "$USERNAME" \
    "$CPU" "$MEMTOT" "$MEMUSED" "$GPU" "$DISK" "$UPTIME" "$ARCH"
