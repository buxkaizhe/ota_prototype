import { createApp } from "vue";
import "./style.css";
import App from "./App.vue";

// Initialize native bridge listeners
window.onFlutterMessage = (payload: any) => {
  console.log("Received message from Flutter:", payload);
  // Dispatch event so UI can display it
  window.dispatchEvent(new CustomEvent("flutter-message", { detail: payload }));
  // Handle various message types from Flutter
  if (payload.type === "result") {
    console.log("Flutter result:", payload.data);
  }
};

window.onFlutterScanResult = (code: string) => {
  console.log("Scan result from Flutter:", code);
  // Dispatch custom event for components to listen to
  window.dispatchEvent(new CustomEvent("scan-result", { detail: code }));
};

createApp(App).mount("#app");
