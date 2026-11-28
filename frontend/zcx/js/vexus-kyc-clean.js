(function () {
  'use strict';
  if (window.__vexusKycClean) return;
  window.__vexusKycClean = true;

  function clean() {
    var roots = document.querySelectorAll('.authentication, .identity');
    for (var r = 0; r < roots.length; r++) {
      var root = roots[r];
      var wraps = root.querySelectorAll('.upload-wrap');
      if (!wraps.length) continue;

      if (wraps.length >= 3) {
        function cardOf(w) {
          return (w.closest && (w.closest('.items-center') || w.closest('.text-center'))) || w.parentElement;
        }
        var cards = [cardOf(wraps[0]), cardOf(wraps[1]), cardOf(wraps[2])];
        if (cards[2]) cards[2].style.display = 'none';
        var row = cards[0] && cards[0].parentElement;
        if (row) {
          row.style.justifyContent = 'center';
          row.style.gap = '40px';
        }
      }

      /* 示例图原来是一张包含三张示例的大图，裁成前两张并居中 */
      var exampleNodes = root.querySelectorAll('.titleshili');
      if (!exampleNodes.length) {
        var labels = root.querySelectorAll('div');
        for (var li = 0; li < labels.length; li++) {
          var lab = labels[li];
          if (lab.children && lab.children.length) continue;
          var lt = (lab.innerText || '').replace(/\s+/g, '');
          if (lt === '拍摄示例' || lt === '拍攝示例' || /^shootingexample$/i.test(lt)) {
            exampleNodes = [lab];
            break;
          }
        }
      }
      for (var ei = 0; ei < exampleNodes.length; ei++) {
        var ex = exampleNodes[ei];
        if (ex.children && ex.children.length) continue;
        var img = ex.nextElementSibling;
        if (img && img.tagName === 'IMG') {
          img.src = '/img/kyc-example-2.png';
          img.style.width = '66.66%';
          img.style.display = 'block';
          img.style.margin = '0 auto';
        }
      }

      /* 兜底隐藏“手持证件照”文字块 */
      var nodes = root.querySelectorAll('div');
      for (var i = 0; i < nodes.length; i++) {
        var el = nodes[i];
        if (el.children && el.children.length) continue;
        var t = (el.innerText || '').replace(/\s+/g, '');
        if (t === '手持证件照' || t === '手持身份证照片' || /^hand.?held/i.test(t)) {
          var card = el.closest('.items-center, .text-center') || el.parentElement;
          if (card) card.style.display = 'none';
        }
      }
    }
  }

  setInterval(clean, 500);
  setTimeout(clean, 800);

  /* 交割合约订单确认弹窗：金额输入框稍微放大 */
  function tweakDeliveryAmount() {
    try {
      var popups = document.querySelectorAll('.popup-delivery');
      for (var i = 0; i < popups.length; i++) {
        var input = popups[i].querySelector('input[type="number"]');
        if (!input || input.getAttribute('data-vx-sized') === '1') continue;
        input.setAttribute('data-vx-sized', '1');
        input.style.height = '60px';
        input.style.fontSize = '30px';
        input.style.lineHeight = '60px';
        input.style.padding = '0 4px';
        var row = input.closest('.tabBackground');
        if (row) {
          row.style.paddingTop = '10px';
          row.style.paddingBottom = '10px';
        }
      }
    } catch (e) {}
  }
  setInterval(tweakDeliveryAmount, 500);
  setTimeout(tweakDeliveryAmount, 700);
})();
