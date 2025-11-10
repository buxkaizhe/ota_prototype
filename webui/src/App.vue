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
