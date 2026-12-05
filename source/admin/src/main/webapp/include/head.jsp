<%@ page language="java" pageEncoding="utf-8"%>

<meta charset="utf-8">
<meta http-equiv="X-UA-Compatible" content="IE=edge">
<meta name="viewport" content="width=device-width, initial-scale=1">

<title><%@ include file="sitename.jsp"%></title>

<link href="<%=basePath%>css/root.css" rel="stylesheet">

<%-- <link rel="stylesheet" href="<%=basePath%>backend-style/css/bootstrap-datetimepicker.min.css"> --%> 
<link rel="stylesheet" href="<%=basePath%>css/bootstrap-datetimepicker.min.css">
<script id="vexus-admin-local-time">
(function(){
  if (window.__vexusAdminLocalTime) return;
  window.__vexusAdminLocalTime = true;
  /* [2026-12-05] 后台管理面板时间统一显示为欧洲时区 Europe/Berlin（原始为北京时间 UTC+8） */
  var RE_FULL = /^(\d{4})-(\d{2})-(\d{2})[ T](\d{2}):(\d{2})(?::(\d{2}))?$/;
  var RE_SHORT = /^(\d{2})-(\d{2})[ ](\d{2}):(\d{2})(?::(\d{2}))?$/;
  var done = new WeakSet();
  var DTF = null;
  try {
    DTF = new Intl.DateTimeFormat('en-GB', { timeZone: 'Europe/Berlin',
      year: 'numeric', month: '2-digit', day: '2-digit',
      hour: '2-digit', minute: '2-digit', second: '2-digit', hour12: false });
  } catch (e) { DTF = null; }
  function pad(n){ return (n < 10 ? '0' : '') + n; }
  function euOffset(utcMs){
    var d = new Date(utcMs), y = d.getUTCFullYear();
    function lastSundayUTC(year, month){
      var last = new Date(Date.UTC(year, month + 1, 0));
      return Date.UTC(year, month, last.getUTCDate() - last.getUTCDay(), 1, 0, 0);
    }
    return (utcMs >= lastSundayUTC(y, 2) && utcMs < lastSundayUTC(y, 9)) ? 120 : 60;
  }
  function fmtEU(utcMs, withSec, shortFmt){
    if (DTF) {
      try {
        var parts = DTF.formatToParts(new Date(utcMs)), p = {};
        for (var i = 0; i < parts.length; i++) p[parts[i].type] = parts[i].value;
        var hh = (p.hour === '24') ? '00' : p.hour;
        if (shortFmt) return p.day + '.' + p.month + ' ' + hh + ':' + p.minute + (withSec ? ':' + p.second : '');
        return p.day + '.' + p.month + '.' + p.year + ' ' + hh + ':' + p.minute + (withSec ? ':' + p.second : '');
      } catch (e) {}
    }
    var d2 = new Date(utcMs + euOffset(utcMs) * 60000);
    if (shortFmt) return pad(d2.getUTCDate()) + '.' + pad(d2.getUTCMonth() + 1) + ' ' +
           pad(d2.getUTCHours()) + ':' + pad(d2.getUTCMinutes()) + (withSec ? ':' + pad(d2.getUTCSeconds()) : '');
    return pad(d2.getUTCDate()) + '.' + pad(d2.getUTCMonth() + 1) + '.' + d2.getUTCFullYear() + ' ' +
           pad(d2.getUTCHours()) + ':' + pad(d2.getUTCMinutes()) + (withSec ? ':' + pad(d2.getUTCSeconds()) : '');
  }
  function convert(node){
    try{
      if (!node || !node.nodeValue || done.has(node)) return;
      var raw = node.nodeValue, t = raw.trim(), utc = null, withSec = false, shortFmt = false;
      var m = RE_FULL.exec(t);
      if (m) {
        utc = Date.UTC(+m[1], +m[2]-1, +m[3], +m[4]-8, +m[5], +(m[6] || 0));
        withSec = !!m[6];
      } else {
        m = RE_SHORT.exec(t);
        if (!m) return;
        var y = new Date().getUTCFullYear();
        var bj = Date.UTC(y, +m[1]-1, +m[2], +m[3]-8, +m[4], +(m[5] || 0));
        if (bj > Date.now() + 36*3600*1000) bj = Date.UTC(y-1, +m[1]-1, +m[2], +m[3]-8, +m[4], +(m[5] || 0));
        utc = bj; withSec = !!m[5]; shortFmt = true;
      }
      var out = fmtEU(utc, withSec, shortFmt);
      if (out === t) { done.add(node); return; }
      node.nodeValue = raw.replace(t, out);
      done.add(node);
    }catch(e){}
  }
  function walk(root){
    try{
      if (!root) return;
      if (root.nodeType === 3) { convert(root); return; }
      if (root.nodeType !== 1) return;
      var tag = root.tagName;
      if (tag === 'SCRIPT' || tag === 'STYLE' || tag === 'TEXTAREA' || tag === 'INPUT' || tag === 'OPTION' || tag === 'SELECT') return;
      var w = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, null, false), n;
      while ((n = w.nextNode())) convert(n);
    }catch(e){}
  }
  function boot(){
    walk(document.body);
    try {
      if (window.MutationObserver) {
        new MutationObserver(function(muts){
          for (var i = 0; i < muts.length; i++) {
            var nodes = muts[i].addedNodes || [];
            for (var j = 0; j < nodes.length; j++) walk(nodes[j]);
          }
        }).observe(document.body, { childList: true, subtree: true });
      }
    } catch (e) {}
    setInterval(function(){ walk(document.body); }, 2000);
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', boot);
  else boot();
})();
</script>
