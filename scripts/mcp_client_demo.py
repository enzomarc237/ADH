import requests
import json
import sys

class ADHClient:
    def __init__(self, base_url="http://localhost:8080", api_key=None):
        self.base_url = base_url
        self.api_key = api_key
        self.headers = {
            "Content-Type": "application/json",
            "Authorization": f"Bearer {self.api_key}"
        }

    def check_health(self):
        """Check if the server is running."""
        try:
            response = requests.get(f"{self.base_url}/health")
            return response.json()
        except requests.exceptions.ConnectionError:
            return {"status": "error", "message": "Could not connect to server"}

    def list_screenshots(self, limit=10, tag=None):
        """List screenshots with optional filtering."""
        payload = {
            "pagination": {"limit": limit, "offset": 0},
            "filter": {}
        }
        if tag:
            payload["filter"]["tags"] = [tag]

        response = requests.post(
            f"{self.base_url}/mcp/list-screenshots",
            headers=self.headers,
            json=payload
        )
        return response.json()

    def get_design_specs(self, screenshot_id):
        """Get design specifications for a specific screenshot."""
        payload = {"screenshot_id": screenshot_id}
        response = requests.post(
            f"{self.base_url}/mcp/get-design-specifications",
            headers=self.headers,
            json=payload
        )
        return response.json()

def main():
    # Configuration
    API_KEY = "b9670c20-6b47-4053-9a7a-4843d2034723" # Replace with your key from Settings
    BASE_URL = "http://localhost:8080"

    client = ADHClient(BASE_URL, API_KEY)

    print(f"--- Connecting to ADH Server at {BASE_URL} ---")
    
    # 1. Health Check
    health = client.check_health()
    print(f"Health Check: {health}")
    
    if health.get("status") != "healthy":
        print("Server is not running. Please start it in the ADH app settings.")
        return

    # 2. List Screenshots
    print("\n--- Listing Screenshots ---")
    results = client.list_screenshots(limit=5)
    
    if "error" in results:
        print(f"Error: {results}")
        return

    screenshots = results.get("screenshots", [])
    print(f"Found {len(screenshots)} screenshots.")

    if not screenshots:
        print("No screenshots found. Upload one in the app first!")
        return

    # 3. Get Details for the first screenshot
    first_id = screenshots[0]["id"]
    first_title = screenshots[0].get("title") or "Untitled"
    print(f"\n--- Fetching Design Specs for '{first_title}' ({first_id}) ---")
    
    specs = client.get_design_specs(first_id)
    
    if "error" in specs:
        print(f"Error: {specs}")
    else:
        # Print a summary of the specs
        palette = specs.get("color_palette", [])
        components = specs.get("ui_components", [])
        insights = specs.get("general_design_info", {}).get("llm_insights", [])

        print(f"Design Style: {specs.get('general_design_info', {}).get('llm_design_style', 'N/A')}")
        print(f"Dominant Colors: {len(palette)} found")
        if palette:
            print(f"  Top Color: {palette[0].get('hex')} ({palette[0].get('role')})")
        
        print(f"UI Components: {len(components)} detected")
        for i, comp in enumerate(components[:3]): # Show first 3
            print(f"  - {comp.get('type')}: {comp.get('label') or 'unlabeled'}")
            
        if insights:
            print(f"AI Insights: {insights[0]}")

if __name__ == "__main__":
    main()
