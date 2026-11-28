(function () {
  'use strict';
  if (window.__vexusEarthInited) return;
  window.__vexusEarthInited = true;

  var style = document.createElement('style');
  style.textContent =
    '#vexus-earth-video{position:fixed;top:0;left:0;width:100vw;height:100vh;object-fit:cover;z-index:0;' +
    'pointer-events:none;opacity:0;transition:opacity .8s ease}' +
    '#vexus-earth-overlay{position:fixed;top:0;left:0;width:100vw;height:100vh;z-index:1;pointer-events:none;' +
    'background:rgba(15,15,20,.85);opacity:0;transition:opacity .8s ease}' +
    'body.vexus-earth-active #vexus-earth-video,body.vexus-earth-active #vexus-earth-overlay{opacity:1}' +
    'body.vexus-earth-active{background:transparent!important}' +
    'body.vexus-earth-active #app,body.vexus-earth-active .view{background:transparent!important;position:relative;z-index:2}' +
    'body.vexus-earth-active .view>div,body.vexus-earth-active .view>div>div,body.vexus-earth-active .view>div>div>div,body.vexus-earth-active .market-content{background-color:transparent!important;background-image:none!important}' +
    'body.vexus-earth-active .market-content{position:relative;z-index:2}' +
    'body.vexus-earth-fallback #vexus-earth-video{display:none}' +
    'body.vexus-earth-fallback{background:#0b0914!important}';
  document.head.appendChild(style);

  var video = document.createElement('video');
  video.id = 'vexus-earth-video';
  video.muted = true;
  video.loop = true;
  video.autoplay = true;
  video.playsInline = true;
  video.preload = 'auto';
  video.setAttribute('muted', '');
  video.setAttribute('playsinline', '');
  video.setAttribute('crossorigin', 'anonymous');
  video.setAttribute('disableremoteplayback', '');
  video.innerHTML =
    '' +
    '<source src="/media/earth.webm" type="video/webm">' +
    '<source src="/media/earth.avc1.mp4" type="video/mp4">';

  var overlay = document.createElement('div');
  overlay.id = 'vexus-earth-overlay';
  document.body.appendChild(video);
  document.body.appendChild(overlay);

  var failed = false;

  function fail() {
    if (failed) return;
    failed = true;
    document.body.classList.add('vexus-earth-fallback');
  }

  video.addEventListener('error', fail, true);
  var timer = setTimeout(function () {
    if (video.readyState < 2 && !video.currentSrc) fail();
  }, 20000);
  video.addEventListener('loadeddata', function () {
    clearTimeout(timer);
  });
  video.addEventListener('playing', function () {
    clearTimeout(timer);
  });
  video.play && video.play().catch(function () { /* autoplay may be blocked; poster stays dark */ });

  function isMarketPage() {
    var hash = (location.hash || '').toLowerCase();
    if (hash.indexOf('/market') >= 0) return true;
    var text = document.body ? (document.body.innerText || '') : '';
    return /Top Gainers|Top Losers|All Cryptos|Spot Markets|漲幅榜|涨幅榜|所有幣種|所有币种|幣幣行情|币币行情/.test(text);
  }

  function refresh() {
    var active = isMarketPage();
    document.body.classList.toggle('vexus-earth-active', active);
    if (!active) return;
    if (video.readyState >= 2) {
      document.body.classList.remove('vexus-earth-fallback');
      failed = false;
    }
    if (!video.paused) return;
    if (!failed) video.play().catch(function () {});
  }

  setInterval(refresh, 600);
  refresh();
})();
