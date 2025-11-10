# OTA WebView Hybrid App Prototype (VueJS + Flutter + Typescript + Native Bridge)

## Overview

Build a prototype system where a Flutter app uses a WebView to render a VueJS-based UI, stored and served from local device assets but updatable OTA (Over The Air) without app store updates. The app will check for updates at launch, download new assets if available, and support a JavaScript-to-Flutter native bridge (bi-directional communication).

---

## Core Components

### 1. **VueJS Web App**

- **Build:** Create the app in `/webui` using VueJS, Typescript.
- **Output:** Configure build for static assets (index.html, main.js, styles.css, etc).
- **Add JS bridge:** In your code, expose a function for native interaction, e.g. use `window.NativeBridgeChannel.postMessage(<payload>)`.
- **Scanner Example:** Add a button in VueJS that requests the Flutter app to show a camera/scanner preview and send the scan result to JS.

```html
<!-- Scanner Button Example (Vue SFC template) -->
<button @click="activateScanner">Scan QR/Barcode</button>
<script lang="ts">
  export default {
    methods: {
      activateScanner() {
        // Sends a request to Flutter to show scanner preview
        window.NativeBridgeChannel.postMessage(
          JSON.stringify({ type: "scanner", action: "open" })
        );
      },
    },
  };
</script>
```

### 2. **Flutter App**

- **Local Asset Loader:** Bundle the latest web assets inside the initial app package.
- **WebView Integration:** Use [webview_flutter](https://pub.dev/packages/webview_flutter) to load assets from local storage, possibly via a local HTTP server.
- **JS-Native Bridge:** Register a `JavascriptChannel` on Flutter side for JS -> Flutter calls.
- **Scanner Preview Example:**
  - Listen for `'scanner'` type messages.
  - Use [mobile_scanner](https://pub.dev/packages/mobile_scanner) or [qr_code_scanner](https://pub.dev/packages/qr_code_scanner) to overlay a scanner preview (using modal, overlay, etc).
  - On scan, send the result back to the WebView’s JS context.
  - Optionally pause/resume scanner from JS messages.

```dart
// Flutter: Listen for JS scanner call in JavascriptChannel
JavascriptChannel(
  name: 'NativeBridgeChannel',
  onMessageReceived: (JavascriptMessage msg) async {
    final payload = jsonDecode(msg.message);
    if (payload['type'] == 'scanner' && payload['action'] == 'open') {
      // Show scanner preview (e.g., via a modal dialog with MobileScanner widget)
      final code = await showScannerOverlay(context);
      // Send code result to JS
      if (code != null) {
        controller.runJavaScript("window.onFlutterScanResult('${code}')");
      }
    }
  }
)
```

> Use a modal/overlay for the scanner view so your WebView stays active.

### 3. **Typescript Bridge Logic**

- **Backend Check:** On startup, Flutter queries a remote endpoint for asset versions.
- **If update available:** Download and replace local assets safely. Trigger asset reload in WebView.
- **Expose Native Functions:** Sample: showDialog, getDeviceInfo, performNativeAction, openScanner.

### 4. **Native Functions (Flutter)**

- **Accessible via JS Bridge:** Implement as Dart functions that receive messages from JS via the bridge.
- **Example:** Trigger scanner, return scanned text/QR/barcode back to JS.

---

## Prototype To-Do Checklist

### [ ] 1. **Design VueJS/Typescript Web App**

- [ ] Basic page with a scanner trigger button.
- [ ] JS bridge for native interaction.
- [ ] Listen for scan results via global JS function (window.onFlutterScanResult).

### [ ] 2. **Bundle & Serve Local Assets**

- [ ] Configure Flutter build to include web assets.
- [ ] Serve assets via HttpServer or asset loader.

### [ ] 3. **Implement OTA Update Flow**

- [ ] Check backend asset version at launch.
- [ ] Download and atomically replace if new.
- [ ] Reload asset in WebView.

### [ ] 4. **Wire Up WebView and JS-Native Bridge**

- [ ] Set up webview_flutter and local asset URL.
- [ ] Register Dart `JavascriptChannel` for communication.

### [ ] 5. **Demo Native Callback**

- [ ] VueJS: button triggers scanner.
- [ ] Flutter: show scanner, send result to JS.

### [ ] 6. **Testing**

- [ ] End-to-end test for update, bridging, scanner result pass-through.

---

## Example Bridge Payloads

- **JS -> Flutter:**
  ```js
  window.NativeBridgeChannel.postMessage(
    JSON.stringify({ type: "showDialog", message: "Hello from web!" })
  );
  window.NativeBridgeChannel.postMessage(
    JSON.stringify({ type: "scanner", action: "open" })
  );
  ```
- **Flutter -> JS:**
  ```dart
  controller.runJavaScript("window.onFlutterMessage({type: 'result', data: 'Some device info'})");
  controller.runJavaScript("window.onFlutterScanResult('<scanned code/data>')");
  ```

---

## Backend Example

_A minimal backend for asset version checking and asset delivery:_

**Directory Structure:**

- `/assets/latest/index.html`
- `/assets/latest/main.js`
- `/assets/latest/styles.css`
- `/assets/version.json`

**version.json Example:**

```json
{
  "version": "1.1.0",
  "files": ["index.html", "main.js", "styles.css"]
}
```

**Sample Express.js Server (TypeScript):**

```typescript
import express from "express";
import path from "path";
const app = express();
const assetsDir = path.join(__dirname, "assets", "latest");

app.get("/version.json", (_req, res) => {
  res.sendFile(path.join(assetsDir, "version.json"));
});

app.get("/:file", (req, res) => {
  res.sendFile(path.join(assetsDir, req.params.file));
});

app.listen(3000, () => console.log("Asset update server running on port 3000"));
```

- On Flutter app start, request `/version.json` to check latest version.
- If newer than local, GET files and overwrite locally.

---

## References

- [webview_flutter](https://pub.dev/packages/webview_flutter)
- [mobile_scanner](https://pub.dev/packages/mobile_scanner)
- [qr_code_scanner](https://pub.dev/packages/qr_code_scanner)
- [VueJS TS Docs](https://vuejs.org/guide/typescript/overview.html)
- [Dart HttpServer Docs](https://api.flutter.dev/flutter/dart-io/HttpServer-class.html)

---
