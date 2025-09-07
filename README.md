# CachyOS Utilities

🚀 A collection of productivity scripts and utilities specifically tested for CachyOS Linux

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![CachyOS](https://img.shields.io/badge/Tested_on-CachyOS-blue.svg)](https://cachyos.org/)
[![KDE Plasma](https://img.shields.io/badge/Desktop-KDE_Plasma-blue.svg)](https://kde.org/)

## 🎯 What is this?

This repository contains battle-tested scripts and utilities designed to enhance your CachyOS experience. Each tool has been developed and tested on CachyOS with KDE Plasma, solving real workflow challenges.

## 🛠️ Available Utilities

### Audio Management
- **[Audio Output Toggle](scripts/audio/)** - Quickly switch between headphones, HDMI, and Bluetooth audio with KDE taskbar integration


## 🚀 Quick Start
### Audio Output Toggle
Switch between all your audio devices instantly:
```
curl -sSL https://raw.githubusercontent.com/anupam-s/cachyos-utilities/main/scripts/audio/audio_output_toggle_installer.sh | sudo bash
```
After installation:
- **Terminal**: `audio_output_toggle`
- **GUI**: Search "Audio Output Toggle" in Application Launcher
- **Taskbar**: Pin to Task Manager for one-click switching

## ✨ Features

### 🎧 Audio Output Toggle
- 🔄 **Instant switching** - Cycle through headphones, HDMI, Bluetooth
- 🖱️ **KDE taskbar integration** - One-click button
- 🎵 **Smart detection** - Friendly device names (🎧 Headphones, 🔊 Monitor, 🎵 Bluetooth)
- 📱 **Stream migration** - Automatically moves playing audio


## 📋 Requirements

- **OS**: CachyOS Linux (primary testing platform)
- **Desktop**: KDE Plasma (recommended for taskbar integration)
- **Audio**: PulseAudio or PipeWire
- **Shell**: Bash

*Note: Should work on most Arch-based distributions*
