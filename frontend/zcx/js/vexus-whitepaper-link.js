(function () {
  'use strict';
  if (window.__vexusWhitepaperLink) return;
  window.__vexusWhitepaperLink = true;

  function addLink() {
    var header = document.querySelector('.page-header-content.page-header-box');
    if (!header) return false;
    if (document.getElementById('vx-whitepaper-link')) return true;

    var right = header.querySelector('.right-page-header');
    if (!right) return false;

    // 克隆一个现有导航项（.child-menu-title），让其字体/间距/颜色与其它菜单完全一致
    var ref = right.querySelector('.child-menu-title:not(.child-menu-btn)') || right.querySelector('.child-menu-title');
    var item;
    if (ref) {
      item = ref.cloneNode(false); // 只复制外层属性（含 data-v-xxx、class、style）
    } else {
      item = document.createElement('div');
      item.className = 'child-menu-title';
    }
    item.removeAttribute('id');
    item.style.cursor = 'pointer';

    var a = document.createElement('a');
    a.id = 'vx-whitepaper-link';
    a.href = '/whitepaper/';
    a.target = '_blank';
    a.rel = 'noopener';
    a.textContent = '白皮书';
    a.style.cssText = 'color:inherit;text-decoration:none;display:block;font:inherit;line-height:inherit;';
    item.appendChild(a);

    if (ref) {
      right.insertBefore(item, ref);
    } else {
      right.insertBefore(item, right.firstChild);
    }
    return true;
  }

  setInterval(addLink, 500);
  setTimeout(addLink, 700);
})();
