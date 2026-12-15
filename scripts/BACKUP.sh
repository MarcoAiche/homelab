#!/bin/bash
#
# ASRPI nightly backup: /mnt/external -> Proton Drive (My files/Backup-ASRPI)
# Uses Proton's official Drive CLI instead of rclone (Proton blocks rclone logins with a CAPTCHA).
#
# Cron (unchanged):
# 0 2 * * * /bin/bash /BACKUP.sh >> /mnt/external/Backup-Logs/backup_$(date +\%Y-\%m-\%d).log 2>&1

############################
# TELEGRAM CONFIG
############################

# BOT_TOKEN and CHAT_ID come from backup.env next to this script
source "$(dirname "$(readlink -f "$0")")/backup.env" || exit 1

############################
# BACKUP CONFIG
############################

PROTON_DRIVE="/home/aiche/bin/proton-drive"
export PROTON_DRIVE_CREDENTIALS_STORE="pass"

SOURCE_ROOT="/mnt/external"
REMOTE_PARENT="/my-files/Backup-ASRPI"   # each folder below is created/merged inside this one

FOLDERS=(
  "Clips & Screenshots"
  "Emulation"
  "Pictures"
  "Games"
  "School"
  "Work"
  "Consoles"
  "Programs"
  "ISOs"
  "Music"
  "Studies"
)

############################

send_telegram () {
  # --data-urlencode so "&" and line breaks arrive intact
  curl -s -X POST "https://api.telegram.org/bot$BOT_TOKEN/sendMessage" \
       --data-urlencode chat_id="$CHAT_ID" \
       --data-urlencode text="$1" > /dev/null
}

# Never run two backups at the same time
exec 9>/tmp/asrpi-backup.lock
if ! flock -n 9; then
  echo "Previous backup still running, exiting."
  send_telegram "ASRPI Backup skipped - previous run still active"
  exit 1
fi

send_telegram "ASRPI Backup Started - $(date)"

# Don't back up an empty mountpoint if the drive dropped out
if ! mountpoint -q "$SOURCE_ROOT"; then
  echo "$SOURCE_ROOT is not mounted, aborting."
  send_telegram "ASRPI Backup ABORTED - $SOURCE_ROOT is not mounted"
  exit 1
fi

TMP_OUT=$(mktemp)
trap 'rm -f "$TMP_OUT"' EXIT

for FOLDER in "${FOLDERS[@]}"; do
  echo -e "\nSYNCING ${FOLDER^^}\n"

  "$PROTON_DRIVE" filesystem upload "$SOURCE_ROOT/$FOLDER" "$REMOTE_PARENT" \
    --folder-conflict-strategy merge \
    --file-conflict-strategy create-new-revision \
    --skip-thumbnails 2>&1 | tee "$TMP_OUT"
  STATUS=${PIPESTATUS[0]}

  if [ "$STATUS" -eq 0 ]; then
    send_telegram "$FOLDER backup complete"
  else
    # First failed file if the CLI listed one, otherwise its last message
    REASON=$(grep -m1 -A1 '^  Failed:' "$TMP_OUT" | tr -s ' ' | paste -sd ' ')
    [ -z "$REASON" ] && REASON=$(grep -v '^[[:space:]]*$' "$TMP_OUT" | tail -n 1)
    send_telegram "$FOLDER backup FAILED"$'\n'"${REASON:0:300}"
  fi
done

send_telegram "ASRPI Backup Finished - $(date)"
