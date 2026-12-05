import json
import os
import random
import threading
import time
import urllib.parse
import urllib.request

from flask import Flask, Response, jsonify, request

TRANSLATE_CACHE = {}

CONFIG_PATH = "/www/wwwroot/vexus/site/realtime-config.json"
DEFAULT_CONFIG = {
    "enabled": True,
    "interval_ms": 1000,
    "instruments": {
        "BTCUSDT": {"type": "crypto", "base": 64500.0, "decimals": 2, "volatility": 0.00035, "spread": 0.0002},
        "ETHUSDT": {"type": "crypto", "base": 1753.0, "decimals": 2, "volatility": 0.00045, "spread": 0.0002},
        "SOLUSDT": {"type": "crypto", "base": 69.21, "decimals": 3, "volatility": 0.0006, "spread": 0.0003},
        "EURUSD": {"type": "forex", "base": 1.09895, "decimals": 5, "volatility": 0.00012, "spread": 0.00012},
        "GBPUSD": {"type": "forex", "base": 1.27400, "decimals": 5, "volatility": 0.00014, "spread": 0.00012},
        "USDJPY": {"type": "forex", "base": 155.20, "decimals": 3, "volatility": 0.00014, "spread": 0.012},
        "AUDUSD": {"type": "forex", "base": 0.65500, "decimals": 5, "volatility": 0.00016, "spread": 0.00012},
        "USDCAD": {"type": "forex", "base": 1.37000, "decimals": 5, "volatility": 0.00014, "spread": 0.00014},
        "USDCHF": {"type": "forex", "base": 0.88500, "decimals": 5, "volatility": 0.00014, "spread": 0.00014},
        "NZDUSD": {"type": "forex", "base": 0.59500, "decimals": 5, "volatility": 0.00016, "spread": 0.00012},
        "EURJPY": {"type": "forex", "base": 170.50, "decimals": 3, "volatility": 0.00016, "spread": 0.015},
    },
}

app = Flask(__name__)
lock = threading.Lock()
quotes = {}
state = {"snapshot": {"time": 0, "quotes": {}}, "interval_ms": 1000, "enabled": True}
config = DEFAULT_CONFIG


def load_config():
    global config
    try:
        with open(CONFIG_PATH, "r", encoding="utf-8") as f:
            data = json.load(f)
        if not data.get("instruments"):
            data["instruments"] = DEFAULT_CONFIG["instruments"]
        config = data
    except Exception:
        config = DEFAULT_CONFIG


def _now():
    return int(time.time())


def _init_quotes():
    for symbol, inst in config.get("instruments", {}).items():
        base = float(inst.get("base", 1.0))
        quotes[symbol] = {"mid": base, "prev": base, "open": base, "high": base, "low": base,
                          "volume": random.randint(1000, 9000)}


def _round(value, decimals):
    return round(float(value), int(decimals))


def _make_book(symbol, mid, decimals, spread, side_seed):
    step = max(spread, 10 ** (-int(decimals)))
    rnd = random.Random(f"{symbol}-{_now()}-{side_seed}")
    asks = []
    bids = []
    for i in range(1, 6):
        asks.append({"price": _round(mid + step * i, decimals), "qty": round(0.1 + rnd.random() * 2.2, 2)})
        bids.append({"price": _round(mid - step * i, decimals), "qty": round(0.1 + rnd.random() * 2.2, 2)})
    return asks, bids


def _make_trades(symbol, mid, decimals, side_seed):
    step = max(10 ** (-int(decimals)), 0.00001)
    rnd = random.Random(f"{symbol}-{_now()}-{side_seed}-trades")
    out = []
    for i in range(10):
        out.append({
            "price": _round(mid + (rnd.random() - 0.5) * step * 5, decimals),
            "qty": round(0.1 + rnd.random() * 2.0, 2),
            "side": "buy" if rnd.random() > 0.45 else "sell",
            "time": time.strftime("%H:%M:%S", time.localtime(_now() - i * 3)),
        })
    return out


