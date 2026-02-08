#!/bin/bash

# Weather script for Waybar using wttr.in
# Returns JSON format for Waybar

# Cache file
CACHE_FILE="/tmp/waybar-weather.json"
CACHE_TIME=3600 # 1 hour

# Check if cache exists and is fresh
if [ -f "$CACHE_FILE" ]; then
    if [ $(($(date +%s) - $(date +%s -r "$CACHE_FILE"))) -lt $CACHE_TIME ]; then
        cat "$CACHE_FILE"
        exit 0
    fi
fi

# Fetch weather
# format=1: 🌦 +19°C
# format=3: location: 🌦 +19°C
# format=4: location: 🌦 +19°C wind: 10km/h
# using format "%c+%t" for icon + temp
TEXT=$(curl -s "wttr.in/?format=%c+%t")
TOOLTIP=$(curl -s "wttr.in/?format=%l:+%C+%t+(%f)+%w+%h+%m")

if [ -z "$TEXT" ]; then
    echo "{\"text\": \"N/A\", \"tooltip\": \"Weather unavailable\"}"
    exit 1
fi

# Create JSON
# Escape quotes in tooltip just in case
TOOLTIP=${TOOLTIP//\"/\\\"}

JSON="{\"text\": \"$TEXT\", \"tooltip\": \"$TOOLTIP\"}"

echo "$JSON" > "$CACHE_FILE"
echo "$JSON"
