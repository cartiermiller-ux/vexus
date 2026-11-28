/*!
 * Vexus WAP — language flag icon fix
 * 手机站 /wap/#/language 的语言图标使用 data:image/svg+xml URI，但 SVG 里颜色值的 "#"
 * 没有 URL 编码，浏览器会把 "#" 之后当作 fragment 截断，导致图标空白。
 * 这里在渲染后把这类 SVG 重新编码（# -> %23）再写回，图标即可恢复。
 * 只影响 data:image/svg+xml 的图片，异常自捕获，幂等。
 */
(function () {
  var FLAG_ATTR = 'data-vx-flag-fixed';

  function fixFlags() {
    try {
      if (location.hash.indexOf('/language') < 0) return;
      var imgs = document.querySelectorAll('img[src^="data:image/svg+xml"]');
      for (var i = 0; i < imgs.length; i++) {
        var img = imgs[i];
        if (img.getAttribute(FLAG_ATTR)) continue;
        if (img.naturalWidth > 0) { img.setAttribute(FLAG_ATTR, 'ok'); continue; }
        var src = img.getAttribute('src') || '';
        var comma = src.indexOf(',');
        if (comma < 0) continue;
        try {
          var raw = decodeURIComponent(src.slice(comma + 1));
          img.src = 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(raw);
          img.setAttribute(FLAG_ATTR, '1');
        } catch (e) { /* ignore this image */ }
      }
    } catch (e) { /* never break the host page */ }
  }

  function schedule() {
    setTimeout(fixFlags, 80);
    setTimeout(fixFlags, 400);
    setTimeout(fixFlags, 1200);
  }

  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', schedule);
  else schedule();
  window.addEventListener('hashchange', schedule);
  setInterval(fixFlags, 1000);
})();
