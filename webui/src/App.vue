<template>
  <div>
    <h1>OTA WebView Prototype</h1>

    <div class="card">
      <h2>Scanner Demo</h2>
      <button @click="activateScanner" class="scanner-button">
        📷 Scan QR/Barcode
      </button>

      <div v-if="lastScanResult" class="scan-result">
        <h3>Last Scan Result:</h3>
        <p>{{ lastScanResult }}</p>
      </div>
    </div>

    <div class="card">
      <h2>Native Bridge Test</h2>
      <button @click="testNativeBridge">Test Native Dialog</button>
      <button @click="getDeviceInfo">Get Device Info</button>
    </div>

    <div class="card">
      <h2>🔄 OTA Update</h2>
      <button @click="checkForUpdate" class="update-button">
        Check for Updates
      </button>
      <div v-if="updateStatus" class="update-status" :class="updateStatusClass">
        {{ updateStatus }}
      </div>
    </div>

    <div v-if="bridgeMessages.length > 0" class="messages">
      <h3>Bridge Messages:</h3>
      <ul>
        <li v-for="(msg, index) in bridgeMessages" :key="index">
          {{ msg }}
        </li>
      </ul>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, onUnmounted } from "vue";

const lastScanResult = ref<string>("");
const bridgeMessages = ref<string[]>([]);
const updateStatus = ref<string>("");
const updateStatusClass = ref<string>("");

const activateScanner = () => {
  if (window.NativeBridgeChannel) {
    try {
      const message = JSON.stringify({
        type: "scanner",
        action: "open",
      });
      window.NativeBridgeChannel.postMessage(message);
      addBridgeMessage("Sent: Open scanner request");
    } catch (error) {
      console.error("Failed to call native bridge:", error);
      addBridgeMessage("Error: Native bridge not available");
    }
  } else {
    addBridgeMessage("Error: NativeBridgeChannel not found");
    console.warn("NativeBridgeChannel not available");
  }
};

const testNativeBridge = () => {
  if (window.NativeBridgeChannel) {
    try {
      const message = JSON.stringify({
        type: "showDialog",
        message: "Hello from VueJS WebView!",
      });
      window.NativeBridgeChannel.postMessage(message);
      addBridgeMessage("Sent: Test dialog request");
    } catch (error) {
      console.error("Failed to call native bridge:", error);
    }
  } else {
    console.warn("NativeBridgeChannel not available");
  }
};

const getDeviceInfo = () => {
  if (window.NativeBridgeChannel) {
    try {
      const message = JSON.stringify({
        type: "getDeviceInfo",
      });
      window.NativeBridgeChannel.postMessage(message);
      addBridgeMessage("Sent: Get device info request");
    } catch (error) {
      console.error("Failed to call native bridge:", error);
    }
  } else {
    console.warn("NativeBridgeChannel not available");
  }
};

const checkForUpdate = () => {
  if (window.NativeBridgeChannel) {
    try {
      updateStatus.value = "⏳ Checking for updates...";
      updateStatusClass.value = "checking";

      const message = JSON.stringify({
        type: "checkUpdate",
      });
      window.NativeBridgeChannel.postMessage(message);
      addBridgeMessage("Sent: Check for update request");

      // Simulate checking (will be replaced by actual Flutter response)
      setTimeout(() => {
        updateStatus.value =
          "✅ Update check initiated! Watch the app restart.";
        updateStatusClass.value = "success";
      }, 1000);
    } catch (error) {
      console.error("Failed to call native bridge:", error);
      updateStatus.value = "❌ Error checking for updates";
      updateStatusClass.value = "error";
    }
  } else {
    updateStatus.value = "❌ Native bridge not available";
    updateStatusClass.value = "error";
    console.warn("NativeBridgeChannel not available");
  }
};

const addBridgeMessage = (msg: string) => {
  bridgeMessages.value.unshift(`[${new Date().toLocaleTimeString()}] ${msg}`);
  if (bridgeMessages.value.length > 10) {
    bridgeMessages.value.pop();
  }
};

