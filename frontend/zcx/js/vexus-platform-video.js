(function () {
  'use strict';
  if (window.__vexusPlatformVideo) return;
  window.__vexusPlatformVideo = true;

  var style = document.createElement('style');
  style.textContent =
    '#vexus-platform-video{position:relative;z-index:3;max-width:1200px;margin:38px auto 30px;border-radius:18px;' +
    'overflow:hidden;border:1px solid rgba(255,255,255,.10);background:#0b0914;' +
    'box-shadow:0 24px 70px rgba(0,0,0,.35);display:block}' +
    '#vexus-platform-video video{display:block;width:100%;height:420px;object-fit:cover}' +
    '#vexus-platform-video .vp-shade{position:absolute;inset:0;pointer-events:none;' +
    'background:linear-gradient(180deg,rgba(10,8,20,.05),rgba(10,8,20,.55))}' +
    '#vexus-platform-video .vp-caption{position:absolute;left:28px;bottom:24px;color:#fff;z-index:2}' +
    '#vexus-platform-video .vp-caption strong{display:block;font-size:22px;letter-spacing:.4px}' +
    '#vexus-platform-video .vp-caption span{display:block;margin-top:6px;font-size:12px;color:rgba(255,255,255,.65)}' +
    '@media(max-width:700px){#vexus-platform-video{margin:20px 12px;border-radius:14px}' +
    '#vexus-platform-video video{height:220px}}';
  document.head.appendChild(style);

  function isMarket() {
    var t = document.body ? (document.body.innerText || '') : '';
    return /Top Gainers|All Cryptos|Spot Markets|漲幅榜|涨幅榜|所有幣種|所有币种|幣幣行情|币币行情/.test(t) || (location.hash || '').indexOf('/market') >= 0;
  }

  // 把平台视频固定放在「市场大图视频(#vexus-market-hero)」正下方；
  // 若大图还没插入，则先放到 .view 末尾，等大图出现后再移动。
  function place(sec) {
    var hero = document.getElementById('vexus-market-hero');
    if (hero && hero.parentNode) {
      if (hero.nextElementSibling !== sec) {
        hero.parentNode.insertBefore(sec, hero.nextSibling);
      }
      return;
    }
    var view = document.querySelector('.view');
    if (view && sec.parentNode !== view) view.appendChild(sec);
  }

  function ensure() {
    if (!isMarket()) return;
    var sec = document.getElementById('vexus-platform-video');
    if (sec) { place(sec); return; }
    var view = document.querySelector('.view');
    if (!view) return;
    sec = document.createElement('section');
    sec.id = 'vexus-platform-video';
    sec.innerHTML =
      '<video muted loop playsinline autoplay preload="metadata" crossorigin="anonymous" ' +
      'poster="https://static.tradingview.com/static/bundles/platform-poster.5ef6ce503f655cb96a11.webp">' +
      '<source src="https://static.tradingview.com/static/bundles/platform.hvc1.1fe29140dce8cfaeebed.mp4" type="video/mp4;codecs=hvc1.1.0.L150.b0">' +
      '<source src="https://static.tradingview.com/static/bundles/platform.dae49010aad306b40076.webm" type="video/webm">' +
      '<source src="https://static.tradingview.com/static/bundles/platform.avc1.80da61a350039c2c2981.mp4" type="video/mp4;codecs=avc1">' +
      '</video><div class="vp-shade"></div>' +
      '<div class="vp-caption"><strong>Trade the world, in one platform</strong><span>VEXUS · Global markets, 24/7</span></div>';
    view.appendChild(sec);
    place(sec);
    var v = sec.querySelector('video');
    v.play && v.play().catch(function () {});
  }

  setInterval(ensure, 900);
  var mo = new MutationObserver(function () { ensure(); });
  mo.observe(document.body, { childList: true, subtree: true });
})();
