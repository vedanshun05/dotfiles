#!/usr/bin/env bash
set -euo pipefail

echo "=== Motion wallpaper installer for Omarchy / Hyprland ==="

# 1) Check for required commands
if ! command -v pacman >/dev/null 2>&1; then
  echo "This script expects a pacman-based system (Arch/Omarchy). Aborting."
  exit 1
fi

# 2) Install required packages from official repos
echo "Installing required packages: mpv jq zenity"
sudo pacman -S --needed mpv jq zenity

# 3) Install mpvpaper from AUR
echo
echo "Installing mpvpaper from AUR..."

# Check for AUR helper
AUR_HELPER=""
if command -v yay >/dev/null 2>&1; then
  AUR_HELPER="yay"
elif command -v paru >/dev/null 2>&1; then
  AUR_HELPER="paru"
fi

if [ -n "$AUR_HELPER" ]; then
  echo "Using $AUR_HELPER to install mpvpaper..."
  $AUR_HELPER -S --needed mpvpaper
else
  echo "⚠️  No AUR helper (yay/paru) found."
  echo
  echo "Please install mpvpaper manually:"
  echo "  1. Install an AUR helper first:"
  echo "     sudo pacman -S --needed base-devel git"
  echo "     git clone https://aur.archlinux.org/yay.git"
  echo "     cd yay && makepkg -si"
  echo
  echo "  2. Then install mpvpaper:"
  echo "     yay -S mpvpaper"
  echo
  read -p "Press Enter after installing mpvpaper to continue..."
fi

# Verify mpvpaper is installed
if ! command -v mpvpaper >/dev/null 2>&1; then
  echo "ERROR: mpvpaper is not installed. Cannot continue."
  exit 1
fi

# 4) Create ~/.local/bin if it doesn't exist
mkdir -p "$HOME/.local/bin"

# 5) Create the toggle script
cat << 'EOF' > "$HOME/.local/bin/motion-wallpaper-toggle"
#!/usr/bin/env bash
set -euo pipefail

APP_NAME="Motion Wallpaper"
CACHE_FILE="$HOME/.cache/mpvpaper-current-video"
MONITOR_CACHE="$HOME/.cache/mpvpaper-monitor"

# Helper to show an error dialog (falls back to echo)
zen_err() {
  if command -v zenity >/dev/null 2>&1; then
    zenity --error --title="$APP_NAME" --text="$1" || true
  else
    echo "ERROR: $1" >&2
  fi
}

zen_info() {
  if command -v zenity >/dev/null 2>&1; then
    zenity --info --title="$APP_NAME" --text="$1" || true
  else
    echo "$1"
  fi
}

# 1) If mpvpaper is already running, stop it silently (toggle OFF)
if pgrep -x mpvpaper >/dev/null 2>&1; then
  pkill -9 mpvpaper || true
  sleep 0.5
  # Clear cache files on stop
  rm -f "$CACHE_FILE" "$MONITOR_CACHE"
  echo "Motion wallpaper stopped."
  exit 0
fi

# 2) No mpvpaper → toggle ON

# 2a) Check hyprctl
if ! command -v hyprctl >/dev/null 2>&1; then
  zen_err "hyprctl not found. Are you running Hyprland?"
  exit 1
fi

# 2b) Get monitor list
MON_JSON="$(hyprctl monitors -j 2>/dev/null || true)"
if [ -z "$MON_JSON" ]; then
  zen_err "Could not get monitor info from hyprctl."
  exit 1
fi

if ! command -v jq >/dev/null 2>&1; then
  zen_err "jq is not installed. Please install jq and try again."
  exit 1
fi

MONITORS="$(printf '%s\n' "$MON_JSON" | jq -r '.[].name')"
if [ -z "$MONITORS" ]; then
  zen_err "No monitors detected."
  exit 1
fi

MON_COUNT="$(printf '%s\n' "$MONITORS" | wc -l)"

# 2c) Choose monitor (if more than one)
SELECTED_MON=""
if [ "$MON_COUNT" -eq 1 ]; then
  SELECTED_MON="$MONITORS"
else
  # Build a list for Zenity
  MON_LIST=$(printf '%s\n' "$MONITORS" | awk '{print NR, $1}')
  SELECTED_MON=$(echo "$MON_LIST" | zenity --list \
    --title="$APP_NAME - Select monitor" \
    --column="ID" --column="Monitor" \
    --height=300 \
    --print-column=2)
fi

