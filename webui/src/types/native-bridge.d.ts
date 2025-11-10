// Native Bridge Type Definitions
interface NativeBridgeMessage {
  type: string;
  action?: string;
  message?: string;
  data?: any;
}

interface NativeBridgeChannel {
  postMessage(message: string): void;
}

// Extend Window interface for TypeScript
declare global {
  interface Window {
    NativeBridgeChannel: NativeBridgeChannel;
    onFlutterMessage?: (payload: any) => void;
    onFlutterScanResult?: (code: string) => void;
  }
}

export {};
