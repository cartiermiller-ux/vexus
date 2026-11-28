/*
 * Vexus 全局语言兜底翻译层
 * 作用：在应用原生语言包之外，补全 15 种语言的界面文本，
 *       确保除简体/繁体中文外任何页面不残留汉字，且切换到目标语言后立即生效。
 * 语言状态由 vexus-lang-boot（内联脚本）统一写入 localStorage。
 */
(function () {
  'use strict';
  if (window.__vexusAutoI18n) return;
  window.__vexusAutoI18n = true;

  var SUPPORTED = ['zh-CN', 'zh-TW', 'en', 'ja', 'ko', 'fr', 'de', 'it', 'es', 'pt', 'ru', 'ar', 'tr', 'vi', 'th'];
  /* 各端应用原生语言包已覆盖的语言（其余语言应用会回落英文，需要本层补齐） */
  var NATIVE = {
    pc: ['zh-CN', 'zh-TW', 'en', 'fr', 'de', 'ja', 'ko'],
    wap: ['zh-CN', 'zh-TW', 'en', 'fr', 'de', 'ja', 'ko']
  };

  var lang = window.__vexusLang || localStorage.getItem('vexusLang') || 'en';
  if (SUPPORTED.indexOf(lang) < 0) lang = 'en';
  if (lang === 'zh-CN') return; /* 简体中文即界面原文，无需翻译 */

  var platform = window.__vexusPlatform || (/^\/wap(\/|$)/.test(location.pathname) ? 'wap' : 'pc');
  var nativeList = NATIVE[platform] || NATIVE.pc;
  /* 应用没有该语言包时界面为英文，需要把英文一并翻译成目标语言 */
  var translateLatin = nativeList.indexOf(lang) < 0;

  var CJK = /[\u2E80-\u9FFF\uF900-\uFAFF\u3000-\u303F\uFF00-\uFFEF]/;
  var TARGET_SCRIPT = {
    'zh-TW': /[\u4E00-\u9FFF]/,
    ru: /[\u0400-\u04FF]/,
    ar: /[\u0600-\u06FF]/,
    th: /[\u0E00-\u0E7F]/,
    ja: /[\u3040-\u30FF]/,
    ko: /[\uAC00-\uD7AF\u1100-\u11FF]/
  };
  var SKIP_SEL = 'script,style,noscript,textarea,code,pre,svg,canvas,kbd,samp,' +
    '[contenteditable=""],[contenteditable="true"],.lang-padding,#vexus-lang-panel,[data-vx-skip],.chatBg,.responser,.break-word,.service-box,.localKefu,.conv';
  /* 品牌 / 交易代号不翻译 */
  var KEEP = {
    'vexus': 1, 'usdt': 1, 'usdc': 1, 'btc': 1, 'eth': 1, 'vip': 1, 'kyc': 1, 'api': 1,
    'nft': 1, 'defi': 1, 'p2p': 1, 'app': 1, 'ios': 1, 'android': 1, 'telegram': 1,
    'whatsapp': 1, 'google': 1, 'apple': 1, 'binance': 1, 'okx': 1, 'mexc': 1,
    'vechain': 1, 'vet': 1, 'shib': 1, 'doge': 1, 'xrp': 1, 'sol': 1, 'bnb': 1
  };

  function looksLike(target) {
    if (!target) return false;
    var t = target.trim();
    if (!t) return false;
    if (t.length > 2000) return false;
    if (/^[\s\d.,:%+\-()\/\\*#·]+$/.test(t)) return false;
    if (/^(https?:\/\/|www\.|mailto:)/i.test(t)) return false;
    if (/^[^\s@]+@[^\s@]+\.[a-z]{2,}$/i.test(t)) return false;
    if (/^#[A-Za-z0-9_]+$/.test(t)) return false;
    /* 已经是目标语言，跳过 */
    if (TARGET_SCRIPT[lang] && TARGET_SCRIPT[lang].test(t) && lang !== 'zh-TW') return false;

    if (CJK.test(t)) return true; /* 汉字/全角标点：必须翻译 */

    if (!translateLatin) return false;
    if (!/[A-Za-z]/.test(t)) return false;
    if (/^[A-Z0-9\s._\/\-+#&%*]+$/.test(t)) return false; /* BTCUSDT、ALL CAPS 代号 */
    if (/^\S{1,3}$/.test(t)) return false;
    if (/\d/.test(t) && !/\s/.test(t)) return false; /* 24h、0.5% 之类的短串 */
    if (t.split(/\s+/).length === 1 && KEEP[t.toLowerCase()]) return false;
    if (TARGET_SCRIPT[lang] && TARGET_SCRIPT[lang].test(t)) return false;
    return true;
  }

  var cacheKey = 'vexusTr:' + lang;
  var cache = {};
  var tried = {};
  var attempts = {};
  try {
    var raw = localStorage.getItem(cacheKey);
    if (raw) cache = JSON.parse(raw) || {};
  } catch (e) { cache = {}; }

  var saveTimer = null;
  function saveCache() {
    if (saveTimer) return;
    saveTimer = setTimeout(function () {
      saveTimer = null;
      try {
        var keys = Object.keys(cache);
        if (keys.length > 4000) {
          var keep = {};
          keys.slice(keys.length - 3000).forEach(function (k) { keep[k] = cache[k]; });
          cache = keep;
        }
        localStorage.setItem(cacheKey, JSON.stringify(cache));
      } catch (e) { /* 配额满时忽略 */ }
    }, 800);
  }

  var pending = {};
  var pendingCount = 0;
  var inflight = 0;
  var timer = null;
  var MAX_BATCH = 50;
  var MAX_INFLIGHT = 3;

  function schedule(delay) {
    if (timer) return;
    timer = setTimeout(function () {
      timer = null;
      flush();
    }, delay || 60);
  }

  function flush() {
    if (inflight >= MAX_INFLIGHT) { schedule(200); return; }
    var keys = Object.keys(pending).slice(0, MAX_BATCH);
    if (!keys.length) return;
    var batch = {};
    keys.forEach(function (k) {
      batch[k] = pending[k];
      delete pending[k];
      pendingCount--;
    });
    inflight++;
    fetch('/realtime/translate', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ target: lang, texts: keys })
    }).then(function (r) { return r.json(); }).then(function (res) {
      inflight--;
      var tr = (res && res.translations) || null;
      keys.forEach(function (k) {
        var out = tr && typeof tr[k] === 'string' ? tr[k].trim() : '';
        if (out && out !== k) {
          cache[k] = out;
        } else {
          cache[k] = '';
          tried[k] = 1;
        }
        var list = batch[k] || [];
        list.forEach(function (cb) {
          try { cb(cache[k]); } catch (e) { /* ignore */ }
        });
      });
      saveCache();
      if (Object.keys(pending).length) schedule(30);
    }).catch(function () {
      inflight--;
      keys.forEach(function (k) {
        attempts[k] = (attempts[k] || 0) + 1;
        if (attempts[k] < 3) {
          pending[k] = (pending[k] || []).concat(batch[k] || []);
          pendingCount++;
        } else {
          tried[k] = 1;
          (batch[k] || []).forEach(function (cb) { try { cb(''); } catch (e) {} });
        }
      });
      schedule(2500);
    });
  }

  function translate(text, cb) {
    var hit = cache[text];
    if (hit !== undefined) {
      if (hit) cb(hit);
      else tried[text] = 1;
      return;
    }
    if (tried[text]) return;
    (pending[text] = pending[text] || []).push(cb);
    pendingCount++;
    schedule(60);
  }

  var lastOut = new WeakMap();
  var attrOut = new WeakMap();

  function applyText(node) {
    var cur = node.nodeValue;
    if (!cur) return;
    var known = lastOut.get(node);
    if (known !== undefined && cur === known) return; /* 自己写入的内容 */
    var src = cur.trim();
    if (!looksLike(src)) return;
    var lead = cur.match(/^\s*/)[0];
    var tail = cur.match(/\s*$/)[0];
    translate(src, function (out) {
      if (!out || !node.parentNode) return;
      var now = node.nodeValue;
      var nlead = now.match(/^\s*/)[0];
      var ntail = now.match(/\s*$/)[0];
      var next = nlead + out + ntail;
      if (next === now) return;
      lastOut.set(node, next);
      node.nodeValue = next;
      void lead; void tail;
    });
  }

  function applyAttr(el, attr) {
    var cur = el.getAttribute(attr);
    if (!cur) return;
    var known = attrOut.get(el) || {};
    if (known[attr] !== undefined && cur === known[attr]) return;
    var src = cur.trim();
    if (!looksLike(src)) return;
    translate(src, function (out) {
      if (!out) return;
      var now = el.getAttribute(attr);
      if (!now || now.trim() !== src) return; /* 期间已被改写 */
      var m = attrOut.get(el) || {};
      m[attr] = out;
      attrOut.set(el, m);
      if (now !== out) el.setAttribute(attr, out);
    });
  }

  function walk(root) {
    if (!root) return;
    var el = root.nodeType === 1 ? root : (root.parentNode && root.parentNode.nodeType === 1 ? root.parentNode : null);
    if (el && el.closest && el.closest(SKIP_SEL)) return;

    if (root.nodeType === 3) { applyText(root); return; }
    if (root.nodeType !== 1) return;

    var walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, null, false);
    var nodes = [];
    var n;
    while ((n = walker.nextNode())) nodes.push(n);
    for (var i = 0; i < nodes.length; i++) applyText(nodes[i]);

    if (root.querySelectorAll) {
      var attrs = root.querySelectorAll('[placeholder],[title],[alt],[aria-label]');
      for (var j = 0; j < attrs.length; j++) {
        applyAttr(attrs[j], 'placeholder');
        applyAttr(attrs[j], 'title');
        applyAttr(attrs[j], 'alt');
        applyAttr(attrs[j], 'aria-label');
      }
    }
  }

  var queue = [];
  var draining = false;
  function enqueue(node) {
    queue.push(node);
    if (draining) return;
    draining = true;
    (window.requestAnimationFrame || function (f) { setTimeout(f, 16); })(drain);
  }
  function drain() {
    var list = queue;
    queue = [];
    for (var i = 0; i < list.length; i++) {
      try { walk(list[i]); } catch (e) { /* ignore */ }
    }
    if (queue.length) {
      (window.requestAnimationFrame || function (f) { setTimeout(f, 16); })(drain);
    } else {
      draining = false;
    }
  }

  function start() {
    try {
      if (document.documentElement.getAttribute('lang') !== lang) {
        document.documentElement.setAttribute('lang', lang);
      }
    } catch (e) { /* ignore */ }
    walk(document.body);
    var titleEl = document.querySelector('title');
    if (titleEl) walk(titleEl);

    var mo = new MutationObserver(function (muts) {
      for (var i = 0; i < muts.length; i++) {
        var m = muts[i];
        if (m.type === 'characterData') {
          enqueue(m.target);
        } else if (m.type === 'childList') {
          for (var k = 0; k < m.addedNodes.length; k++) {
            var nd = m.addedNodes[k];
            if (nd.nodeType === 3 || nd.nodeType === 1) enqueue(nd);
          }
        } else if (m.type === 'attributes') {
          if (m.target && m.target.nodeType === 1) {
            applyAttr(m.target, m.attributeName);
          }
        }
      }
    });
    mo.observe(document.documentElement, {
      childList: true,
      subtree: true,
      characterData: true,
      attributes: true,
      attributeFilter: ['placeholder', 'title', 'alt', 'aria-label']
    });
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', start);
  } else {
    start();
  }
  window.addEventListener('load', function () { walk(document.body); });
})();
