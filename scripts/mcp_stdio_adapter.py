import sys
import json
import requests
import threading
import time
import os

# Configuration
API_KEY = os.environ.get("ADH_API_KEY", "b9670c20-6b47-4053-9a7a-4843d2034723")
BASE_URL = os.environ.get("ADH_BASE_URL", "http://127.0.0.1:8080")

def log(msg):
    """Log to stderr so it doesn't interfere with stdout JSON-RPC"""
    sys.stderr.write(f"[ADH-Adapter] {msg}\n")
    sys.stderr.flush()

class StdioAdapter:
    def __init__(self):
        self.session_id = None
        self.endpoint = None
        self.headers = {
            "Authorization": f"Bearer {API_KEY}",
            "Accept": "text/event-stream"
        }

    def start(self):
        # 1. Start SSE Listener in a thread
        sse_thread = threading.Thread(target=self._listen_sse)
        sse_thread.daemon = True
        sse_thread.start()

        # 2. Read from Stdin (from the Client)
        self._read_stdin()

    def _listen_sse(self):
        import http.client
        from urllib.parse import urlparse
        
        url = f"{BASE_URL}/mcp/sse"
        log(f"Connecting to SSE at {url}...")
        
        parsed = urlparse(url)
        conn = http.client.HTTPConnection(parsed.hostname, parsed.port)
        
        try:
            conn.request("GET", parsed.path, headers=self.headers)
            response = conn.getresponse()
            
            if response.status != 200:
                log(f"Failed to connect. Status: {response.status}")
                return

            log("Connected to SSE stream.")
            
            # Manual SSE Parsing
            buffer = b""
            while True:
                chunk = response.read(1) # Read 1 byte at a time
                if not chunk:
                    break
                buffer += chunk
                while b'\n\n' in buffer:
                    event_block_bytes, buffer = buffer.split(b'\n\n', 1)
                    self._process_sse_event(event_block_bytes.decode('utf-8'))
                    
        except Exception as e:
            log(f"SSE Connection Error: {e}")
            time.sleep(5) 
            sys.exit(1)

    def _process_sse_event(self, block):
        event_type = None
        data = ""
        
        for line in block.split('\n'):
            if line.startswith('event: '):
                event_type = line[7:].strip()
            elif line.startswith('data: '):
                data += line[6:]
        
        if event_type == 'endpoint':
            self.endpoint = data.strip()
            if 'sessionId=' in self.endpoint:
                self.session_id = self.endpoint.split('sessionId=')[1]
            log(f"Session Initialized. ID: {self.session_id}")
            
        elif event_type == 'message':
            # Forward message to Client via Stdout
            try:
                # Ensure it's valid JSON before printing
                # (Optional, but good for safety)
                # json.loads(data) 
                sys.stdout.write(data + "\n")
                sys.stdout.flush()
            except Exception as e:
                log(f"Error forwarding message: {e}")

    def _read_stdin(self):
        # Wait for session to be established
        log("Waiting for session initialization...")
        start_time = time.time()
        while self.endpoint is None:
            time.sleep(0.1)
            if time.time() - start_time > 10:
                log("Timeout waiting for session initialization.")
                return

        log("Ready to process messages from client...")
        for line in sys.stdin:
            if not line.strip():
                continue
            
            # Send message to Server via HTTP POST
            try:
                post_url = f"{BASE_URL}{self.endpoint}"
                requests.post(post_url, headers=self.headers, data=line)
            except Exception as e:
                log(f"Error sending message to server: {e}")

if __name__ == "__main__":
    adapter = StdioAdapter()
    adapter.start()
