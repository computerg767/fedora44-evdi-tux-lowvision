#!/usr/bin/env bash
set -euo pipefail

BACKUP_FILE="${HOME}/.config/low-vision-setup-backup/gnome_evdi_backup.txt"

# 20/70 low-vision + EVDI/DisplayLink defaults
# Screen magnifier and pointer locator remain disabled to prevent framebuffer flicker
TEXT_SCALING_FACTOR="1.25"
CURSOR_SIZE="40"
NIGHT_LIGHT_TEMP="3400"

KEYS=(
  "org.gnome.desktop.interface color-scheme"
  "org.gnome.desktop.interface text-scaling-factor"
  "org.gnome.desktop.interface cursor-size"
  "org.gnome.settings-daemon.plugins.color night-light-enabled"
  "org.gnome.settings-daemon.plugins.color night-light-temperature"
)

backup_settings() {
  mkdir -p "$(dirname "${BACKUP_FILE}")"
  : > "${BACKUP_FILE}"
  for entry in "${KEYS[@]}"; do
    read -r schema key <<<"${entry}"
    val="$(gsettings get "${schema}" "${key}" 2>/dev/null || true)"
    if [[ -n "${val}" ]]; then
      printf '%s %s %s\n' "${schema}" "${key}" "${val}" >> "${BACKUP_FILE}"
    fi
  done
  echo "Backed up settings to ${BACKUP_FILE}"
}

restore_settings() {
  if [[ ! -f "${BACKUP_FILE}" ]]; then
    echo "No backup found at ${BACKUP_FILE}" >&2
    exit 1
  fi
  while read -r schema key val; do
    if [[ -n "${schema}" && -n "${key}" && -n "${val}" ]]; then
      gsettings set "${schema}" "${key}" "${val}"
    fi
  done < "${BACKUP_FILE}"
  echo "Restored settings from ${BACKUP_FILE}"
}

show_info() {
  for entry in "${KEYS[@]}"; do
    read -r schema key <<<"${entry}"
    printf '%s %s = %s\n' "${schema}" "${key}" "$(gsettings get "${schema}" "${key}" 2>/dev/null || echo 'N/A')"
  done
}

apply_settings() {
  backup_settings
  gsettings set org.gnome.desktop.a11y.applications screen-magnifier-enabled false 2>/dev/null || true
  gsettings set org.gnome.desktop.interface locate-pointer false 2>/dev/null || true
  gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
  gsettings set org.gnome.desktop.interface text-scaling-factor "${TEXT_SCALING_FACTOR}"
  gsettings set org.gnome.desktop.interface cursor-size "${CURSOR_SIZE}"
  gsettings set org.gnome.settings-daemon.plugins.color night-light-enabled true
  gsettings set org.gnome.settings-daemon.plugins.color night-light-temperature "${NIGHT_LIGHT_TEMP}"
  echo "Applied low-vision GNOME settings (text=${TEXT_SCALING_FACTOR}x, cursor=${CURSOR_SIZE}px, night-light=${NIGHT_LIGHT_TEMP}K)"
}

case "${1:-}" in
  --info)    show_info ;;
  --restore) restore_settings ;;
  -h|--help) echo "Usage: $0 [--info | --restore]" ;;
  *)         apply_settings ;;
esac