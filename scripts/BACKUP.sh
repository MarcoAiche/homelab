#!/bin/bash

############################
# TELEGRAM CONFIG
############################

# BOT_TOKEN and CHAT_ID come from backup.env next to this script
source "$(dirname "$(readlink -f "$0")")/backup.env" || exit 1

send_telegram () {
MESSAGE="$1"
curl -s -X POST "https://api.telegram.org/bot$BOT_TOKEN/sendMessage" \
     -d chat_id="$CHAT_ID" \
     -d text="$MESSAGE" > /dev/null
}

send_telegram "ASRPI Backup Started - $(date)"

echo -e "SYNCING CLIPS & SCREENSHOTS\n"

rclone sync '/mnt/external/Clips & Screenshots' 'proton:/Backup-ASRPI/Clips & Screenshots' \
  --bwlimit 10M \
  --tpslimit 0.5 \
  --transfers 1 \
  --protondrive-replace-existing-draft=true \
  --progress

if [ $? -eq 0 ]; then
  send_telegram "Clips & Screenshots backup complete"
else
  send_telegram "Clips & Screenshots backup FAILED"
fi

echo -e "\nSYNCING EMULATION\n"

rclone sync /mnt/external/Emulation proton:/Backup-ASRPI/Emulation \
  --bwlimit 5M \
  --tpslimit 0.5 \
  --transfers 1 \
  --progress \
  --protondrive-replace-existing-draft=true

if [ $? -eq 0 ]; then
  send_telegram "Emulation backup complete"
else
  send_telegram "Emulation backup FAILED"
fi

echo -e "\nSYNCING PICTURES\n"

rclone sync /mnt/external/Pictures proton:/Backup-ASRPI/Pictures \
  --bwlimit 5M \
  --tpslimit 0.5 \
  --transfers 1 \
  --progress \
  --protondrive-replace-existing-draft=true
 
if [ $? -eq 0 ]; then
  send_telegram "Pictures backup complete"
else
  send_telegram "Pictures backup FAILED"
fi

echo -e "\nSYNCING GAMES\n"

rclone sync /mnt/external/Games proton:/Backup-ASRPI/Games \
  --bwlimit 5M \
  --tpslimit 0.5 \
  --transfers 1 \
  --progress \
  --protondrive-replace-existing-draft=true

if [ $? -eq 0 ]; then
  send_telegram "Games backup complete"
else
  send_telegram "Games backup FAILED"
fi

echo -e "\nSYNCING SCHOOL\n"

rclone sync /mnt/external/School proton:/Backup-ASRPI/School \
  --bwlimit 5M \
  --tpslimit 0.5 \
  --transfers 1 \
  --progress \
  --protondrive-replace-existing-draft=true

if [ $? -eq 0 ]; then
  send_telegram "School backup complete"
else
  send_telegram "School backup FAILED"
fi

echo -e "\nSYNCING WORK\n"

rclone sync /mnt/external/Work proton:/Backup-ASRPI/Work \
  --bwlimit 5M \
  --tpslimit 0.5 \
  --transfers 1 \
  --progress \
  --protondrive-replace-existing-draft=true

if [ $? -eq 0 ]; then
  send_telegram "Work backup complete"
else
  send_telegram "Work backup FAILED"
fi

echo -e "\nSYNCING CONSOLES\n"

rclone sync /mnt/external/Consoles proton:/Backup-ASRPI/Consoles \
  --bwlimit 5M \
  --tpslimit 0.5 \
  --transfers 1 \
  --progress \
  --protondrive-replace-existing-draft=true

if [ $? -eq 0 ]; then
  send_telegram "Consoles backup complete"
else
  send_telegram "Consoles backup FAILED"
fi

echo -e "\nSYNCING PROGRAMS\n"

rclone sync /mnt/external/Programs proton:/Backup-ASRPI/Programs \
  --bwlimit 5M \
  --tpslimit 0.5 \
  --transfers 1 \
  --progress \
  --protondrive-replace-existing-draft=true

if [ $? -eq 0 ]; then
  send_telegram "Programs backup complete"
else
  send_telegram "Programs backup FAILED"
fi

echo -e "\nSYNCING ISOs\n"

rclone sync /mnt/external/ISOs proton:/Backup-ASRPI/ISOs \
  --bwlimit 5M \
  --tpslimit 0.5 \
  --transfers 1 \
  --progress \
  --protondrive-replace-existing-draft=true

if [ $? -eq 0 ]; then
  send_telegram "ISOs backup complete"
else
  send_telegram "ISOs backup FAILED"
fi

echo -e "\nSYNCING Music\n"

rclone sync /mnt/external/Music proton:/Backup-ASRPI/Music \
  --bwlimit 5M \
  --tpslimit 0.5 \
  --transfers 1 \
  --progress \
  --protondrive-replace-existing-draft=true

if [ $? -eq 0 ]; then
  send_telegram "Music backup complete"
else
  send_telegram "Music backup FAILED"
fi

echo -e "\nSYNCING Studies\n"

rclone sync /mnt/external/Studies proton:/Backup-ASRPI/Studies \
  --bwlimit 5M \
  --tpslimit 0.5 \
  --transfers 1 \
  --progress \
  --protondrive-replace-existing-draft=true

if [ $? -eq 0 ]; then
  send_telegram "Studies backup complete"
else
  send_telegram "Studies backup FAILED"
fi

send_telegram "ASRPI Backup Finished - $(date)"
