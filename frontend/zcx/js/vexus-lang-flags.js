(function () {
  'use strict';
  if (window.__vexusLangFlags) return;
  window.__vexusLangFlags = true;

  var MAP = {
    'Italiano': 'it',
    'Español': 'es',
    'Português': 'pt',
    'Русский': 'ru',
    'العربية': 'ar',
    'Türkçe': 'tr',
    'Tiếng Việt': 'vi',
    'ไทย': 'th'
  };

  function fixFlags() {
    var rows = document.querySelectorAll('.lang .lang-padding');
    if (!rows.length) return;
    for (var i = 0; i < rows.length; i++) {
      var row = rows[i];
      var title = row.querySelector('.lang-title');
      if (!title) continue;
      var text = (title.innerText || '').trim();
      var code = null;
      for (var key in MAP) {
        if (text.indexOf(key) >= 0) { code = MAP[key]; break; }
      }
      if (!code) continue;
      var img = title.querySelector('img');
      if (!img || img.getAttribute('data-vx-flag') === '1') continue;
      img.setAttribute('data-vx-flag', '1');
      img.src = '/img/flags/' + code + '.svg';
      img.style.objectFit = 'cover';
    }
  }

  setInterval(fixFlags, 500);
  setTimeout(fixFlags, 700);
})();
