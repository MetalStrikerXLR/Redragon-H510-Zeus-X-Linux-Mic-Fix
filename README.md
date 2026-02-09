# Redragon H510 Zeus X — Linux Mic Fix (Auto-Detect Script)

What this script does:

- Auto-detects headset
- Finds correct ALSA card index
- Forces stable 16kHz capture
- Fixes squeaky / fast mic
- Eliminates skipping
- Works on Ubuntu 22.04 / 24.04 and all PipeWire distros

## How to Run:
```
chmod +x redragon-h510-linux-mic-fix.sh
./redragon-h510-linux-mic-fix.sh
```

## To Uninstall:
```
rm -f ~/.config/pipewire/pipewire.conf.d/90-redragon-stable-mic.conf
rm -f ~/.config/pipewire/pipewire.conf.d/99-clock.conf
systemctl --user restart pipewire pipewire-pulse wireplumber
```

## Technical Explaination:

### What is the problem?
This headset uses a wireless USB audio chip that sends microphone data using an adaptive clock. That means:

The headset decides its own timing, instead of perfectly syncing with the computer’s audio clock.

Linux audio systems (PipeWire / ALSA) expect stable, predictable timing. When they receive audio data with slightly unstable timing, the result is:

- Skipping or choppy audio
- Slow recording
- High-pitched / squeaky playback
- Robotic voice

Windows drivers hide this problem using vendor-specific DSP drivers, but Linux uses generic USB audio drivers, so the timing mismatch becomes visible.

### Why does this cause weird pitch and speed?

The microphone actually sends audio at 16 kHz or 48 kHz, but Linux sometimes:

- Assumes the wrong sample rate, or
- Fails to track the headset’s drifting clock accurately

When capture timing and playback timing don’t match, the audio is:

- Time-stretched → slow voice, or
- Time-compressed → high-pitched voice

### What does the fix do?

The fix creates a stable virtual microphone inside Linux that:

1. Forces the headset to operate at its native 16 kHz rate (which is more stable than 48 kHz on wireless hardware)
2. Uses large buffers to absorb wireless jitter
3. Resamples cleanly to 48 kHz, which Linux expects internally

In simple terms:
- It adds a synchronization layer that stabilizes timing and prevents clock drift.


  
