#!/usr/bin/env bash

set -euo pipefail

echo "=== Static & Animated wallpaper installer for Omarchy / Hyprland using swww ==="

# 1) Check for required commands

if ! command -v pacman >/dev/null 2>&1; then
    echo "This script expects a pacman-based system (Arch/Omarchy). Aborting."
    exit 1
fi

# 2) Install required packages from official repos

echo "Installing required packages: jq zenity"

sudo pacman -S --needed jq zenity

# 3) Install swww from AUR

echo

echo "Installing swww from AUR..."

# Check for AUR helper

AUR_HELPER=""

if command -v yay >/dev/null 2>&1; then
    AUR_HELPER="yay"
elif command -v paru >/dev/null 2>&1; then
    AUR_HELPER="paru"
fi

if [ -n "$AUR_HELPER" ]; then
    echo "Using $AUR_HELPER to install swww..."
    $AUR_HELPER -S --needed swww
else
    echo "⚠️ No AUR helper (yay/paru) found."
    echo
    echo "Please install swww manually:"
    echo " 1. Install an AUR helper first:"
    echo " sudo pacman -S --needed base-devel git"
    echo " git clone https://aur.archlinux.org/yay.git"
    echo " cd yay && makepkg -si"
    echo
    echo " 2. Then install swww:"
    echo " yay -S swww"
    echo
    read -p "Press Enter after installing swww to continue..."
fi

# Verify swww is installed

if ! command -v swww >/dev/null 2>&1; then
    echo "ERROR: swww is not installed. Cannot continue."
    exit 1
fi

# 4) Create ~/.local/bin if it doesn't exist

mkdir -p "$HOME/.local/bin"

# 5) Create the wallpaper toggle script

cat << 'EOF' > "$HOME/.local/bin/swww-wallpaper-toggle"
#!/usr/bin/env bash

set -euo pipefail

APP_NAME="Wallpaper Manager"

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

zen_question() {
    if command -v zenity >/dev/null 2>&1; then
        zenity --question --title="$APP_NAME" --text="$1"
        return $?
    else
        # No zenity, default to "yes"
        return 0
    fi
}

# 1) Check hyprctl

if ! command -v hyprctl >/dev/null 2>&1; then
    zen_err "hyprctl not found. Are you running Hyprland?"
    exit 1
fi

# 2) Initialize swww daemon if not running

if ! pgrep -x "swww-daemon" >/dev/null 2>&1; then
    echo "Starting swww daemon..."
    swww-daemon &
    sleep 1
fi

# 3) Get monitor list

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

# 4) Choose monitor (if more than one)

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

# 5) Choose image file

if ! command -v zenity >/dev/null 2>&1; then
    zen_err "Zenity is not installed but is required for file selection."
    exit 1
fi

IMAGE="$(zenity --file-selection \
    --filename="$HOME/Backgrounds/" \
    --title="$APP_NAME - Choose wallpaper" \
    --file-filter="Image files | *.png *.jpg *.jpeg *.webp *.gif *.bmp" \
    --file-filter="All files | *")" || exit 0

if [ -z "$IMAGE" ]; then
    # User cancelled
    exit 0
fi

if [ ! -f "$IMAGE" ]; then
    zen_err "Selected file does not exist:\n$IMAGE"
    exit 1
fi

# 6) Ask for transition effect (optional)

TRANS_TYPE="any"

if zen_question "Do you want to choose a specific transition effect?"; then
    # Show transition options
    TRANS_CHOICE=$(echo -e "any\nwipe\nleft\nright\ntop\nbottom\nwave\ncenter\ncircles\nrandom" | zenity --list \
        --title="$APP_NAME - Select transition" \
        --column="Transition Type" \
        --height=400 \
        --text="Choose a wallpaper transition effect:")
    
    if [ -n "${TRANS_CHOICE:-}" ]; then
        TRANS_TYPE="$TRANS_CHOICE"
    fi
fi

# 7) Set wallpaper with transition (high performance settings)

swww img "$IMAGE" \
    --transition-type "$TRANS_TYPE" \
    --transition-fps 144 \
    --transition-step 255

zen_info "Wallpaper set on $SELECTED_MON."

EOF

chmod +x "$HOME/.local/bin/swww-wallpaper-toggle"

# 6) Create a script for cycling through wallpapers (next background)

cat << 'EOF' > "$HOME/.local/bin/swww-next-wallpaper"
#!/usr/bin/env bash

set -euo pipefail

APP_NAME="Next Wallpaper"

# Use Backgrounds directory
WALLPAPER_DIR="$HOME/Backgrounds"

if [ ! -d "$WALLPAPER_DIR" ]; then
    echo "ERROR: Backgrounds directory not found at $WALLPAPER_DIR"
    exit 1
fi

# Cache file to track current wallpaper index
CACHE_FILE="$HOME/.cache/swww-current-wallpaper"
mkdir -p "$(dirname "$CACHE_FILE")"

