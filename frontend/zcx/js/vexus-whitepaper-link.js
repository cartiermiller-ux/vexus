(function () {
  'use strict';
  if (window.__vexusWhitepaperLink) return;
  window.__vexusWhitepaperLink = true;

  function addLink() {
    var header = document.querySelector('.page-header-content.page-header-box');
    if (!header) return false;
    if (document.getElementById('vx-whitepaper-link')) return true;

    var link = document.createElement('a');
    link.id = 'vx-whitepaper-link';
    link.href = '/whitepaper/';
    link.target = '_blank';
    link.rel = 'noopener';
    link.textContent = '白皮书';
    link.style.cssText = 'display:inline-flex;align-items:center;height:52px;line-height:52px;padding:0 18px;' +
      'font-size:14px;font-weight:700;color:#fff;text-decoration:none;white-space:nowrap;' +
      'letter-spacing:0;';

    var right = header.querySelector('.right-page-header');
    if (right) {
      right.insertBefore(link, right.firstChild);
    } else {
      header.appendChild(link);
    }
    return true;
  }

  setInterval(addLink, 500);
  setTimeout(addLink, 700);
})();
