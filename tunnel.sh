#!/data/data/com.termux/files/usr/bin/bash

R="\033[91m"; G="\033[92m"; C="\033[96m"; Y="\033[93m"; D="\033[90m"; W="\033[97m"; B="\033[1m"; X="\033[0m"
PORT=5000
LOG="$HOME/tunnel.log"

clear
termux-wake-lock 2>/dev/null

echo -e "${G}${B}  +--------------------------------------------------+${X}"
echo -e "${G}${B}  |        AUTOSSH PERMANENT TUNNEL LAUNCHER         |${X}"
echo -e "${G}${B}  +--------------------------------------------------+${X}"

pkill -f "ssh.*localhost.run" 2>/dev/null
pkill -f "autossh.*localhost.run" 2>/dev/null
pkill -f "http.server $PORT" 2>/dev/null
rm -f "$LOG"
sleep 1

if ! nc -z 127.0.0.1 $PORT >/dev/null 2>&1; then
    echo -e "${Y}[!] Port $PORT closed. Starting dummy HTTP server...${X}"
    nohup python3 -m http.server $PORT --bind 127.0.0.1 >/dev/null 2>&1 &
    sleep 1
fi

while true; do
    echo -e "${C}[*] Connecting with autossh...${X}"
    autossh -M 0 -f -N \
        -o "StrictHostKeyChecking=no" \
        -o "ServerAliveInterval=30" \
        -o "ServerAliveCountMax=3" \
        -o "ExitOnForwardFailure=yes" \
        -R 80:127.0.0.1:$PORT \
        nokey@localhost.run > "$LOG" 2>&1

    URL=""
    for i in $(seq 1 30); do
        sleep 1
        URL=$(grep -oE 'https://[a-zA-Z0-9]+\.(app\.lhr\.life|lhr\.life)' "$LOG" 2>/dev/null | tail -n1)
        [ -n "$URL" ] && break
        printf "."
    done
    echo ""

    if [ -n "$URL" ]; then
        echo -n "$URL" | termux-clipboard-set 2>/dev/null
        echo -e "\n${G}${B}  +------------------------------------------+${X}"
        echo -e "${G}${B}  |              TUNNEL IS LIVE              |${X}"
        echo -e "${G}${B}  +------------------------------------------+${X}"
        echo -e "${W}${B}  $URL${X}"
        echo -e "${G}${B}  +------------------------------------------+${X}"
        echo -e "\n${G}[+] URL copied to clipboard.${X}"
        echo -e "${D}[*] autossh is keeping it alive. Press CTRL+C to stop.${X}"

        while pgrep -f "autossh.*localhost.run" >/dev/null 2>&1; do
            sleep 5
        done
        echo -e "${Y}[!] Tunnel dropped. Reconnecting...${X}"
        sleep 2
    else
        echo -e "${R}[!] Failed to get URL. Retrying...${X}"
        tail -n 10 "$LOG"
        sleep 3
    fi
done
