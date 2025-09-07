#!/bin/bash

# Audio Output Toggle Installer (Fixed for sudo)
# Usage: sudo ./install.sh [custom_install_dir]

echo "🔧 Installing Audio Output Toggle..."

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo "❌ Please run with sudo to install system-wide"
    echo "Usage: sudo ./install.sh [custom_install_dir]"
    exit 1
fi

# Default install directory
INSTALL_DIR="/usr/local/bin"

# Allow custom install dir
if [ -n "$1" ]; then
    INSTALL_DIR="$1"
    echo "📁 Using custom install directory: $INSTALL_DIR"
fi

# Determine real user and home directory
if [ -n "$SUDO_USER" ]; then
    REAL_USER="$SUDO_USER"
    USER_HOME=$(eval echo "~$REAL_USER")
else
    REAL_USER=$(whoami)
    USER_HOME=$HOME
fi

echo "👤 Installing for user: $REAL_USER"
echo "🏠 User home directory: $USER_HOME"

# Create install directory if needed
if [ ! -d "$INSTALL_DIR" ]; then
    echo "📂 Creating install directory: $INSTALL_DIR"
    mkdir -p "$INSTALL_DIR"
fi

# Check write permissions
if [ ! -w "$INSTALL_DIR" ]; then
    echo "❌ Cannot write to $INSTALL_DIR"
    exit 1
fi

# Variables
SCRIPT_NAME="audio_output_toggle"
SCRIPT_PATH="$INSTALL_DIR/$SCRIPT_NAME"
DESKTOP_FILE="$USER_HOME/.local/share/applications/$SCRIPT_NAME.desktop"

# Create the audio toggle script
cat > "$SCRIPT_PATH" << 'EOF'
#!/bin/bash

# Get all available sinks
mapfile -t all_sinks < <(pactl list short sinks | awk '{print $2}')

if [[ ${#all_sinks[@]} -eq 0 ]]; then
    echo "❌ No audio sinks found!"
    exit 1
elif [[ ${#all_sinks[@]} -eq 1 ]]; then
    echo "ℹ️  Only one audio output available: ${all_sinks[0]}"
    pactl set-default-sink "${all_sinks[0]}"
    exit 0
fi

# Get current sink
current_sink=$(pactl get-default-sink)

# Find current index
current_index=-1
for i in "${!all_sinks[@]}"; do
    if [[ "${all_sinks[$i]}" == "$current_sink" ]]; then
        current_index=$i
        break
    fi
done

# Switch to next sink (cycle back to 0 if at end)
next_index=$(( (current_index + 1) % ${#all_sinks[@]} ))
next_sink="${all_sinks[$next_index]}"

pactl set-default-sink "$next_sink"

# Display friendly name based on sink type
if [[ $next_sink == *"bluez_output"* ]]; then
    echo "🎵 Switched to: Bluetooth Audio"
elif [[ $next_sink == *"analog-stereo"* ]] || [[ $next_sink == *"analog"* ]]; then
    echo "🎧 Switched to: Headphones (3.5mm jack)"
elif [[ $next_sink == *"hdmi"* ]] && [[ $next_sink == *"S2421H"* ]]; then
    echo "🔊 Switched to: HDMI Monitor (DELL S2421H)"
elif [[ $next_sink == *"hdmi"* ]]; then
    echo "🔊 Switched to: HDMI Audio"
elif [[ $next_sink == *"usb"* ]]; then
    echo "🔌 Switched to: USB Audio"
else
    device_name=$(echo "$next_sink" | sed 's/.*\.\([^.]*\)$/\1/' | sed 's/_/ /g')
    echo "🔄 Switched to: $device_name"
fi

# Move audio streams
pactl list short sink-inputs | while read stream; do
    streamId=$(echo $stream | cut '-d ' -f1)
    if [[ -n $streamId ]]; then
        pactl move-sink-input "$streamId" "$next_sink" 2>/dev/null
    fi
done
EOF

# Make script executable
chmod +x "$SCRIPT_PATH"

# Create desktop file as the real user (not root)
sudo -u "$REAL_USER" bash << EOF
# Create applications directory
mkdir -p "$USER_HOME/.local/share/applications"

# Create desktop entry
cat > "$DESKTOP_FILE" << 'DESKTOP_EOF'
[Desktop Entry]
Name=Audio Output Toggle
Comment=Switch between audio output devices
Exec=audio_output_toggle
Icon=audio-headphones
Type=Application
Terminal=false
StartupNotify=false
Categories=AudioVideo;Audio;
DESKTOP_EOF

# Update desktop database
update-desktop-database "$USER_HOME/.local/share/applications" 2>/dev/null
EOF

echo "✅ Installation complete!"
echo ""
echo "📍 Script installed to: $SCRIPT_PATH"
echo "🖥️  Desktop shortcut created at: $DESKTOP_FILE"
echo "👤 Desktop file owned by: $REAL_USER"
echo ""
echo "🚀 Usage Options:"
echo "   • Terminal: audio_output_toggle"
echo "   • GUI: Search 'Audio Output Toggle' in Application Launcher"
echo "   • Taskbar: Pin 'Audio Output Toggle' to Task Manager"
