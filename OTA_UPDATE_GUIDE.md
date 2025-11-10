# 🚀 OTA Update Testing Guide

## Step-by-Step: Test the OTA Update Feature

### 📋 Prerequisites

- ✅ Backend server running on port 3000
- ✅ Flutter app installed on device/emulator
- ✅ Initial version of webui deployed

---

## 🎯 How to Trigger an OTA Update

### Step 1: Make Changes to the Web UI

Edit any file in the `webui/` directory

---

### Step 2: Build and Deploy

Simply run the build script from the project root:

```bash
./build.sh
```

**If you get a permission error, make it executable first:**

```bash
chmod +x build.sh
sh ./build.sh
```

This will:

- ✅ Build the Vue app to `dist/`
- ✅ Generate `version.json` with new version number (timestamp-based)
- ✅ Copy assets to Flutter app folder
- ✅ Copy assets to backend server

**Important:** The backend server must be running! If not:

```bash
cd backend
pnpm run dev
```

---

### Step 3: Restart the Flutter App

**Option A: Close and Reopen**

- Fully close the Flutter app
- Reopen it

**Option B: Hot Restart** (during development)

```bash
# In Flutter project
flutter run
# Then press 'R' for hot restart
```

---

### Step 4: Watch the Magic! ✨

When the app launches, you'll see:

1. **Splash Screen** with "Checking for updates..."
2. **Download Progress** showing percentage
3. **Success Message** "Update complete!"
4. **WebView Loads** with your NEW changes!

---

## 🔍 Verify the Update

### Check Logs (Terminal)

```
flutter: Current version: 2025.11.10.1510
flutter: Remote version: 2025.11.10.1520  ← New version!
flutter: Downloaded: assets/index-xyz.css
flutter: Downloaded: assets/index-xyz.js
flutter: Downloaded: index.html
flutter: Update completed successfully to version 2025.11.10.1520
```

### Check in App

- New colors should appear (gradient blue/purple theme)
- Any text changes you made should be visible
- Bridge messages show the update happened

---

## 📊 Version Management

### Current Version Storage

- Stored in: `SharedPreferences` (Flutter)
- Key: `webui_version`
- Format: `YYYY.MM.DD.HHMM`

### Version Check Logic

```dart
// In ota_service.dart
final remoteVersion = await http.get('http://localhost:3000/version.json');
if (remoteVersion != currentVersion) {
  // Download update!
}
```

---

## 🛠️ Manual Version Control

If you want to manually set versions:

```bash
# Edit backend/assets/version.json
{
  "version": "2.0.0",  ← Change this
  "timestamp": "2025-11-10T15:30:00.000Z",
  "files": [...]
}
```

---

## ⚡ Quick Update Command

Just run the build script from the project root:

```bash
./build.sh
```

The script handles everything:

- 📦 Builds the web app
- 🏷️ Generates version number
- 📋 Copies to Flutter assets
- 🚀 Deploys to backend server

Then restart your Flutter app to see the changes!

---

## 🐛 Troubleshooting

### Update Not Detected

- ✅ Check backend server is running
- ✅ Verify version in `backend/assets/version.json` changed
- ✅ Check network connectivity
- ✅ Look at Flutter logs for errors

### Download Fails

- ✅ Ensure all files listed in `version.json` exist in `backend/assets/`
- ✅ Check file paths are correct (relative to assets folder)

### WebView Shows Old Version

- ✅ Clear app data (Settings → Apps → Your App → Clear Data)
- ✅ Check the local server is serving from Documents directory
- ✅ Look for "Using downloaded assets" in logs

---

## 🎯 Current Test Scenario

**Before Update:**

- Original theme (dark gray background)
- Green scanner button

**After Update:**

- New gradient theme (blue/purple)
- Cyan scanner button with glow effect
- Modern gradient cards

**Try it now!** Just run the build commands and restart the app! 🚀
