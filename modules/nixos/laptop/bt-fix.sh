# usage: bt-fix  (earphones connected but silent, or not connecting; tells when only a re-pair helps)
DEVICE=${DEVICE:-3C:B0:ED:BA:2F:26}
sink=bluez_output.${DEVICE//:/_}

has_sink() { wpctl status -n | grep -q "$sink"; }
connect() {
  local out
  out=$(bluetoothctl connect "$DEVICE" 2>&1) && return
  if grep -q key-missing <<<"$out"; then
    echo "key mismatch: the other OS paired last. Re-pair here, or pair on Windows and run sudo bt-sync-windows-key" >&2
  else
    echo "connect failed: $out" >&2
  fi
  exit 1
}

bluetoothctl info "$DEVICE" | grep -q 'Paired: yes' \
  || { echo "not paired: put the earphones in pairing mode and pair them" >&2; exit 1; }

bluetoothctl info "$DEVICE" | grep -q 'Connected: yes' || connect
sleep 3
has_sink && { echo "ok: earphones are an audio output"; exit 0; }

echo "connected without audio output, restarting PipeWire and reconnecting"
systemctl --user restart wireplumber pipewire
bluetoothctl disconnect "$DEVICE" >/dev/null || true
sleep 2
connect
sleep 3
has_sink && { echo "ok: earphones are an audio output"; exit 0; }
echo "still no audio output: remove the device and pair again" >&2
exit 1
