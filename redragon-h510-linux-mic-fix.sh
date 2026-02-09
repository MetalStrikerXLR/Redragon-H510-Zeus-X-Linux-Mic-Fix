#!/usr/bin/env bash
set -e

echo "===================================================="
echo " Redragon H510 Zeus X — Linux Mic Auto-Fix Installer"
echo "===================================================="
echo

# Auto-detect ALSA card index
echo "[*] Detecting USB headset..."

CARD_INDEX=$(arecord -l | grep -Ei "Redragon|Zeus|Weltrend|XiiSound|Wireless headset" | head -n1 | sed -n 's/^card \([0-9]\+\):.*/\1/p')

if [[ -z "$CARD_INDEX" ]]; then
  echo "[!] ERROR: Could not auto-detect headset."
  echo "    Make sure the USB dongle is plugged in."
  exit 1
fi

echo "[+] Headset detected at ALSA card: $CARD_INDEX"

CONFIG_DIR="$HOME/.config/pipewire/pipewire.conf.d"
mkdir -p "$CONFIG_DIR"

echo "[+] Writing stable mic configuration..."

cat > "$CONFIG_DIR/90-redragon-stable-mic.conf" << EOF
context.objects = [
    {
        factory = adapter
        args = {
            factory.name = api.alsa.pcm.source
            node.name = "redragon_mic_stable"
            node.description = "Redragon Stable Mic"
            media.class = "Audio/Source"

            api.alsa.path = "hw:$CARD_INDEX,0"
            api.alsa.period-size = 1024
            api.alsa.headroom = 4096

            audio.rate = 16000
            audio.channels = 1
            audio.format = "S16LE"

            resample.quality = 10
        }
    }
]
EOF

echo "[+] Writing PipeWire master clock lock..."

cat > "$CONFIG_DIR/99-clock.conf" << 'EOF'
context.properties = {
    default.clock.rate = 48000
    default.clock.allowed-rates = [ 48000 ]
}
EOF

echo "[+] Restarting audio services..."

systemctl --user restart wireplumber pipewire pipewire-pulse

echo
echo "===================================================="
echo " ✔ Redragon H510 Zeus X mic fix installed!"
echo "===================================================="
echo
echo " Now unplug and replug the USB dongle."
echo
echo " Select:"
echo "   Input Device → Redragon Stable Mic"
echo
echo " Done."
echo
