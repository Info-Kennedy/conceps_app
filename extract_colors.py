import urllib.request
import re

url = "https://www.figma.com/proto/sDxBmlesypGfWuaKEMk3bb/Assignment?page-id=11%3A1329&node-id=1-2405"
headers = {'User-Agent': 'Mozilla/5.0'}

try:
    req = urllib.request.Request(url, headers=headers)
    with urllib.request.urlopen(req) as response:
        html = response.read().decode('utf-8')
        hex_colors = re.findall(r'#[0-9a-fA-F]{6}', html)
        # Count occurrences
        counts = {}
        for color in hex_colors:
            color = color.upper()
            counts[color] = counts.get(color, 0) + 1
        
        # Sort by frequency
        sorted_colors = sorted(counts.items(), key=lambda x: x[1], reverse=True)
        for color, count in sorted_colors[:20]:
            print(f"{color}: {count}")
except Exception as e:
    print(f"Error: {e}")
