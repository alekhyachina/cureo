import sys
import json
import requests

sys.stdout.reconfigure(encoding='utf-8')

try:
    input_data = sys.stdin.read()
    data = json.loads(input_data)
    prompt = data.get("message", "")
except Exception as e:
    print(f"Error reading input: {e}", file=sys.stderr)
    sys.exit(1)


url = "http://localhost:11434/api/chat"
payload = {
    "model": "cureo",
    "messages": [
        {"role": "user", "content": prompt}
    ],
    "temperature": 0.5,       # Controls randomness (lower = more deterministic)
    "top_p": 0.8,             # Nucleus sampling (lower = more focused)
    "max_tokens": 50,         # Limit the response length
    "repeat_penalty": 1.1     # Prevent repetitive outputs
}

try:
    response = requests.post(url, json=payload, stream=True)
    if response.status_code == 200:
        for line in response.iter_lines(decode_unicode=True):
            if line:
                try:
                    json_data = json.loads(line)
                    if "message" in json_data and "content" in json_data["message"]:
                        print(json_data["message"]["content"], end="", flush=True)
                except json.JSONDecodeError:
                    print(f"[JSON Decode Error] {line}", file=sys.stderr)
    else:
        print(f"[Ollama Error] Status Code: {response.status_code}\n{response.text}", file=sys.stderr)
        sys.exit(1)

except Exception as e:
    print(f"[Request Error] {e}", file=sys.stderr)
    sys.exit(1)
