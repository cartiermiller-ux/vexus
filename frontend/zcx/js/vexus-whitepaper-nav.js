/*!
 * Vexus Whitepaper — top navigation entry
 * 在 Vexus 交易站（mt5.vexus.us.com）注入“白皮书 / Whitepaper”入口：
 *   PC：顶部主导航“推广中心”之后新增一项
 *   手机：顶部注册按钮旁的小入口 + 汉堡菜单中的一项
 * 接入方式：在站点 index.html 的 </body> 前加一行
 *   <script src="/js/vexus-whitepaper-nav.js" defer></script>
 * 本脚本幂等、异常自捕获，不影响站点原有逻辑；下线时删除 script 标签即可。
 */
(function () {
  if (window.__vexusWpEntry) return;
  window.__vexusWpEntry = true;

  var WP_URL = '/whitepaper/';
  var ICON = 'data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHdpZHRoPSIyNCIgaGVpZ2h0PSIyNCIgdmlld0JveD0iMCAwIDI0IDI0IiBmaWxsPSJub25lIiBzdHJva2U9IndoaXRlIiBzdHJva2Utd2lkdGg9IjEuNSIgc3Ryb2tlLWxpbmVjYXA9InJvdW5kIiBzdHJva2UtbGluZWpvaW49InJvdW5kIj48cGF0aCBkPSJNNyAzaDdsNCA0djE0SDd6Ii8+PHBhdGggZD0iTTE0IDN2NWg1Ii8+PHBhdGggZD0iTTEwIDEzaDZNMTAgMTdoNCIvPjwvc3ZnPg==';
  var STYLE_ID = 'vexus-wp-entry-style';

  function langCode() {
    try {
      return String(localStorage.getItem('vexusLang') || document.documentElement.lang || 'en').toLowerCase();
    } catch (e) {
      return 'en';
    }
  }

  function label() {
    return /^zh/.test(langCode()) ? '白皮书' : 'Whitepaper';
  }

  function ensureStyle() {
    if (document.getElementById(STYLE_ID)) return;
    var s = document.createElement('style');
    s.id = STYLE_ID;
    s.textContent = [
      '.child-menu-btnAll .child-menu-btn{white-space:nowrap;flex:0 0 auto}',
      'a.vexus-wp-nav-btn{text-decoration:none!important}',
      'a.vexus-wp-mobile{text-decoration:none!important}',
      'a.vexus-wp-wap{text-decoration:none!important}',
      'a.vexus-wp-menu{text-decoration:none!important;display:flex}',
      'a.vexus-wp-menu .makeListBody{color:inherit}'
    ].join('\n');
    (document.head || document.documentElement).appendChild(s);
  }

  function desktop() {
    var header = document.querySelector('.page-header-content.page-header-box');
    if (!header || header.querySelector('.vexus-wp-nav')) return;
    var left = header.querySelector('.left-page-header');
    var wrap = document.createElement('div');
    wrap.className = 'dropdown vexus-wp-nav';
    wrap.setAttribute('data-v-33877ad3', '');
    var a = document.createElement('a');
    a.className = 'dropbtn vexus-wp-nav-btn';
    a.setAttribute('data-v-33877ad3', '');
    a.setAttribute('data-vx-skip', '');
    a.href = WP_URL;
    a.target = '_blank';
    a.rel = 'noopener';
    a.textContent = label();
    wrap.appendChild(a);
    if (left && left.parentNode === header) header.insertBefore(wrap, left.nextSibling);
    else header.appendChild(wrap);
  }

  function mobileChip() {
    var box = document.querySelector('.page-header-content-move .child-menu-btnAll');
    if (!box || box.querySelector('.vexus-wp-mobile')) return;
    var a = document.createElement('a');
    a.className = 'vexus-wp-mobile';
    a.setAttribute('data-vx-skip', '');
    a.href = WP_URL;
    a.target = '_blank';
    a.rel = 'noopener';
    a.textContent = label();
    a.style.cssText = [
      'display:inline-flex', 'align-items:center', 'justify-content:center',
      'flex:0 0 auto', 'height:26px', 'padding:0 8px', 'margin-right:8px',
      'border:1px solid rgba(255,255,255,.5)', 'border-radius:6px',
      'color:#fff', 'font-size:11.5px', 'line-height:1', 'font-weight:500',
      'text-decoration:none', 'white-space:nowrap', 'background:rgba(255,255,255,.07)'
    ].join(';');
    var signup = box.querySelector('.child-menu-btn');
    if (signup) box.insertBefore(a, signup);
    else box.appendChild(a);
  }

  function mobileMenu() {
    var popup = document.querySelector('.popupDiv');
    if (!popup || popup.querySelector('.vexus-wp-menu')) return;
    var links = popup.querySelector('.links');
    var a = document.createElement('a');
    a.className = 'makeList vexus-wp-menu';
    a.setAttribute('data-v-33877ad3', '');
    a.setAttribute('data-vx-skip', '');
    a.href = WP_URL;
    a.target = '_blank';
    a.rel = 'noopener';
    a.style.color = '#fff';
    a.style.textDecoration = 'none';
    var body = document.createElement('div');
    body.className = 'makeListBody';
    body.setAttribute('data-v-33877ad3', '');
    var img = document.createElement('img');
    img.className = 'makeListBodyImg';
    img.setAttribute('data-v-33877ad3', '');
    img.src = ICON;
    img.alt = '';
    var txt = document.createElement('div');
    txt.setAttribute('data-v-33877ad3', '');
    txt.style.color = '#fff';
    txt.textContent = label();
    body.appendChild(img);
    body.appendChild(txt);
    a.appendChild(body);
    if (links && links.parentNode === popup) popup.insertBefore(a, links);
    else popup.appendChild(a);
  }

  function wapHeader() {
    if (location.pathname.indexOf('/wap') !== 0) return;
    var top = document.querySelector('.top_logo');
    var rg = top && top.querySelector('.rg_top');
    if (!rg || rg.querySelector('.vexus-wp-wap')) return;
    var a = document.createElement('a');
    a.className = 'vexus-wp-wap';
    a.setAttribute('data-vx-skip', '');
    a.href = WP_URL;
    a.target = '_self';
    a.rel = 'noopener';
    a.textContent = label();
    a.style.cssText = [
      'display:inline-flex', 'align-items:center', 'justify-content:center',
      'flex:0 0 auto', 'height:26px', 'padding:0 10px', 'margin-right:8px',
      'border:1px solid rgba(255,255,255,.4)', 'border-radius:13px',
      'color:#fff', 'font-size:12px', 'line-height:1', 'font-weight:500',
      'text-decoration:none', 'white-space:nowrap', 'background:rgba(255,255,255,.08)'
    ].join(';');
    rg.insertBefore(a, rg.firstChild);
  }

  function inject() {
    try {
      ensureStyle();
      desktop();
      mobileChip();
      mobileMenu();
      wapHeader();
    } catch (e) { /* never break the host page */ }
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', inject);
  }
  inject();
  // SPA 路由 / 汉堡菜单弹层会动态重绘：MutationObserver + 定时兜底，幂等补挂
  try {
    var scheduled = false;
    var mo = new MutationObserver(function () {
      if (scheduled) return;
      scheduled = true;
      setTimeout(function () { scheduled = false; inject(); }, 100);
    });
    mo.observe(document.documentElement, { childList: true, subtree: true });
  } catch (e) { /* ignore */ }
  setInterval(inject, 800);
})();
