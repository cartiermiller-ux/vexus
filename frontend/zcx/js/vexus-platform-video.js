(function () {
  'use strict';
  // 2026-11-29 按需求移除市场页平台视频（保留大图 hero 视频）。
  // 此脚本仅用于清理历史页面里可能已存在的 #vexus-platform-video 节点。
  function remove() {
    var el = document.getElementById('vexus-platform-video');
    if (el && el.parentNode) el.parentNode.removeChild(el);
  }
  remove();
  setInterval(remove, 1000);
})();