if [ -z "${SELECTED_MON:-}" ]; then
  # User cancelled
  exit 0
fi

# 2d) Choose video file
if ! command -v zenity >/dev/null 2>&1; then
  zen_err "Zenity is not installed but is required for file selection."
  exit 1
fi

VIDEO="$(zenity --file-selection \
  --filename="$HOME/Videos/Animated Wallpapers/" \
  --title="$APP_NAME - Choose motion wallpaper video" \
  --file-filter="Video files | *.mp4 *.mkv *.webm *.mov *.avi")" || exit 0

if [ -z "$VIDEO" ]; then
  # User cancelled
  exit 0
fi

if [ ! -f "$VIDEO" ]; then
  zen_err "Selected file does not exist:\n$VIDEO"
  exit 1
fi

# Get video directory and all videos
VIDEO_DIR="$(dirname "$VIDEO")"
mkdir -p "$(dirname "$CACHE_FILE")"

# Get sorted list of all videos in the directory
VIDEOS=($(find "$VIDEO_DIR" -maxdepth 1 -type f \( -iname "*.mp4" -o -iname "*.mkv" -o -iname "*.webm" -o -iname "*.mov" -o -iname "*.avi" \) | sort))

# Find the index of selected video
SELECTED_INDEX=0
for i in "${!VIDEOS[@]}"; do
  if [ "${VIDEOS[$i]}" = "$VIDEO" ]; then
    SELECTED_INDEX=$i
    break
  fi
done

# Save the current index and monitor
echo "$SELECTED_INDEX" > "$CACHE_FILE"
echo "$SELECTED_MON" > "$MONITOR_CACHE"

# 2e) Start mpvpaper
nohup mpvpaper -o "--loop --no-audio --vo=gpu --profile=high-quality --keep-open=yes" \
  "$SELECTED_MON" "$VIDEO" >/dev/null 2>&1 &

zen_info "Motion wallpaper started on $SELECTED_MON."
EOF

chmod +x "$HOME/.local/bin/motion-wallpaper-toggle"

# 6) Create next video wallpaper script
cat << 'EOF' > "$HOME/.local/bin/motion-wallpaper-next"
#!/usr/bin/env bash
set -euo pipefail

APP_NAME="Next Motion Wallpaper"
VIDEO_DIR="$HOME/Videos/Animated Wallpapers"
CACHE_FILE="$HOME/.cache/mpvpaper-current-video"
MONITOR_CACHE="$HOME/.cache/mpvpaper-monitor"

# Function to show notification
show_notification() {
  local message="$1"
  if command -v notify-send >/dev/null 2>&1; then
    notify-send -u low -t 2000 "$APP_NAME" "$message"
  fi
  echo "$message"
}

# Check if mpvpaper is running (motion wallpaper must be active)
if ! pgrep -x mpvpaper >/dev/null 2>&1; then
  echo "ERROR: No motion wallpaper is currently running."
  echo "Please start a motion wallpaper first using motion-wallpaper-toggle"
  if command -v zenity >/dev/null 2>&1; then
    zenity --error --title="$APP_NAME" \
      --text="No motion wallpaper is running.\n\nPlease start one first using:\nMotion Wallpaper (from app menu)\nor motion-wallpaper-toggle" || true
  fi
  exit 1
fi

# Check if cache file exists (should exist if toggle was used)
if [ ! -f "$CACHE_FILE" ]; then
  echo "ERROR: Cache file not found. Please restart motion wallpaper using motion-wallpaper-toggle"
  if command -v zenity >/dev/null 2>&1; then
    zenity --error --title="$APP_NAME" \
      --text="Motion wallpaper state not found.\n\nPlease restart using motion-wallpaper-toggle" || true
  fi
  exit 1
fi

# Get the monitor from cache
MONITOR=""
if [ -f "$MONITOR_CACHE" ]; then
  MONITOR=$(cat "$MONITOR_CACHE")
fi

# If no monitor in cache, get primary monitor
if [ -z "$MONITOR" ]; then
  if command -v hyprctl >/dev/null 2>&1 && command -v jq >/dev/null 2>&1; then
    MONITOR=$(hyprctl monitors -j 2>/dev/null | jq -r '.[0].name')
  fi
fi

if [ -z "$MONITOR" ]; then
  echo "ERROR: Could not determine monitor"
  exit 1
fi