# Get sorted list of all image files
WALLPAPERS=($(find "$WALLPAPER_DIR" -type f \( -iname "*.png" -o -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.webp" -o -iname "*.gif" -o -iname "*.bmp" \) | sort))

if [ ${#WALLPAPERS[@]} -eq 0 ]; then
    echo "ERROR: No wallpaper images found in $WALLPAPER_DIR"
    exit 1
fi

# Read current index or start at 0
CURRENT_INDEX=0
if [ -f "$CACHE_FILE" ]; then
    CURRENT_INDEX=$(cat "$CACHE_FILE")
fi

# Move to next wallpaper (loop back to 0 if at end)
NEXT_INDEX=$(( (CURRENT_INDEX + 1) % ${#WALLPAPERS[@]} ))

# Get the wallpaper path
NEXT_WALL="${WALLPAPERS[$NEXT_INDEX]}"

# Save new index
echo "$NEXT_INDEX" > "$CACHE_FILE"

# Initialize daemon if needed
if ! pgrep -x "swww-daemon" >/dev/null 2>&1; then
    swww-daemon &
    sleep 0.5
fi

# Set wallpaper with high performance transition settings
swww img "$NEXT_WALL" \
    --transition-type "any" \
    --transition-fps 144 \
    --transition-step 255

echo "Next wallpaper set ($((NEXT_INDEX + 1))/${#WALLPAPERS[@]}): $(basename "$NEXT_WALL")"

EOF

chmod +x "$HOME/.local/bin/swww-next-wallpaper"

# 6b) Create auto-cycle wallpaper script with timer (FIXED VERSION)

cat << 'EOF' > "$HOME/.local/bin/swww-auto-cycle"
#!/usr/bin/env bash

set -euo pipefail

APP_NAME="Auto Cycle Wallpaper"
PID_FILE="$HOME/.cache/swww-auto-cycle.pid"

# Function to show notification
show_notification() {
    local message="$1"
    if command -v notify-send >/dev/null 2>&1; then
        notify-send -u normal -t 3000 "$APP_NAME" "$message"
    elif command -v zenity >/dev/null 2>&1; then
        zenity --info --title="$APP_NAME" --text="$message" --timeout=3 2>/dev/null || true
    fi
    echo "$message"
}

# Check if already running
if [ -f "$PID_FILE" ]; then
    OLD_PID=$(cat "$PID_FILE")
    if kill -0 "$OLD_PID" 2>/dev/null; then
        # Process is running, kill it
        kill "$OLD_PID" 2>/dev/null || true
        sleep 0.5
        # Force kill if still running
        kill -9 "$OLD_PID" 2>/dev/null || true
        rm -f "$PID_FILE"
        show_notification "Wallpaper auto-cycle stopped."
        exit 0
    else
        # PID file exists but process is dead, clean up
        rm -f "$PID_FILE"
    fi
fi

# Ask for interval (in minutes)
INTERVAL=5
if command -v zenity >/dev/null 2>&1; then
    INTERVAL=$(zenity --entry \
        --title="$APP_NAME" \
        --text="Enter interval in minutes:" \
        --entry-text="5" 2>/dev/null) || exit 0
    
    # Validate input
    if ! [[ "$INTERVAL" =~ ^[0-9]+$ ]] || [ "$INTERVAL" -lt 1 ]; then
        if command -v zenity >/dev/null 2>&1; then
            zenity --error --title="$APP_NAME" --text="Invalid interval. Must be a positive number." 2>/dev/null || true
        fi
        exit 1
    fi
fi

# Convert minutes to seconds
SLEEP_SECONDS=$((INTERVAL * 60))

# Create the background script
cat > /tmp/swww-auto-cycle-worker.sh << 'WORKER_EOF'
#!/usr/bin/env bash
SLEEP_SECONDS="$1"
PID_FILE="$HOME/.cache/swww-auto-cycle.pid"

# Save PID
echo $$ > "$PID_FILE"

while true; do
    "$HOME/.local/bin/swww-next-wallpaper" 2>&1 | logger -t swww-auto-cycle
    sleep "$SLEEP_SECONDS"
done
WORKER_EOF

chmod +x /tmp/swww-auto-cycle-worker.sh

# Start the worker in background
nohup /tmp/swww-auto-cycle-worker.sh "$SLEEP_SECONDS" >/dev/null 2>&1 &

# Wait a moment to ensure PID is written
sleep 0.5

show_notification "Auto-cycle started. Changing wallpaper every $INTERVAL minute(s)."

EOF

chmod +x "$HOME/.local/bin/swww-auto-cycle"

# 7) Create a script for random wallpaper from Backgrounds

cat << 'EOF' > "$HOME/.local/bin/swww-random-wallpaper"
#!/usr/bin/env bash

set -euo pipefail

APP_NAME="Random Wallpaper"

# Use Backgrounds directory
WALLPAPER_DIR="$HOME/Backgrounds"

if [ ! -d "$WALLPAPER_DIR" ]; then
    echo "ERROR: Backgrounds directory not found at $WALLPAPER_DIR"
    exit 1
fi

# Find all image files and pick a random one
RANDOM_WALL=$(find "$WALLPAPER_DIR" -type f \( -iname "*.png" -o -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.webp" -o -iname "*.gif" -o -iname "*.bmp" \) | shuf -n 1)

if [ -z "$RANDOM_WALL" ]; then
    echo "ERROR: No wallpaper images found in $WALLPAPER_DIR"
    exit 1
fi

# Initialize daemon if needed
if ! pgrep -x "swww-daemon" >/dev/null 2>&1; then
    swww-daemon &
    sleep 0.5
fi

# Set wallpaper with high performance transition settings
swww img "$RANDOM_WALL" \
    --transition-type "any" \
    --transition-fps 144 \
    --transition-step 255

echo "Random wallpaper set: $(basename "$RANDOM_WALL")"

EOF

chmod +x "$HOME/.local/bin/swww-random-wallpaper"

# 8) Create desktop entries for app menu

mkdir -p "$HOME/.local/share/applications"

cat << EOF > "$HOME/.local/share/applications/swww-wallpaper-toggle.desktop"
[Desktop Entry]
Version=1.0
Type=Application
Name=Wallpaper Manager
Comment=Choose and apply wallpaper with swww
Exec=$HOME/.local/bin/swww-wallpaper-toggle
Icon=preferences-desktop-wallpaper
Terminal=false
Categories=Utility;Settings;DesktopSettings;
Keywords=wallpaper;background;image;swww;
EOF

cat << EOF > "$HOME/.local/share/applications/swww-next-wallpaper.desktop"
[Desktop Entry]
Version=1.0
Type=Application
Name=Next Wallpaper
Comment=Cycle to next wallpaper from Backgrounds
Exec=$HOME/.local/bin/swww-next-wallpaper
Icon=go-next
Terminal=false
Categories=Utility;Settings;DesktopSettings;
Keywords=wallpaper;background;next;cycle;swww;
EOF

cat << EOF > "$HOME/.local/share/applications/swww-auto-cycle.desktop"
[Desktop Entry]
Version=1.0
Type=Application
Name=Auto-Cycle Wallpaper
Comment=Automatically cycle through wallpapers at interval
Exec=$HOME/.local/bin/swww-auto-cycle
Icon=media-playlist-repeat
Terminal=false
Categories=Utility;Settings;DesktopSettings;
Keywords=wallpaper;background;auto;cycle;timer;swww;
EOF

cat << EOF > "$HOME/.local/share/applications/swww-random-wallpaper.desktop"
[Desktop Entry]
Version=1.0
Type=Application
Name=Random Wallpaper
Comment=Set a random wallpaper from Backgrounds
Exec=$HOME/.local/bin/swww-random-wallpaper
Icon=preferences-desktop-wallpaper
Terminal=false
Categories=Utility;Settings;DesktopSettings;
Keywords=wallpaper;background;random;swww;
EOF

echo

echo "=== Install complete ==="

echo

echo "✓ Wallpaper Manager has been added to your application menu"
echo " Search for 'Wallpaper Manager', 'Next Wallpaper', 'Auto-Cycle Wallpaper', or 'Random Wallpaper' in your app launcher"

# Check if ~/.local/bin is in PATH

if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
    echo
    echo "⚠️ NOTE: ~/.local/bin is not in your PATH."
    echo "Add this to your ~/.bashrc or ~/.zshrc:"
    echo
    echo " export PATH=\"\$HOME/.local/bin:\$PATH\""
    echo
    echo "Then reload your shell with: source ~/.bashrc"
    echo
    echo "For now, run with full path:"
    echo " ~/.local/bin/swww-wallpaper-toggle"
else
    echo
    echo "Run any of these commands to manage your wallpaper:"
    echo
    echo " swww-wallpaper-toggle     # Choose wallpaper manually"
    echo " swww-next-wallpaper       # Cycle to next wallpaper"
    echo " swww-auto-cycle           # Auto-cycle wallpapers with timer"
    echo " swww-random-wallpaper     # Set random wallpaper"
fi

echo

echo "Recommended Hyprland keybinds (add to your hyprland.conf):"

echo

echo " # Manual wallpaper selection"

echo " bind = SUPER, W, exec, ~/.local/bin/swww-wallpaper-toggle"

echo

echo " # Next wallpaper (cycle through)"

echo " bind = SUPER CTRL, W, exec, ~/.local/bin/swww-next-wallpaper"

echo

echo " # Toggle auto-cycle on/off"

echo " bind = SUPER ALT, W, exec, ~/.local/bin/swww-auto-cycle"

echo

echo " # Random wallpaper"

echo " bind = SUPER SHIFT, W, exec, ~/.local/bin/swww-random-wallpaper"

echo

echo "=== High Performance Transition Settings ==="

echo "FPS: 144 | Step: 255 | Type: any (random)"

echo

echo "Wallpapers are loaded from: ~/Backgrounds"

echo