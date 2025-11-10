# OTA WebView Hybrid App - Quick Start Guide

## 🚀 Quick Start (5 minutes)

### Step 1: Build VueJS Web App

```bash
cd webui
npm install
npm run build
cd ..
```

### Step 2: Setup Flutter App

```bash
cd flutter_app
flutter pub get
cd ..
```

### Step 3: Run Build Script

```bash
chmod +x build.sh
./build.sh
```

### Step 4: Start Backend Server

```bash
cd backend
npm install
npm run dev
```

Leave this terminal running.

### Step 5: Run Flutter App (New Terminal)

```bash
cd flutter_app
flutter run
```

## 🎯 Test the Features

### 1. Test Scanner

1. Click "📷 Scan QR/Barcode" button in the app
2. Point camera at a QR code or barcode
3. See the result displayed in the UI

### 2. Test Native Bridge

1. Click "Test Native Dialog" → See native alert
2. Click "Get Device Info" → See device info in message log

### 3. Test OTA Update

1. Modify `webui/src/App.vue` (change button text)
2. Run:
   ```bash
   cd webui
   npm run build
   cp -r dist/* ../backend/assets/
   ```
3. Edit `backend/assets/version.json` - change version to "1.0.1"
4. Restart the Flutter app
5. Watch the splash screen download the update
6. See your changes!

## 📱 Platform-Specific Notes

### Android Emulator

OTA URL is already set to: `http://10.0.2.2:3000`

### iOS Simulator

OTA URL is already set to: `http://localhost:3000`

### Physical Device

Edit `flutter_app/lib/services/ota_service.dart`:

```dart
static const String _updateUrlBase = 'http://192.168.X.X:3000';
```

Replace `192.168.X.X` with your computer's local IP address.

Find your IP:

- **macOS:** `ifconfig | grep "inet " | grep -v 127.0.0.1`
- **Linux:** `ip addr show | grep "inet " | grep -v 127.0.0.1`
- **Windows:** `ipconfig` (look for IPv4 Address)

## 🔍 Verify Everything Works

After running the app, you should see:

1. ✅ Splash screen checking for updates
2. ✅ WebView loads with VueJS UI
3. ✅ Three buttons visible
4. ✅ Scanner button opens camera
5. ✅ Bridge messages logged at bottom

## 🐛 Common Issues

### "NativeBridgeChannel not found"

- This is normal in browser preview
- Run in Flutter app to see it work

### Scanner not working on emulator

- Camera requires physical device
- Use physical device for full testing

### Backend connection fails

- Check backend server is running (`npm run dev` in backend folder)
- Verify correct IP/URL for your platform
- Check firewall settings

## 📖 Next Steps

Read the full `README.md` for:

- Architecture details
- How OTA updates work
- Bridge communication patterns
- Troubleshooting guide
