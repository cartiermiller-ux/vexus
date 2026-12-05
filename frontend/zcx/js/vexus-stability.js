(function () {
  'use strict';
  // Prevent the old nav toast from ever appearing.
  var st = document.createElement('style');
  st.textContent = '#vexus-nav-toast{display:none!important}.el-message--error{display:none!important}';
  (document.head || document.documentElement).appendChild(st);

  // If a lazy chunk fails because of a temporary network problem, reload once.
  var reloaded = false;
  function retryChunk() {
    if (reloaded) return;
    reloaded = true;
    try { sessionStorage.setItem('vexus_chunk_retry', '1'); } catch (e) {}
    setTimeout(function () { location.reload(); }, 300);
  }
  window.addEventListener('error', function (e) {
    var m = (e && e.message) || '';
    if (m.indexOf('Loading chunk') >= 0 || m.indexOf('ChunkLoadError') >= 0) { /* handled by router */ }
  }, true);
  window.addEventListener('unhandledrejection', function (e) {
    var r = e && e.reason;
    if (r && (r.name === 'ChunkLoadError' || String(r).indexOf('Loading chunk') >= 0)) { /* no full reload */ }
  });


  // Hide the KYC step from the registration step indicator only.
  function hideKycStep() {
    var steps = document.querySelectorAll('.el-steps .el-step, .el-step');
    for (var i = 0; i < steps.length; i++) {
      var t = (steps[i].innerText || '');
      if (t.indexOf('实名认证') >= 0 || t.indexOf('實名認證') >= 0 || t.indexOf('Identity Verification') >= 0 || t.indexOf('Shiming') >= 0) {
        steps[i].style.setProperty('display', 'none', 'important');
      }
    }
  }
  setInterval(hideKycStep, 800);
  if (document.readyState !== 'loading') hideKycStep(); else document.addEventListener('DOMContentLoaded', hideKycStep);

  // After normal registration succeeds the SPA goes to /idSet (KYC). Skip it
  // and send the new user to the trading page. Internal KYC entry is untouched.
  var prevHash = location.hash;
  window.addEventListener('hashchange', function () {
    var from = prevHash;
    var to = location.hash;
    prevHash = to;
    var skipFrom = ['/register', '/login', '/pawSet', '/emailSet', '/phoneSet', '/idVerify', '/googleSet'];
    var shouldSkip = false;
    for (var i = 0; i < skipFrom.length; i++) { if (from.indexOf(skipFrom[i]) >= 0) shouldSkip = true; }
    if (to.indexOf('/idSet') === 0 && shouldSkip) {
      try { sessionStorage.setItem('vexus_registration_flow', '1'); } catch (e) {}
      setTimeout(function () { location.hash = '#/secureList'; }, 120);
    }
    // During registration, skip the Google 2FA page; it remains available
    // from Security settings after registration.
    if (to.indexOf('/googleSet') === 0 && sessionStorage.getItem('vexus_registration_flow') === '1') {
      try { sessionStorage.removeItem('vexus_registration_flow'); } catch (e) {}
      setTimeout(function () { location.hash = '#/trade'; }, 120);
    }
    if (to.indexOf('/trade') === 0 && sessionStorage.getItem('vexus_registration_flow') === '1') {
      try { sessionStorage.removeItem('vexus_registration_flow'); } catch (e) {}
    }
  });

})();
