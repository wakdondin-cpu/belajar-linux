#!/bin/bash
# Menghubungkan codespace ini ke Tailscale dan menyalakan Tailscale SSH.
# Berjalan otomatis setiap codespace menyala. Jalankan ulang kapan saja:
#   bash .devcontainer/hubungkan.sh

NAMA="${TS_HOSTNAME:-belajar-linux}"

status() {
  tailscale status --json 2>/dev/null |
    sed -n 's/.*"BackendState": *"\([^"]*\)".*/\1/p' | head -n 1
}

# Beri waktu Tailscale untuk menyala dan login dengan TS_AUTH_KEY.
for _ in $(seq 30); do
  s="$(status)"
  [ "$s" = "Running" ] && break
  [ "$s" = "NeedsLogin" ] && [ -z "$TS_AUTH_KEY" ] && break
  sleep 1
done

# Belum tersambung, tapi ada kunci: coba login sekali lagi.
if [ "$(status)" != "Running" ] && [ -n "$TS_AUTH_KEY" ]; then
  sudo tailscale up --reset --ssh --hostname="$NAMA" --timeout=30s --auth-key="$TS_AUTH_KEY"
fi

if [ "$(status)" != "Running" ]; then
  echo "Belum terhubung ke Tailscale."
  echo "Login lewat browser dengan perintah ini, lalu buka link yang muncul:"
  echo "  sudo tailscale up --reset --ssh --hostname=$NAMA"
  exit 0
fi

if ! sudo tailscale set --ssh --hostname="$NAMA"; then
  echo "Terhubung ke Tailscale, tapi Tailscale SSH gagal dinyalakan."
  exit 1
fi

echo "Terhubung ke Tailscale. Dari HP atau laptop di tailnet yang sama:"
echo "  ssh $(whoami)@$(tailscale ip -4)"
