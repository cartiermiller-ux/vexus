(function () {
  'use strict';
  if (window.__vexusCoinStrip) return;
  window.__vexusCoinStrip = true;

  // 首页「选择自 超过150加密货币」下方滚动币种图标：
  // 原始组件引用的是字母占位图 more-icon.0ae3705e.svg，
  // 这里替换为真实币种 Logo 长图 more-icon-real.svg。
  var SRC = '/img/more-icon-real.svg?v=20261129';

  function fix() {
    var imgs = document.querySelectorAll('.currency .more img');
    if (!imgs.length) return false;
    for (var i = 0; i < imgs.length; i++) {
      var img = imgs[i];
      if (img.getAttribute('src') !== SRC) {
        img.setAttribute('src', SRC);
      }
    }
    return true;
  }

  setInterval(fix, 800);
  document.addEventListener('DOMContentLoaded', fix);
  window.addEventListener('load', fix);
  fix();
})();
