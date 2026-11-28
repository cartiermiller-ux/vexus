(function () {
  'use strict';
  if (window.__vexusTradePanelLayout) return;
  window.__vexusTradePanelLayout = true;

  var style = document.createElement('style');
  style.textContent =
    '.vexus-forex-panel .vexus-forex-tabs{display:flex;background:rgba(255,255,255,.04);border:1px solid rgba(255,255,255,.08);border-radius:9px;overflow:hidden;margin-bottom:10px}' +
    '.vexus-forex-panel .vexus-forex-tabs button{flex:1;border:0;background:transparent;color:rgba(255,255,255,.55);padding:9px 6px;font-size:12px;cursor:pointer}' +
    '.vexus-forex-panel .vexus-forex-tabs button.active{background:rgba(124,92,255,.32);color:#fff}' +
    '.vexus-forex-panel .vexus-forex-title{font-size:14px;font-weight:600;color:#fff;margin:2px 0 10px}' +
    '.vexus-forex-panel .vexus-forex-estimate{margin-top:12px;padding:10px 12px;border-radius:10px;background:rgba(124,92,255,.10);border:1px solid rgba(124,92,255,.22);font-size:12px;color:rgba(255,255,255,.6)}' +
    '.vexus-forex-panel .vexus-forex-estimate .line{display:flex;justify-content:space-between;padding:3px 0}' +
    '.vexus-forex-panel .vexus-forex-estimate b{color:#fff;font-weight:600}' +
    '.vexus-forex-panel .vexus-pending-pane{display:none;color:rgba(255,255,255,.4);font-size:12px;padding:20px 0;text-align:center}'
    + '.vexus-forex-panel .vexus-ff-row{margin:10px 0}'
    + '.vexus-forex-panel .vexus-ff-label{font-size:11px;color:rgba(255,255,255,.55);margin-bottom:6px}'
    + '.vexus-forex-panel .vexus-ff-control{background:#171426;border:1px solid rgba(255,255,255,.09);border-radius:9px;padding:9px 12px;color:#fff;font-size:13px;display:flex;justify-content:space-between;align-items:center}'
    + '.vexus-forex-panel .vexus-ff-grid{display:grid;grid-template-columns:1fr 1fr;gap:8px}'
    + '.vexus-forex-panel .vexus-ff-toggle{display:flex;justify-content:space-between;align-items:center;background:#171426;border:1px solid rgba(255,255,255,.09);border-radius:9px;padding:8px 10px;font-size:11px;color:rgba(255,255,255,.6)}'
    + '.vexus-forex-panel .vexus-ff-toggle i{width:30px;height:16px;border-radius:16px;background:rgba(255,255,255,.16);position:relative;display:inline-block}'
    + '.vexus-forex-panel .vexus-ff-toggle i:after{content:"";position:absolute;width:12px;height:12px;border-radius:50%;background:#fff;left:2px;top:2px}'
    + '.vexus-forex-panel .vexus-ff-qty{display:flex;align-items:center;background:#171426;border:1px solid rgba(255,255,255,.09);border-radius:9px;overflow:hidden}'
    + '.vexus-forex-panel .vexus-ff-qty button{width:38px;height:40px;border:0;background:rgba(255,255,255,.06);color:#fff;font-size:18px;cursor:pointer}'
    + '.vexus-forex-panel .vexus-ff-qty input{flex:1;border:0!important;background:transparent!important;box-shadow:none!important;text-align:center;height:40px;color:#fff}'
    + '.vexus-forex-panel .vexus-ff-hidden{display:none!important}";';  document.head.appendChild(style);

  function textOf(el) { return (el && el.innerText ? el.innerText : '').trim(); }
  function nativePrice() {
    var box = document.querySelector('.trade-box-top .new-order-price, .trade-box-top .last-price, .trade-box-top .ticker-price');
    if (box && textOf(box)) return textOf(box).replace(/[^0-9.]/g, '');
    var root = document.querySelector('.trade-box-top');
    var m = root ? textOf(root).match(/([0-9]{2,}[.,][0-9]{2,})/) : null;
    return m ? m[1].replace(',', '') : '0';
  }
  function nativeQty() {
    var inputs = document.querySelectorAll('.trade-box-top .top-right input[type=text]');
    for (var i = 0; i < inputs.length; i++) {
      var v = parseFloat((inputs[i].value || '').replace(/,/g, ''));
      if (!isNaN(v) && v > 0) return v;
    }
    return 0;
  }
  function updateEstimate(card) {
    if (!card) return;
    var price = parseFloat(nativePrice()) || 0;
    var qty = nativeQty();
    var levEl = document.querySelector('.trade-box-top .top-right .lever, .trade-box-top .top-right [class*=lever]');
    var lev = 20;
    var m = levEl ? textOf(levEl).match(/([0-9]+)\s*X/i) : null;
    if (m) lev = parseInt(m[1], 10);
    var margin = qty * price;
    var lines = card.querySelectorAll('.line b');
    if (lines.length >= 4) {
      lines[0].textContent = price.toFixed(2);
      lines[1].textContent = qty;
      lines[2].textContent = margin.toFixed(2) + ' USDT';
      lines[3].textContent = ''.replace('', '');
    }
  }
  function enhance() {
    var panel = document.querySelector('.trade-box-top .top-right .place-order-inner-common');
    if (!panel || panel.querySelector('.vexus-forex-tabs')) return false;
    panel.classList.add('vexus-forex-panel');
    var tabs = document.createElement('div');
    tabs.className = 'vexus-forex-tabs';
    tabs.innerHTML = '<button type="button" class="active">市场价格</button><button type="button">挂单中订单</button>';
    var title = document.createElement('div');
    title.className = 'vexus-forex-title';
    title.textContent = '市场价格';
    panel.insertBefore(title, panel.firstChild);
    panel.insertBefore(tabs, title);
    var pending = document.createElement('div');
    pending.className = 'vexus-pending-pane';
    pending.textContent = '暂无挂单';
    panel.appendChild(pending);
    var card = document.createElement('div');
    card.className = 'vexus-forex-estimate';
    card.innerHTML = '<div class="line"><span>当前价格</span><b>--</b></div><div class="line"><span>购买数量</span><b>0</b></div><div class="line"><span>预估保证金</span><b>0 USDT</b></div><div class="line"><span>可用余额</span><b>--</b></div>';

    var amountInput = panel.querySelector('.trading-input');
    var amountBox = null;
    if (amountInput) {
      amountBox = amountInput.closest('.trading-session-box');
    }

    var controls = document.createElement('div');
    controls.innerHTML = '<div class="vexus-ff-row"><div class="vexus-ff-label">杠杆</div><div class="vexus-ff-control"><span>20x</span><span>▼</span></div></div>' +
      '<div class="vexus-ff-row vexus-ff-grid"><div class="vexus-ff-toggle"><span>止损价格</span><i></i></div><div class="vexus-ff-toggle"><span>止盈价格</span><i></i></div></div>';
    panel.insertBefore(controls, amountBox || card);

    if (amountInput) {
      var qty = document.createElement('div');
      qty.className = 'vexus-ff-row';
      qty.innerHTML = '<div class="vexus-ff-label">购买数量</div><div class="vexus-ff-qty"><button type="button" data-vx-minus>−</button><input type="text" readonly><button type="button" data-vx-plus>+</button></div>';
      var qtyInput = qty.querySelector('input');
      function syncQty() { qtyInput.value = amountInput.value || 0; }
      syncQty();
      qty.querySelector('[data-vx-minus]').onclick = function () {
        var v = Math.max(0, (parseFloat(amountInput.value) || 0) - 1);
        amountInput.value = v;
        amountInput.dispatchEvent(new Event('input', { bubbles: true }));
        amountInput.dispatchEvent(new Event('change', { bubbles: true }));
        syncQty();
      };
      qty.querySelector('[data-vx-plus]').onclick = function () {
        var v = (parseFloat(amountInput.value) || 0) + 1;
        amountInput.value = v;
        amountInput.dispatchEvent(new Event('input', { bubbles: true }));
        amountInput.dispatchEvent(new Event('change', { bubbles: true }));
        syncQty();
      };
      amountInput.addEventListener('input', syncQty);
      panel.insertBefore(qty, amountBox || card);
    }

    var nativeBtn = panel.querySelector('.buy-but-centent, .buy-but-cententTwo, .buy-button, .trade-submit');
    if (nativeBtn && nativeBtn.parentNode === panel) panel.insertBefore(card, nativeBtn); else panel.appendChild(card);
    var pos = document.createElement('div');
    pos.className = 'vexus-forex-title';
    pos.style.marginTop = '16px';
    pos.textContent = '持仓';
    var posEmpty = document.createElement('div');
    posEmpty.className = 'vexus-pending-pane';
    posEmpty.style.display = 'block';
    posEmpty.textContent = '暂无持仓';
    panel.appendChild(pos);
    panel.appendChild(posEmpty);
    tabs.querySelectorAll('button')[0].onclick = function () {
      tabs.querySelectorAll('button').forEach(function (b) { b.classList.remove('active'); });
      this.classList.add('active');
      Array.prototype.forEach.call(panel.children, function (el) {
        if (el !== tabs && el !== title && el !== pending && el !== card) el.style.display = '';
      });
      pending.style.display = 'none';
      card.style.display = '';
    };
    tabs.querySelectorAll('button')[1].onclick = function () {
      tabs.querySelectorAll('button').forEach(function (b) { b.classList.remove('active'); });
      this.classList.add('active');
      Array.prototype.forEach.call(panel.children, function (el) {
        if (el !== tabs && el !== title && el !== pending && el !== card) el.style.display = 'none';
      });
      pending.style.display = 'block';
      card.style.display = 'none';
    };
    var timer = setInterval(function () { updateEstimate(card); }, 1200);
    updateEstimate(card);
    return true;
  }
  var tries = 0;
  var t = setInterval(function () {
    tries++;
    if (enhance() || tries > 80) clearInterval(t);
  }, 500);
})();
