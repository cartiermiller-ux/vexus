import json, time, urllib.request, urllib.parse
from flask import Flask, Response, request
app = Flask(__name__)

BINANCE = "https://api.binance.com"
HUOBI = "https://api.huobi.pro"

# HTX 兜底行情缓存(秒级)，避免每次 Java 轮询都同步请求 HTX
HTX_CACHE = {"ts": 0.0, "data": []}
HTX_CACHE_TTL = 30.0

def fetch(url, timeout=15, headers=None):
    req = urllib.request.Request(url, headers=headers or {})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return r.read(), r.status, r.headers.get("Content-Type", "application/json")

def _norm_ticker(x):
    """将交易所 ticker 统一转换为 HTX /market/tickers 的字段格式。"""
    return {
        "symbol": str(x.get("symbol", "")).lower(),
        "open": float(x.get("open") or 0),
        "close": float(x.get("close") or 0),
        "high": float(x.get("high") or 0),
        "low": float(x.get("low") or 0),
        "amount": float(x.get("amount") or 0),
        "vol": float(x.get("vol") or 0),
        "count": int(x.get("count") or 0),
    }

def _htx_tickers():
    """HTX 全量 tickers（带 30s 缓存，失败时回退旧缓存）。"""
    now = time.time()
    if now - HTX_CACHE["ts"] < HTX_CACHE_TTL and HTX_CACHE["data"]:
        return HTX_CACHE["data"]
    try:
        raw, _, _ = fetch(HUOBI + "/market/tickers", timeout=8)
        obj = json.loads(raw.decode("utf-8"))
        if obj.get("status") == "ok" and obj.get("data"):
            HTX_CACHE["data"] = obj["data"]
            HTX_CACHE["ts"] = now
    except Exception:
        pass
    return HTX_CACHE["data"]

@app.route("/market/tickers")
def tickers():
    try:
        raw, _, _ = fetch(BINANCE + "/api/v3/ticker/24hr")
        arr = json.loads(raw.decode("utf-8"))
        out = []
        have = set()
        for x in arr:
            open_price = float(x.get("openPrice", 0) or 0)
            last_price = float(x.get("lastPrice", 0) or 0)
            # 过滤 Binance 已下架/停牌交易对：这类 ticker 的 open/close 全为 0，
            # 若透传给 Java 端会触发 BigDecimal 除零(ArithmeticException)导致行情接口 500。
            if open_price <= 0 or last_price <= 0:
                continue
            symbol = str(x.get("symbol", "")).lower()
            out.append({
                "symbol": symbol,
                "open": open_price,
                "close": last_price,
                "high": float(x.get("highPrice", 0) or 0),
                "low": float(x.get("lowPrice", 0) or 0),
                "amount": float(x.get("quoteVolume", 0) or 0),
                "vol": float(x.get("volume", 0) or 0),
                "count": int(x.get("count", 0) or 0),
            })
            have.add(symbol)
        # HTX 兜底：Binance 已下架但平台仍在交易的币种(如 BSV/DAO/ELON)从 HTX 补齐，
        # 避免这些交易对完全没有实时行情。K线/深度/成交等其它接口本来就代理到 HTX。
        for x in _htx_tickers():
            symbol = str(x.get("symbol", "")).lower()
            if not symbol or symbol in have:
                continue
            t = _norm_ticker(x)
            if t["open"] <= 0 or t["close"] <= 0:
                continue
            out.append(t)
            have.add(symbol)
        return Response(json.dumps({"status": "ok", "ts": int(time.time()*1000), "data": out}), mimetype="application/json")
    except Exception as e:
        return Response(json.dumps({"status": "error", "err-msg": str(e)}), status=500, mimetype="application/json")

@app.route("/<path:path>", methods=["GET"])
def proxy(path):
    try:
        qs = request.query_string.decode("utf-8")
        url = HUOBI + "/" + path + (("?" + qs) if qs else "")
        raw, status, ctype = fetch(url)
        return Response(raw, status=status, mimetype=ctype)
    except Exception as e:
        return Response(json.dumps({"status": "error", "err-msg": str(e)}), status=502, mimetype="application/json")

if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5007)
