#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Local SSE bridge for Alpaca IEX WebSocket. One upstream WS, many browser SSE clients."""
import json
import select
import threading
import time
import urllib.parse
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

import websocket

KEY = "PKAALOUV4RRYOMFU656ZDWOH6N"
SECRET = "7gSXAoj1s2oQngvJRC3vNsAHpkJwxBeVGFhnhSX38p9D"
WS_URL = "wss://stream.data.alpaca.markets/v2/iex"

clients = {}
lock = threading.Lock()
symbols = set(["AAPL", "TSLA", "NVDA"])
started = False
ws_live = False
last_trades = {}


def sse(event, obj):
    data = json.dumps(obj, ensure_ascii=False)
    payload = ("event: %s\ndata: %s\n\n" % (event, data)).encode("utf-8")
    dead = []
    with lock:
        for client in list(clients.values()):
            try:
                client["wfile"].write(payload)
                client["wfile"].flush()
            except Exception:
                client["closed"].set()
                dead.append(client)
        for c in dead:
            clients.pop(id(c), None)


def ws_loop():
    global started, ws_live
    backoff = 3
    while True:
        with lock:
            if not clients:
                time.sleep(1)
                continue
        ws = None
        try:
            ws = websocket.create_connection(WS_URL, timeout=25)
            ws.recv()  # connected
            ws.send(json.dumps({"action": "auth", "key": KEY, "secret": SECRET}))
            subscribed = False
            while True:
                with lock:
                    if not clients:
                        break
                try:
                    raw = ws.recv()
                except websocket.WebSocketTimeoutException:
                    continue
                if not raw:
                    break
                try:
                    arr = json.loads(raw)
                except Exception:
                    continue
                if isinstance(arr, dict):
                    arr = [arr]
                for m in arr:
                    typ = m.get("T")
                    if typ == "success":
                        if m.get("msg") == "authenticated" and not subscribed:
                            ws.send(json.dumps({
                                "action": "subscribe",
                                "trades": sorted(symbols),
                                "quotes": sorted(symbols),
                            }))
                            subscribed = True
                    elif typ == "subscription":
                        ws_live = True
                        sse("status", {"status": "live"})
                    elif typ == "error":
                        sse("status", {"status": "error", "msg": m.get("msg")})
                    elif typ == "t":
                        last_trades[m.get("S")] = {"symbol": m.get("S"), "price": m.get("p"), "time": m.get("t")}
                        sse("trade", last_trades[m.get("S")])
                    elif typ == "q":
                        sse("quote", {"symbol": m.get("S"), "bid": m.get("bp"), "ask": m.get("ap"),
                                      "time": m.get("t")})
        except Exception as e:
            ws_live = False
            sse("status", {"status": "error", "msg": str(e)[:200]})
            time.sleep(backoff)
            backoff = min(15, backoff + 2)
        finally:
            if ws is not None:
                try:
                    ws.close()
                except Exception:
                    pass


def ensure_ws():
    global started
    with lock:
        if started:
            return
        started = True
    threading.Thread(target=ws_loop, daemon=True).start()


class Handler(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def log_message(self, fmt, *args):
        return

    def do_GET(self):
        if not self.path.startswith("/stream"):
            self.send_response(404)
            self.end_headers()
            return
        qs = urllib.parse.parse_qs(urllib.parse.urlparse(self.path).query)
        for raw in qs.get("symbols", ["AAPL,TSLA,NVDA"]):
            for s in raw.upper().split(","):
                s = s.strip()
                if s and s.replace(".", "").replace("-", "").isalnum():
                    symbols.add(s)

        self.send_response(200)
        self.send_header("Content-Type", "text/event-stream; charset=utf-8")
        self.send_header("Cache-Control", "no-cache, no-transform")
        self.send_header("Connection", "keep-alive")
        self.send_header("X-Accel-Buffering", "no")
        self.end_headers()

        client = {"wfile": self.wfile, "closed": threading.Event()}
        with lock:
            clients[id(client)] = client
        self.wfile.write(b'event: status\ndata: {"status":"connecting"}\n\n')
        self.wfile.flush()
        if ws_live:
            self.wfile.write(b'event: status\ndata: {"status": "live"}\n\n')
            for t in list(last_trades.values()):
                self.wfile.write(("event: trade\ndata: " + json.dumps(t) + "\n\n").encode("utf-8"))
            self.wfile.flush()
        ensure_ws()
        try:
            while not client["closed"].is_set():
                r, _, _ = select.select([self.connection], [], [], 1.0)
                if r:
                    try:
                        data = self.connection.recv(1)
                    except Exception:
                        break
                    if not data:
                        break
        except Exception:
            pass
        finally:
            with lock:
                clients.pop(id(client), None)
            client["closed"].set()


if __name__ == "__main__":
    ThreadingHTTPServer(("127.0.0.1", 5005), Handler).serve_forever()
