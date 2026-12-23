"""Start the standalone AI service or reuse the instance already listening."""
import json
import subprocess
import sys
import time
import webbrowser
from pathlib import Path
from urllib.request import ProxyHandler, build_opener

url = 'http://127.0.0.1:8001'
root = Path(__file__).resolve().parent


def available():
    try:
        with build_opener(ProxyHandler({})).open(url+'/v1/presentation/config', timeout=1) as response:
            return 'hasDemo' in json.load(response)
    except Exception:
        return False


if available():
    webbrowser.open(url)
else:
    server = subprocess.Popen([sys.executable, '-B', 'server.py', '--host', '0.0.0.0', '--port', '8001', '--hub', 'http://127.0.0.1:3211'],
                              cwd=root/'subsystems/ai-engine')
    for _ in range(30):
        if available():
            webbrowser.open(url)
            break
        if server.poll() is not None:
            raise SystemExit(server.returncode)
        time.sleep(.2)
    print('独立算法平台 ' + url + '，关闭此窗口可结束本次启动的服务。', flush=True)
    try:
        server.wait()
    except KeyboardInterrupt:
        server.terminate()