def tick_loop():
    global config, quotes
    load_config()
    with lock:
        _init_quotes()
    last_interval = 0
    while True:
        try:
            # Reload config every second so admin changes take effect immediately.
            load_config()
            interval = max(500, min(5000, int(config.get("interval_ms", 1000))))
            enabled = bool(config.get("enabled", True))
            instruments = config.get("instruments", {})
            now = {"time": _now(), "quotes": {}}
            with lock:
                for symbol, inst in instruments.items():
                    q = quotes.get(symbol)
                    if not q:
                        q = {"mid": float(inst.get("base", 1.0)), "prev": float(inst.get("base", 1.0)),
                             "open": float(inst.get("base", 1.0)), "high": float(inst.get("base", 1.0)),
                             "low": float(inst.get("base", 1.0)), "volume": random.randint(1000, 9000)}
                        quotes[symbol] = q
                    base = float(inst.get("base", q["mid"]))
                    decimals = int(inst.get("decimals", 5))
                    volatility = float(inst.get("volatility", 0.0002))
                    spread = float(inst.get("spread", max(10 ** (-decimals), 0.0001)))
                    if enabled:
                        drift = random.uniform(-volatility, volatility)
                        q["mid"] = max(base * 0.9, min(base * 1.1, q["mid"] * (1.0 + drift))) if symbol.endswith("USDT") else max(base * 0.97, min(base * 1.03, q["mid"] + base * drift))
                        q["high"] = max(q["high"], q["mid"])
                        q["low"] = min(q["low"], q["mid"])
                        q["volume"] += random.randint(1, 40)
                    mid = _round(q["mid"], decimals)
                    bid = _round(mid - spread / 2, decimals)
                    ask = _round(mid + spread / 2, decimals)
                    asks, bids = _make_book(symbol, mid, decimals, spread, 1)
                    now["quotes"][symbol] = {
                        "symbol": symbol,
                        "type": inst.get("type", "crypto"),
                        "mid": mid,
                        "bid": bid,
                        "ask": ask,
                        "open": _round(q["open"], decimals),
                        "high": _round(q["high"], decimals),
                        "low": _round(q["low"], decimals),
                        "volume": q["volume"],
                        "change": _round((mid - q["open"]) / q["open"] * 100, 2) if q["open"] else 0,
                        "asks": asks,
                        "bids": bids,
                        "trades": _make_trades(symbol, mid, decimals, 1),
                    }
                state["snapshot"] = now
                state["interval_ms"] = interval
                state["enabled"] = enabled
            time.sleep(interval / 1000.0)
        except Exception:
            time.sleep(1)


@app.route("/health")
def health():
    return jsonify({"status": "ok", "time": _now(), "enabled": state["enabled"], "interval_ms": state["interval_ms"]})


@app.route("/snapshot")
def snapshot():
    with lock:
        data = state["snapshot"]
    return Response(json.dumps(data, ensure_ascii=False), mimetype="application/json",
                    headers={"Cache-Control": "no-store", "Access-Control-Allow-Origin": "*"})


@app.route("/config", methods=["GET", "POST"])
def config_api():
    if request.method == "POST":
        try:
            data = request.get_json(force=True)
            with open(CONFIG_PATH, "w", encoding="utf-8") as f:
                json.dump(data, f, ensure_ascii=False, indent=2)
            load_config()
            return jsonify({"code": "0", "msg": "saved"})
        except Exception as e:
            return jsonify({"code": "1", "msg": str(e)})
    load_config()
    return jsonify(config)


TRANSLATE_LANG_CACHE = {}

@app.route("/translate", methods=["POST"])
def translate():
    try:
        data = request.get_json(force=True)
        target = str(data.get("target", "en"))[:8]
        texts = data.get("texts") or []
        out = {}
        langs = {}
        for text in texts[:120]:
            text = str(text)[:400]
            if not text.strip():
                continue
            key = target + "|" + text
            if key in TRANSLATE_CACHE:
                out[text] = TRANSLATE_CACHE[key]
                langs[text] = TRANSLATE_LANG_CACHE.get(key, "")
                continue
            try:
                url = ("https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&tl=" +
                       urllib.parse.quote(target) + "&dt=t&q=" + urllib.parse.quote(text))
                req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
                raw = json.loads(urllib.request.urlopen(req, timeout=8).read().decode("utf-8"))
                translated = "".join(part[0] for part in raw[0] if part and part[0])
                detected = ""
                try:
                    if len(raw) > 2 and isinstance(raw[2], str):
                        detected = raw[2]
                except Exception:
                    detected = ""
                TRANSLATE_CACHE[key] = translated
                TRANSLATE_LANG_CACHE[key] = detected
                out[text] = translated
                langs[text] = detected
            except Exception:
                out[text] = text
                langs[text] = ""
        return jsonify({"code": "0", "translations": out, "langs": langs})
    except Exception as e:
        return jsonify({"code": "1", "msg": str(e)})