const handleScanResult = (event: Event) => {
  const customEvent = event as CustomEvent<string>;
  lastScanResult.value = customEvent.detail;
  addBridgeMessage(`Received scan result: ${customEvent.detail}`);
};

const handleFlutterMessage = (event: Event) => {
  const customEvent = event as CustomEvent<any>;
  const payload = customEvent.detail;

  if (payload.type === "result" && payload.data) {
    // Format device info or other data nicely
    const dataStr =
      typeof payload.data === "object"
        ? JSON.stringify(payload.data, null, 2)
        : String(payload.data);
    addBridgeMessage(`Received from Flutter: ${dataStr}`);
  } else {
    addBridgeMessage(`Received: ${JSON.stringify(payload)}`);
  }
};

onMounted(() => {
  window.addEventListener("scan-result", handleScanResult);
  window.addEventListener("flutter-message", handleFlutterMessage);
  addBridgeMessage("Vue app mounted and ready");
});

onUnmounted(() => {
  window.removeEventListener("scan-result", handleScanResult);
  window.removeEventListener("flutter-message", handleFlutterMessage);
});
</script>

<style scoped>
.card {
  background-color: rgba(255, 255, 255, 0.05);
  border-radius: 8px;
  margin: 20px 0;
  padding: 20px;
}

.scanner-button {
  font-size: 1.2em;
  padding: 1em 2em;
  background-color: #42b883;
  color: white;
  border: none;
}

.scanner-button:hover {
  background-color: #359268;
  border-color: #42b883;
}

.update-button {
  font-size: 1.1em;
  padding: 0.8em 1.8em;
  background: linear-gradient(135deg, #7b2ff7 0%, #f107a3 100%);
  color: white;
  border: none;
  font-weight: 600;
}

.update-button:hover {
  background: linear-gradient(135deg, #6a1fd6 0%, #d10692 100%);
  box-shadow: 0 6px 20px rgba(123, 47, 247, 0.5);
  transform: translateY(-2px);
}

.update-status {
  margin-top: 15px;
  padding: 12px;
  border-radius: 6px;
  font-weight: 500;
  text-align: center;
  animation: fadeIn 0.3s ease;
}

.update-status.checking {
  background: linear-gradient(
    135deg,
    rgba(0, 212, 255, 0.2) 0%,
    rgba(123, 47, 247, 0.2) 100%
  );
  border: 1px solid #00d4ff;
  color: #00d4ff;
}

.update-status.success {
  background: linear-gradient(
    135deg,
    rgba(66, 184, 131, 0.2) 0%,
    rgba(0, 212, 255, 0.2) 100%
  );
  border: 1px solid #42b883;
  color: #42b883;
}

.update-status.error {
  background: linear-gradient(
    135deg,
    rgba(255, 82, 82, 0.2) 0%,
    rgba(247, 47, 123, 0.2) 100%
  );
  border: 1px solid #ff5252;
  color: #ff5252;
}

@keyframes fadeIn {
  from {
    opacity: 0;
    transform: translateY(-10px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

button {
  margin: 10px;
}

.scan-result {
  margin-top: 20px;
  padding: 15px;
  background-color: rgba(66, 184, 131, 0.1);
  border-radius: 6px;
  border: 2px solid #42b883;
}

.scan-result h3 {
  margin-top: 0;
  color: #42b883;
}

.scan-result p {
  font-family: monospace;
  font-size: 1.1em;
  word-break: break-all;
}

.messages {
  margin-top: 30px;
  text-align: left;
}

.messages ul {
  list-style-type: none;
  padding: 0;
  max-height: 300px;
  overflow-y: auto;
}

.messages li {
  padding: 8px;
  margin: 5px 0;
  background-color: rgba(255, 255, 255, 0.05);
  border-radius: 4px;
  font-family: monospace;
  font-size: 0.9em;
}
</style>