# Get sorted list of all video files from the directory
VIDEOS=($(find "$VIDEO_DIR" -maxdepth 1 -type f \( -iname "*.mp4" -o -iname "*.mkv" -o -iname "*.webm" -o -iname "*.mov" -o -iname "*.avi" \) | sort))

if [ ${#VIDEOS[@]} -eq 0 ]; then
  echo "ERROR: No video files found in $VIDEO_DIR"
  if command -v zenity >/dev/null 2>&1; then
    zenity --error --title="$APP_NAME" --text="No video files found in:\n$VIDEO_DIR" || true
  fi
  exit 1
fi

# Read current index
CURRENT_INDEX=$(cat "$CACHE_FILE")

# Move to next video (loop back to 0 if at end)
NEXT_INDEX=$(( (CURRENT_INDEX + 1) % ${#VIDEOS[@]} ))

# Get the video path
NEXT_VIDEO="${VIDEOS[$NEXT_INDEX]}"

# Save new index
echo "$NEXT_INDEX" > "$CACHE_FILE"

# PROPERLY STOP AND RESTART mpvpaper
echo "Stopping current mpvpaper instance..."
pkill -9 mpvpaper 2>/dev/null || true
sleep 1

# Verify mpvpaper is fully stopped
while pgrep -x mpvpaper >/dev/null 2>&1; do
  echo "Waiting for mpvpaper to stop..."
  sleep 0.3
done

echo "Starting new mpvpaper instance with: $(basename "$NEXT_VIDEO")"

# Start mpvpaper with next video
mpvpaper -o "--loop --no-audio --vo=gpu --profile=high-quality --keep-open=yes" \
  "$MONITOR" "$NEXT_VIDEO" >/dev/null 2>&1 &

# Wait to ensure it starts properly
sleep 0.5

show_notification "Playing: $(basename "$NEXT_VIDEO")\n($((NEXT_INDEX + 1))/${#VIDEOS[@]})"
EOF

chmod +x "$HOME/.local/bin/motion-wallpaper-next"

# 7) Create desktop entries for app menu
mkdir -p "$HOME/.local/share/applications"

cat << EOF > "$HOME/.local/share/applications/motion-wallpaper-toggle.desktop"
[Desktop Entry]
Version=1.0
Type=Application
Name=Motion Wallpaper
Comment=Toggle animated video wallpaper on/off
Exec=$HOME/.local/bin/motion-wallpaper-toggle
Icon=preferences-desktop-wallpaper
Terminal=false
Categories=Utility;Settings;DesktopSettings;
Keywords=wallpaper;video;animated;background;
EOF

cat << EOF > "$HOME/.local/share/applications/motion-wallpaper-next.desktop"
[Desktop Entry]
Version=1.0
Type=Application
Name=Next Motion Wallpaper
Comment=Cycle to next animated video wallpaper
Exec=$HOME/.local/bin/motion-wallpaper-next
Icon=go-next
Terminal=false
Categories=Utility;Settings;DesktopSettings;
Keywords=wallpaper;video;animated;next;cycle;background;
EOF

echo
echo "=== Install complete ==="
echo
echo "✓ Motion Wallpaper tools have been added to your application menu"
echo "  Search for 'Motion Wallpaper' or 'Next Motion Wallpaper' in your app launcher"

# Check if ~/.local/bin is in PATH
if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
  echo
  echo "⚠️  NOTE: ~/.local/bin is not in your PATH."
  echo "Add this to your ~/.bashrc or ~/.zshrc:"
  echo
  echo "  export PATH=\"\$HOME/.local/bin:\$PATH\""
  echo
  echo "Then reload your shell with: source ~/.bashrc"
  echo
  echo "For now, run with full path:"
  echo "  ~/.local/bin/motion-wallpaper-toggle"
  echo "  ~/.local/bin/motion-wallpaper-next"
else
  echo
  echo "Run these commands to manage motion wallpapers:"
  echo
  echo "  motion-wallpaper-toggle     # Choose video manually or stop"
  echo "  motion-wallpaper-next       # Cycle to next video (must start wallpaper first)"
fi

echo
echo "Recommended Hyprland keybinds (add to your hyprland.conf):"
echo
echo "  # Manual video selection or stop"
echo "  bind = SUPER, V, exec, ~/.local/bin/motion-wallpaper-toggle"
echo
echo "  # Next video (cycle through) - only works after starting wallpaper"
echo "  bind = SUPER CTRL, V, exec, ~/.local/bin/motion-wallpaper-next"
echo
echo "Videos are loaded from: ~/Videos/Animated Wallpapers"
echo