@app.route("/translate_text", methods=["GET"])
def translate_text():
    """纯文本翻译接口（供 Java 后台调用）：返回翻译文本，源语言放在 X-Source-Lang 头"""
    try:
        target = request.args.get("target", "zh-CN")[:8]
        text = str(request.args.get("text", ""))[:800]
        if not text.strip():
            return Response("", mimetype="text/plain")
        key = target + "|" + text
        if key in TRANSLATE_CACHE:
            resp = Response(TRANSLATE_CACHE[key], mimetype="text/plain")
            resp.headers["X-Source-Lang"] = TRANSLATE_LANG_CACHE.get(key, "")
            return resp
        url = ("https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&tl=" +
               urllib.parse.quote(target) + "&dt=t&q=" + urllib.parse.quote(text))
        req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
        raw = json.loads(urllib.request.urlopen(req, timeout=8).read().decode("utf-8"))
        translated = "".join(part[0] for part in raw[0] if part and part[0])
        detected = ""
        try:
            if len(raw) > 2 and isinstance(raw[2], str):
                detected = raw[2]
        except Exception:
            detected = ""
        TRANSLATE_CACHE[key] = translated
        TRANSLATE_LANG_CACHE[key] = detected
        resp = Response(translated, mimetype="text/plain")
        resp.headers["X-Source-Lang"] = detected
        return resp
    except Exception:
        return Response("", mimetype="text/plain")


@app.route("/stream")
def stream():
    def generate():
        last = 0
        while True:
            with lock:
                data = state["snapshot"]
                interval = state["interval_ms"]
            if data.get("time") != last:
                last = data.get("time")
                yield "data: " + json.dumps(data, ensure_ascii=False) + "\n\n"
            time.sleep(max(0.25, interval / 1000.0))
    return Response(generate(), mimetype="text/event-stream",
                    headers={"Cache-Control": "no-cache", "X-Accel-Buffering": "no",
                             "Access-Control-Allow-Origin": "*"})



# ===== [2026-12-04] 按客户端出口 IP 返回时区（供页面时间按 IP 出口时区显示）=====
TZ_CACHE = {}
TZ_CACHE_TTL = 3600


def _client_ip():
    try:
        h = request.headers
        ip = (h.get("CF-Connecting-IP") or "").strip()
        if not ip:
            xff = (h.get("X-Forwarded-For") or "").strip()
            if xff:
                ip = xff.split(",")[0].strip()
        if not ip:
            ip = request.remote_addr or ""
        return ip
    except Exception:
        return ""


def _lookup_timezone(ip):
    now = time.time()
    cached = TZ_CACHE.get(ip)
    if cached and now - cached.get("ts", 0) < TZ_CACHE_TTL:
        return cached
    result = {"ip": ip, "timezone": "UTC", "offset_minutes": 0, "country": "", "city": "", "source": "fallback", "ts": now}
    try:
        private = (not ip) or ip.startswith(("10.", "127.", "192.168.", "172.16.", "172.17.", "172.18.", "172.19.",
                                             "172.2", "172.30.", "172.31.", "::1", "fc", "fd"))
        if not private:
            url = "http://ip-api.com/json/" + urllib.parse.quote(ip) + "?fields=status,country,city,timezone,offset"
            req = urllib.request.Request(url, headers={"User-Agent": "Vexus/1.0"})
            data = json.loads(urllib.request.urlopen(req, timeout=5).read().decode("utf-8"))
            if data.get("status") == "success" and data.get("timezone"):
                result = {
                    "ip": ip,
                    "timezone": data.get("timezone"),
                    "offset_minutes": int(int(data.get("offset", 0)) / 60),
                    "country": data.get("country", ""),
                    "city": data.get("city", ""),
                    "source": "ip-api",
                    "ts": now,
                }
    except Exception:
        pass
    TZ_CACHE[ip] = result
    return result


@app.route("/timezone")
def timezone_api():
    try:
        info = _lookup_timezone(_client_ip())
        if info.get("source") == "fallback":
            return jsonify({"code": "1", "ip": info.get("ip"), "source": "fallback"})
        return jsonify({
            "code": "0",
            "ip": info.get("ip"),
            "timezone": info.get("timezone"),
            "offset_minutes": info.get("offset_minutes", 0),
            "country": info.get("country"),
            "city": info.get("city"),
            "source": info.get("source"),
        })
    except Exception as e:
        return jsonify({"code": "1", "msg": str(e), "offset_minutes": 0})


if __name__ == "__main__":
    load_config()
    threading.Thread(target=tick_loop, daemon=True).start()
    app.run(host="127.0.0.1", port=5006, threaded=True)
