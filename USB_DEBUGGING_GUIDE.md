# USB Debugging Troubleshooting Guide

## Prerequisites

1. **Enable USB Debugging on Android Device:**
   - Go to `Settings` > `About phone`
   - Tap `Build number` 7 times to enable Developer options
   - Go back to `Settings` > `Developer options`
   - Enable `USB debugging`
   - Enable `Install via USB`
   - Enable `USB debugging (Security settings)` if available

## Common Solutions

### 1. USB Cable Issues

- Try a different USB cable (data cable, not charging-only)
- Use USB-A to USB-C or USB-A to Micro-USB cable
- Avoid USB hubs, connect directly to computer

### 2. USB Connection Mode

- On your Android device, when connected:
  - Pull down notification panel
  - Look for "USB" notification
  - Change to "File Transfer" or "MTP" mode
  - Some devices need "PTP" mode

### 3. Driver Issues (Windows)

- Install Google USB Driver:
  - Open Android Studio
  - Go to SDK Manager
  - SDK Tools tab
  - Check "Google USB Driver"
  - Click Apply

### 4. ADB Commands to Try

```bash
# Kill and restart ADB
adb kill-server
adb start-server

# Check devices
adb devices

# If device shows as "unauthorized"
adb kill-server
adb start-server
# Check device for authorization popup and click "Always allow"
```

### 5. Windows Device Manager

- Open Device Manager
- Look for "Android Device" or device name
- If you see yellow warning or "Unknown device":
  - Right-click > Update driver
  - Browse my computer for drivers
  - Point to Android SDK platform-tools folder

### 6. Alternative: Wireless Debugging (Android 11+)

- Enable "Wireless debugging" in Developer options
- Use `adb pair` and `adb connect` commands

### 7. Flutter Doctor

Run `flutter doctor` to check for issues:

```bash
flutter doctor -v
```

## Testing Steps

1. Connect device via USB
2. Enable USB debugging
3. Run: `adb devices`
4. Should show: `device_id    device`
5. Run: `flutter devices`
6. Your device should appear in the list

## Common Device Status Messages

- `device` - Ready to use
- `unauthorized` - Need to allow USB debugging on device
- `offline` - Device not responding, try restarting both devices
- No devices - Check cable, drivers, USB debugging

## If Nothing Works

1. Try different USB port
2. Restart both computer and phone
3. Use Android Studio to test ADB connection
4. Consider using Android emulator instead
5. Use Chrome browser for web testing
