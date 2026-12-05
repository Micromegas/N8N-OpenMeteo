import json
import os
from datetime import datetime
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from zoneinfo import ZoneInfo
from urllib.error import HTTPError, URLError
from urllib.parse import parse_qs, urlencode, urlparse
from urllib.request import Request, urlopen


N8N_WEBHOOK_URL = os.environ.get(
    "N8N_WEBHOOK_URL", "http://n8n:5678/webhook/openmeteo-dashboard"
)


class DashboardHandler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory="/app/static", **kwargs)

    def do_GET(self):
        parsed = urlparse(self.path)
        if parsed.path != "/api/dashboard":
            return super().do_GET()

        query = parse_qs(parsed.query)
        city = query.get("city", ["Rosario"])[0].strip()
        if not city or len(city) > 80:
            return self.send_json(400, {"error": "La ciudad debe tener entre 1 y 80 caracteres."})

        try:
            current_year = datetime.now(ZoneInfo("America/Argentina/Buenos_Aires")).year
            year = int(query.get("year", [str(current_year)])[0])
            if year < 1940 or year > 2100:
                raise ValueError
        except ValueError:
            return self.send_json(400, {"error": "Indicá un año válido entre 1940 y 2100."})

        target = f"{N8N_WEBHOOK_URL}?{urlencode({'city': city, 'year': year})}"
        request = Request(target, headers={"Accept": "application/json"})
        try:
            with urlopen(request, timeout=35) as response:
                body = response.read()
                status = response.status
        except HTTPError as error:
            body = error.read()
            status = error.code
        except (URLError, TimeoutError) as error:
            return self.send_json(502, {"error": f"No se pudo contactar el webhook de n8n: {error}"})

        self.send_raw_json(status, body)

    def send_json(self, status, payload):
        body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self.send_raw_json(status, body)

    def send_raw_json(self, status, body):
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)


if __name__ == "__main__":
    server = ThreadingHTTPServer(("0.0.0.0", 8080), DashboardHandler)
    print("Open-Meteo dashboard listening on port 8080", flush=True)
    server.serve_forever()
