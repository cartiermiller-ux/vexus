(function () {
  'use strict';
  window.__vexusRegisterScriptLoaded = true;
var VX_COUNTRIES = [{"c": "AF", "d": "93", "n": "Afghanistan"}, {"c": "AL", "d": "355", "n": "Albania"}, {"c": "DZ", "d": "213", "n": "Algeria"}, {"c": "AS", "d": "1684", "n": "American Samoa"}, {"c": "AD", "d": "376", "n": "Andorra"}, {"c": "AO", "d": "244", "n": "Angola"}, {"c": "AI", "d": "1264", "n": "Anguilla"}, {"c": "AG", "d": "1268", "n": "Antigua and Barbuda"}, {"c": "AR", "d": "54", "n": "Argentina"}, {"c": "AM", "d": "374", "n": "Armenia"}, {"c": "AW", "d": "297", "n": "Aruba"}, {"c": "AU", "d": "61", "n": "Australia"}, {"c": "AT", "d": "43", "n": "Austria"}, {"c": "AZ", "d": "994", "n": "Azerbaijan"}, {"c": "BS", "d": "1242", "n": "Bahamas"}, {"c": "BH", "d": "973", "n": "Bahrain"}, {"c": "BD", "d": "880", "n": "Bangladesh"}, {"c": "BB", "d": "1246", "n": "Barbados"}, {"c": "BY", "d": "375", "n": "Belarus"}, {"c": "BE", "d": "32", "n": "Belgium"}, {"c": "BZ", "d": "501", "n": "Belize"}, {"c": "BJ", "d": "229", "n": "Benin"}, {"c": "BM", "d": "1441", "n": "Bermuda"}, {"c": "BT", "d": "975", "n": "Bhutan"}, {"c": "BO", "d": "591", "n": "Bolivia"}, {"c": "BA", "d": "387", "n": "Bosnia and Herzegovina"}, {"c": "BW", "d": "267", "n": "Botswana"}, {"c": "BV", "d": "47", "n": "Bouvet Island"}, {"c": "BR", "d": "55", "n": "Brazil"}, {"c": "IO", "d": "246", "n": "British Indian Ocean Territory"}, {"c": "VG", "d": "1284", "n": "British Virgin Islands"}, {"c": "BN", "d": "673", "n": "Brunei"}, {"c": "BG", "d": "359", "n": "Bulgaria"}, {"c": "BF", "d": "226", "n": "Burkina Faso"}, {"c": "BI", "d": "257", "n": "Burundi"}, {"c": "KH", "d": "855", "n": "Cambodia"}, {"c": "CM", "d": "237", "n": "Cameroon"}, {"c": "CA", "d": "1204", "n": "Canada"}, {"c": "CV", "d": "238", "n": "Cape Verde"}, {"c": "BQ", "d": "599", "n": "Caribbean Netherlands"}, {"c": "KY", "d": "1345", "n": "Cayman Islands"}, {"c": "CF", "d": "236", "n": "Central African Republic"}, {"c": "TD", "d": "235", "n": "Chad"}, {"c": "CL", "d": "56", "n": "Chile"}, {"c": "CN", "d": "86", "n": "China"}, {"c": "CX", "d": "61", "n": "Christmas Island"}, {"c": "CC", "d": "61", "n": "Cocos (Keeling) Islands"}, {"c": "CO", "d": "57", "n": "Colombia"}, {"c": "KM", "d": "269", "n": "Comoros"}, {"c": "CK", "d": "682", "n": "Cook Islands"}, {"c": "CR", "d": "506", "n": "Costa Rica"}, {"c": "HR", "d": "385", "n": "Croatia"}, {"c": "CU", "d": "53", "n": "Cuba"}, {"c": "CW", "d": "599", "n": "Curaçao"}, {"c": "CY", "d": "357", "n": "Cyprus"}, {"c": "CZ", "d": "420", "n": "Czechia"}, {"c": "CD", "d": "243", "n": "DR Congo"}, {"c": "DK", "d": "45", "n": "Denmark"}, {"c": "DJ", "d": "253", "n": "Djibouti"}, {"c": "DM", "d": "1767", "n": "Dominica"}, {"c": "DO", "d": "1809", "n": "Dominican Republic"}, {"c": "EC", "d": "593", "n": "Ecuador"}, {"c": "EG", "d": "20", "n": "Egypt"}, {"c": "SV", "d": "503", "n": "El Salvador"}, {"c": "GQ", "d": "240", "n": "Equatorial Guinea"}, {"c": "ER", "d": "291", "n": "Eritrea"}, {"c": "EE", "d": "372", "n": "Estonia"}, {"c": "SZ", "d": "268", "n": "Eswatini"}, {"c": "ET", "d": "251", "n": "Ethiopia"}, {"c": "FK", "d": "500", "n": "Falkland Islands"}, {"c": "FO", "d": "298", "n": "Faroe Islands"}, {"c": "FJ", "d": "679", "n": "Fiji"}, {"c": "FI", "d": "358", "n": "Finland"}, {"c": "FR", "d": "33", "n": "France"}, {"c": "GF", "d": "594", "n": "French Guiana"}, {"c": "PF", "d": "689", "n": "French Polynesia"}, {"c": "TF", "d": "262", "n": "French Southern and Antarctic Lands"}, {"c": "GA", "d": "241", "n": "Gabon"}, {"c": "GM", "d": "220", "n": "Gambia"}, {"c": "GE", "d": "995", "n": "Georgia"}, {"c": "DE", "d": "49", "n": "Germany"}, {"c": "GH", "d": "233", "n": "Ghana"}, {"c": "GI", "d": "350", "n": "Gibraltar"}, {"c": "GR", "d": "30", "n": "Greece"}, {"c": "GL", "d": "299", "n": "Greenland"}, {"c": "GD", "d": "1473", "n": "Grenada"}, {"c": "GP", "d": "590", "n": "Guadeloupe"}, {"c": "GU", "d": "1671", "n": "Guam"}, {"c": "GT", "d": "502", "n": "Guatemala"}, {"c": "GG", "d": "44", "n": "Guernsey"}, {"c": "GN", "d": "224", "n": "Guinea"}, {"c": "GW", "d": "245", "n": "Guinea-Bissau"}, {"c": "GY", "d": "592", "n": "Guyana"}, {"c": "HT", "d": "509", "n": "Haiti"}, {"c": "HN", "d": "504", "n": "Honduras"}, {"c": "HK", "d": "852", "n": "Hong Kong"}, {"c": "HU", "d": "36", "n": "Hungary"}, {"c": "IS", "d": "354", "n": "Iceland"}, {"c": "IN", "d": "91", "n": "India"}, {"c": "ID", "d": "62", "n": "Indonesia"}, {"c": "IR", "d": "98", "n": "Iran"}, {"c": "IQ", "d": "964", "n": "Iraq"}, {"c": "IE", "d": "353", "n": "Ireland"}, {"c": "IM", "d": "44", "n": "Isle of Man"}, {"c": "IL", "d": "972", "n": "Israel"}, {"c": "IT", "d": "39", "n": "Italy"}, {"c": "CI", "d": "225", "n": "Ivory Coast"}, {"c": "JM", "d": "1876", "n": "Jamaica"}, {"c": "JP", "d": "81", "n": "Japan"}, {"c": "JE", "d": "44", "n": "Jersey"}, {"c": "JO", "d": "962", "n": "Jordan"}, {"c": "KZ", "d": "76", "n": "Kazakhstan"}, {"c": "KE", "d": "254", "n": "Kenya"}, {"c": "KI", "d": "686", "n": "Kiribati"}, {"c": "XK", "d": "383", "n": "Kosovo"}, {"c": "KW", "d": "965", "n": "Kuwait"}, {"c": "KG", "d": "996", "n": "Kyrgyzstan"}, {"c": "LA", "d": "856", "n": "Laos"}, {"c": "LV", "d": "371", "n": "Latvia"}, {"c": "LB", "d": "961", "n": "Lebanon"}, {"c": "LS", "d": "266", "n": "Lesotho"}, {"c": "LR", "d": "231", "n": "Liberia"}, {"c": "LY", "d": "218", "n": "Libya"}, {"c": "LI", "d": "423", "n": "Liechtenstein"}, {"c": "LT", "d": "370", "n": "Lithuania"}, {"c": "LU", "d": "352", "n": "Luxembourg"}, {"c": "MO", "d": "853", "n": "Macau"}, {"c": "MG", "d": "261", "n": "Madagascar"}, {"c": "MW", "d": "265", "n": "Malawi"}, {"c": "MY", "d": "60", "n": "Malaysia"}, {"c": "MV", "d": "960", "n": "Maldives"}, {"c": "ML", "d": "223", "n": "Mali"}, {"c": "MT", "d": "356", "n": "Malta"}, {"c": "MH", "d": "692", "n": "Marshall Islands"}, {"c": "MQ", "d": "596", "n": "Martinique"}, {"c": "MR", "d": "222", "n": "Mauritania"}, {"c": "MU", "d": "230", "n": "Mauritius"}, {"c": "YT", "d": "262", "n": "Mayotte"}, {"c": "MX", "d": "52", "n": "Mexico"}, {"c": "FM", "d": "691", "n": "Micronesia"}, {"c": "MD", "d": "373", "n": "Moldova"}, {"c": "MC", "d": "377", "n": "Monaco"}, {"c": "MN", "d": "976", "n": "Mongolia"}, {"c": "ME", "d": "382", "n": "Montenegro"}, {"c": "MS", "d": "1664", "n": "Montserrat"}, {"c": "MA", "d": "212", "n": "Morocco"}, {"c": "MZ", "d": "258", "n": "Mozambique"}, {"c": "MM", "d": "95", "n": "Myanmar"}, {"c": "NA", "d": "264", "n": "Namibia"}, {"c": "NR", "d": "674", "n": "Nauru"}, {"c": "NP", "d": "977", "n": "Nepal"}, {"c": "NL", "d": "31", "n": "Netherlands"}, {"c": "NC", "d": "687", "n": "New Caledonia"}, {"c": "NZ", "d": "64", "n": "New Zealand"}, {"c": "NI", "d": "505", "n": "Nicaragua"}, {"c": "NE", "d": "227", "n": "Niger"}, {"c": "NG", "d": "234", "n": "Nigeria"}, {"c": "NU", "d": "683", "n": "Niue"}, {"c": "NF", "d": "672", "n": "Norfolk Island"}, {"c": "KP", "d": "850", "n": "North Korea"}, {"c": "MK", "d": "389", "n": "North Macedonia"}, {"c": "MP", "d": "1670", "n": "Northern Mariana Islands"}, {"c": "NO", "d": "47", "n": "Norway"}, {"c": "OM", "d": "968", "n": "Oman"}, {"c": "PK", "d": "92", "n": "Pakistan"}, {"c": "PW", "d": "680", "n": "Palau"}, {"c": "PS", "d": "970", "n": "Palestine"}, {"c": "PA", "d": "507", "n": "Panama"}, {"c": "PG", "d": "675", "n": "Papua New Guinea"}, {"c": "PY", "d": "595", "n": "Paraguay"}, {"c": "PE", "d": "51", "n": "Peru"}, {"c": "PH", "d": "63", "n": "Philippines"}, {"c": "PN", "d": "64", "n": "Pitcairn Islands"}, {"c": "PL", "d": "48", "n": "Poland"}, {"c": "PT", "d": "351", "n": "Portugal"}, {"c": "PR", "d": "1787", "n": "Puerto Rico"}, {"c": "QA", "d": "974", "n": "Qatar"}, {"c": "CG", "d": "242", "n": "Republic of the Congo"}, {"c": "RO", "d": "40", "n": "Romania"}, {"c": "RU", "d": "73", "n": "Russia"}, {"c": "RW", "d": "250", "n": "Rwanda"}, {"c": "RE", "d": "262", "n": "Réunion"}, {"c": "BL", "d": "590", "n": "Saint Barthélemy"}, {"c": "SH", "d": "290", "n": "Saint Helena, Ascension and Tristan da Cunha"}, {"c": "KN", "d": "1869", "n": "Saint Kitts and Nevis"}, {"c": "LC", "d": "1758", "n": "Saint Lucia"}, {"c": "MF", "d": "590", "n": "Saint Martin"}, {"c": "PM", "d": "508", "n": "Saint Pierre and Miquelon"}, {"c": "VC", "d": "1784", "n": "Saint Vincent and the Grenadines"}, {"c": "WS", "d": "685", "n": "Samoa"}, {"c": "SM", "d": "378", "n": "San Marino"}, {"c": "SA", "d": "966", "n": "Saudi Arabia"}, {"c": "SN", "d": "221", "n": "Senegal"}, {"c": "RS", "d": "381", "n": "Serbia"}, {"c": "SC", "d": "248", "n": "Seychelles"}, {"c": "SL", "d": "232", "n": "Sierra Leone"}, {"c": "SG", "d": "65", "n": "Singapore"}, {"c": "SX", "d": "1721", "n": "Sint Maarten"}, {"c": "SK", "d": "421", "n": "Slovakia"}, {"c": "SI", "d": "386", "n": "Slovenia"}, {"c": "SB", "d": "677", "n": "Solomon Islands"}, {"c": "SO", "d": "252", "n": "Somalia"}, {"c": "ZA", "d": "27", "n": "South Africa"}, {"c": "GS", "d": "500", "n": "South Georgia"}, {"c": "KR", "d": "82", "n": "South Korea"}, {"c": "SS", "d": "211", "n": "South Sudan"}, {"c": "ES", "d": "34", "n": "Spain"}, {"c": "LK", "d": "94", "n": "Sri Lanka"}, {"c": "SD", "d": "249", "n": "Sudan"}, {"c": "SR", "d": "597", "n": "Suriname"}, {"c": "SJ", "d": "4779", "n": "Svalbard and Jan Mayen"}, {"c": "SE", "d": "46", "n": "Sweden"}, {"c": "CH", "d": "41", "n": "Switzerland"}, {"c": "SY", "d": "963", "n": "Syria"}, {"c": "ST", "d": "239", "n": "São Tomé and Príncipe"}, {"c": "TW", "d": "886", "n": "Taiwan"}, {"c": "TJ", "d": "992", "n": "Tajikistan"}, {"c": "TZ", "d": "255", "n": "Tanzania"}, {"c": "TH", "d": "66", "n": "Thailand"}, {"c": "TL", "d": "670", "n": "Timor-Leste"}, {"c": "TG", "d": "228", "n": "Togo"}, {"c": "TK", "d": "690", "n": "Tokelau"}, {"c": "TO", "d": "676", "n": "Tonga"}, {"c": "TT", "d": "1868", "n": "Trinidad and Tobago"}, {"c": "TN", "d": "216", "n": "Tunisia"}, {"c": "TR", "d": "90", "n": "Turkey"}, {"c": "TM", "d": "993", "n": "Turkmenistan"}, {"c": "TC", "d": "1649", "n": "Turks and Caicos Islands"}, {"c": "TV", "d": "688", "n": "Tuvalu"}, {"c": "UG", "d": "256", "n": "Uganda"}, {"c": "UA", "d": "380", "n": "Ukraine"}, {"c": "AE", "d": "971", "n": "United Arab Emirates"}, {"c": "GB", "d": "44", "n": "United Kingdom"}, {"c": "US", "d": "1201", "n": "United States"}, {"c": "UM", "d": "268", "n": "United States Minor Outlying Islands"}, {"c": "VI", "d": "1340", "n": "United States Virgin Islands"}, {"c": "UY", "d": "598", "n": "Uruguay"}, {"c": "UZ", "d": "998", "n": "Uzbekistan"}, {"c": "VU", "d": "678", "n": "Vanuatu"}, {"c": "VA", "d": "3906698", "n": "Vatican City"}, {"c": "VE", "d": "58", "n": "Venezuela"}, {"c": "VN", "d": "84", "n": "Vietnam"}, {"c": "WF", "d": "681", "n": "Wallis and Futuna"}, {"c": "EH", "d": "2125288", "n": "Western Sahara"}, {"c": "YE", "d": "967", "n": "Yemen"}, {"c": "ZM", "d": "260", "n": "Zambia"}, {"c": "ZW", "d": "263", "n": "Zimbabwe"}, {"c": "AX", "d": "35818", "n": "Åland Islands"}];

  var VX_LANG = function () {
    try {
      var l = (localStorage.getItem('localLan') || localStorage.getItem('lang') || navigator.language || 'en').toLowerCase();
      return l.indexOf('zh') === 0 ? 'zh' : 'en';
    } catch (e) { return 'en'; }
  };
  var VX_TEXT = {
    zh: {
      entry: '手机号注册（短信验证码）',
      modalTitle: '手机号注册',
      modalSub: '使用手机号 + 短信验证码创建 VEXUS 账户',
      phone: '手机号', phonePh: '请输入手机号',
      smsCode: '短信验证码', codePh: '请输入验证码', emailCodePh: '请输入邮箱验证码',
      loginPwd: '登录密码', loginPwdPh: '6-12 位密码',
      confirmPwd: '确认登录密码', confirmPwdPh: '再次输入密码',
      fundPwd: '资金密码', fundPh: '6 位数字资金密码',
      inviteLabel: '邀请码（选填）', invitePh: '邀请码',
      register: '注册', registering: '注册中...',
      getCode: '获取验证码', sending: '发送中...',
      sentSms: '验证码已发送，请查收短信', sentEmail: '验证码已发送，请查收邮箱',
      selectCountry: '请选择国家/区号', invalidPhone: '请输入正确的手机号', invalidEmail: '请输入正确的邮箱',
      codeRequired: '请输入验证码', pwdLen: '密码至少 6 位', pwdMismatch: '两次密码不一致',
      fundLen: '资金密码必须是 6 位数字', success: '注册成功', failed: '注册失败，请检查信息',
      network: '网络异常，请稍后重试', sendFailed: '验证码发送失败',
      help: '验证码由 Laaffic 短信通道发送；如未收到请检查手机号或稍后重试。'
    },
    en: {
      entry: 'Phone sign-up (SMS code)',
      modalTitle: 'Phone sign-up',
      modalSub: 'Create a VEXUS account with your phone number and SMS code',
      phone: 'Phone number', phonePh: 'Enter phone number',
      smsCode: 'SMS code', codePh: 'Enter verification code', emailCodePh: 'Enter email verification code',
      loginPwd: 'Login password', loginPwdPh: '6-12 characters',
      confirmPwd: 'Confirm password', confirmPwdPh: 'Re-enter password',
      fundPwd: 'Fund password', fundPh: '6-digit fund password',
      inviteLabel: 'Invitation code (optional)', invitePh: 'Invitation code',
      register: 'Sign up', registering: 'Signing up...',
      getCode: 'Get code', sending: 'Sending...',
      sentSms: 'Code sent, please check your SMS', sentEmail: 'Code sent, please check your email',
      selectCountry: 'Select country/region code', invalidPhone: 'Enter a valid phone number', invalidEmail: 'Enter a valid email',
      codeRequired: 'Enter the verification code', pwdLen: 'Password must be 6-12 characters', pwdMismatch: 'Passwords do not match',
      fundLen: 'Fund password must be 6 digits', success: 'Registration successful', failed: 'Registration failed, please check your information',
      network: 'Network error, please try again', sendFailed: 'Failed to send code',
      help: 'Sent via Laaffic SMS; if not received, check your number or try again.'
    }
  };
  function T(k) {
    var lang = VX_LANG();
    return (VX_TEXT[lang] && VX_TEXT[lang][k]) || VX_TEXT.zh[k] || k;
  }

  var VX_DIAL_ISO = {};
  (function () {
    for (var i = 0; i < VX_COUNTRIES.length; i++) {
      var c = VX_COUNTRIES[i];
      if (!VX_DIAL_ISO[c.d]) VX_DIAL_ISO[c.d] = c.c;
    }
    // shared dial codes: preferred ISO code
    VX_DIAL_ISO['1'] = 'US';
    VX_DIAL_ISO['7'] = 'RU';
    VX_DIAL_ISO['44'] = 'GB';
    VX_DIAL_ISO['61'] = 'AU';
    VX_DIAL_ISO['64'] = 'NZ';
    VX_DIAL_ISO['212'] = 'MA';
  })();

  var VX_CA_AREA = {204:1,226:1,236:1,249:1,250:1,257:1,263:1,289:1,306:1,343:1,354:1,365:1,367:1,368:1,403:1,416:1,418:1,428:1,431:1,437:1,438:1,450:1,468:1,474:1,506:1,514:1,519:1,548:1,579:1,581:1,584:1,587:1,604:1,613:1,639:1,647:1,672:1,683:1,705:1,709:1,742:1,753:1,778:1,780:1,782:1,807:1,819:1,825:1,867:1,873:1,879:1,902:1,905:1,942:1};

  function vxRegionIso(dial, phone) {
    if (!dial) return '';
    if (dial === '1') {
      var area = parseInt((phone || '').substring(0, 3), 10);
      return VX_CA_AREA[area] ? 'CA' : 'US';
    }
    return VX_DIAL_ISO[dial] || '';
  }

  function vxIsoForDial(dial) {
    if (!dial) return '';
    return VX_DIAL_ISO[dial] || '';
  }

  var VX_ZH_ISO = {
    '加拿大': 'CA', '美国': 'US', '中国': 'CN', '中国香港': 'HK', '香港': 'HK',
    '中国澳门': 'MO', '澳门': 'MO', '中国台湾': 'TW', '台湾': 'TW',
    '英国': 'GB', '日本': 'JP', '韩国': 'KR', '新加坡': 'SG', '马来西亚': 'MY',
    '澳大利亚': 'AU', '新西兰': 'NZ', '印度': 'IN', '印度尼西亚': 'ID',
    '菲律宾': 'PH', '泰国': 'TH', '越南': 'VN', '巴基斯坦': 'PK',
    '孟加拉国': 'BD', '尼日利亚': 'NG', '南非': 'ZA', '巴西': 'BR',
    '墨西哥': 'MX', '阿根廷': 'AR', '德国': 'DE', '法国': 'FR',
    '意大利': 'IT', '西班牙': 'ES', '荷兰': 'NL', '瑞士': 'CH',
    '俄罗斯': 'RU', '土耳其': 'TR', '阿联酋': 'AE', '沙特阿拉伯': 'SA'
  };
  function vxIsoFromName(name, dial) {
    var n = (name || '').replace(/\s+/g, '');
    if (/canada|加拿大/i.test(n)) return 'CA';
    if (/unitedstates|美国/i.test(n)) return 'US';
    if (VX_ZH_ISO[n]) return VX_ZH_ISO[n];
    var lower = (name || '').toLowerCase().replace(/\s+/g, '');
    for (var i = 0; i < VX_COUNTRIES.length; i++) {
      var cn = VX_COUNTRIES[i].n.toLowerCase().replace(/\s+/g, '');
      if (cn === lower) return VX_COUNTRIES[i].c;
    }
    return VX_DIAL_ISO[dial] || '';
  }
  if (!window.__vxCountryClickBound) {
    window.__vxCountryClickBound = true;
    document.addEventListener('click', function (e) {
      var item = e.target.closest ? e.target.closest('.list-view') : null;
      if (!item) return;
      var text = (item.innerText || '').replace(/\s+/g, ' ').trim();
      var span = item.querySelector('span');
      var dial = span ? (span.innerText || '').replace(/\D/g, '') : '';
      var name = text.replace(/\+?\d[\d\s-]*$/g, '').trim();
      var iso = vxIsoFromName(name, dial);
      if (iso) {
        window.__vxSelectedISO = iso;
        window.__vxSelectedDial = dial;
        setTimeout(updateWapRegionCode, 80);
      }
    }, true);
  }

  function updateWapRegionCode() {
    var area = document.querySelector('.register .areaCode');
    if (!area) return;
    var span = area.querySelector('span');
    if (!span) return;
    var dial = (span.innerText || '').replace(/\D/g, '');
    if (!dial) return;
    var ph = null;
    var inputs = document.querySelectorAll('.register input');
    for (var i = 0; i < inputs.length; i++) {
      if ((inputs[i].placeholder || '').indexOf('手机号') >= 0) { ph = inputs[i]; break; }
    }
    var phone = ph ? (ph.value || '').replace(/\D/g, '') : '';
    var em = area.querySelector('.vx-region-code');
    if (!em) {
      em = document.createElement('em');
      em.className = 'vx-region-code';
      span.insertAdjacentElement('afterend', em);
    }
    var iso = '';
    if (window.__vxSelectedISO && (!window.__vxSelectedDial || window.__vxSelectedDial === dial)) {
      iso = window.__vxSelectedISO;
    }
    if (!iso) {
      iso = dial === '1' ? vxRegionIso(dial, phone) : vxIsoForDial(dial);
    }
    if (em.textContent !== iso) em.textContent = iso;
  }


  var MOUNT_ID = 'vx-sms-reg-entry';
  var MODAL_ID = 'vx-sms-reg-modal';
  var styleDone = false;

  function isRegisterPage() {
    return location.hash === '#/register' || location.hash.indexOf('#/register?') === 0;
  }

  function addStyle() {
    if (styleDone) return;
    styleDone = true;
    var css = ''
      + '#vx-sms-reg-entry{margin:0 auto 18px;max-width:420px;text-align:center;position:relative;z-index:5}'
      + '#vx-sms-reg-entry.vx-fixed{position:fixed;left:12px;right:12px;bottom:14px;max-width:none;margin:0;z-index:99998}'
      + '#vx-sms-reg-entry.vx-fixed button{box-shadow:0 12px 32px rgba(0,0,0,.55);background:linear-gradient(92deg,#7c5cff,#38bdf8);border-color:rgba(255,255,255,.25)}'
      + '#vx-sms-reg-entry button{width:100%;height:46px;border-radius:10px;border:1px solid rgba(167,139,250,.55);'
      + 'background:linear-gradient(90deg,rgba(124,92,255,.28),rgba(56,189,248,.18));color:#e9e3ff;font-size:14px;font-weight:700;cursor:pointer}'
      + '#vx-sms-reg-entry button:hover{background:linear-gradient(90deg,rgba(124,92,255,.45),rgba(56,189,248,.3));color:#fff}'
      + '#vx-sms-reg-modal{position:fixed;inset:0;z-index:999999;background:rgba(4,3,12,.78);backdrop-filter:blur(10px);display:flex;align-items:center;justify-content:center;padding:16px}'
      + '#vx-sms-reg-card{width:100%;max-width:430px;max-height:92vh;overflow:auto;background:linear-gradient(160deg,#1b1733,#0c0a18);border:1px solid rgba(255,255,255,.14);border-radius:18px;box-shadow:0 30px 90px rgba(0,0,0,.65);padding:24px 22px;color:#fff;font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Arial,sans-serif}'
      + '#vx-sms-reg-card h3{margin:0 0 6px;font-size:21px;font-weight:800}'
      + '#vx-sms-reg-card .vx-sub{color:rgba(255,255,255,.45);font-size:12px;margin-bottom:16px}'
      + '#vx-sms-reg-card .vx-close{position:absolute;top:12px;right:14px;border:0;background:transparent;color:rgba(255,255,255,.6);font-size:22px;cursor:pointer}'
      + '#vx-sms-reg-card{position:relative}'
      + '#vx-sms-reg-card label{display:block;font-size:12px;color:rgba(255,255,255,.62);margin:12px 0 6px}'
      + '#vx-sms-reg-card input,#vx-sms-reg-card select{width:100%;height:42px;border-radius:9px;border:1px solid rgba(255,255,255,.16);background:#1d1934;color:#fff;padding:0 8px;outline:none;font-size:13px;box-sizing:border-box}#vx-sms-reg-card select option{background:#1d1934;color:#fff}'
      + '#vx-sms-reg-card input:focus{border-color:rgba(167,139,250,.75)}'
      + '#vx-sms-reg-card .vx-row{display:flex;gap:8px}'
      + '#vx-sms-reg-card .vx-row .vx-cc{flex:0 0 138px;text-align:left}'
      + '#vx-sms-reg-card .vx-row .vx-phone{flex:1}'
      + '#vx-sms-reg-card .vx-code{flex:1}'
      + '#vx-sms-reg-card .vx-send{flex:0 0 118px;height:42px;border-radius:9px;border:1px solid rgba(167,139,250,.5);background:rgba(124,92,255,.18);color:#d8ccff;font-size:13px;cursor:pointer}'
      + '#vx-sms-reg-card .vx-send:disabled{opacity:.5;cursor:not-allowed}'
      + '#vx-sms-reg-card .vx-submit{width:100%;height:46px;margin-top:18px;border:0;border-radius:10px;background:linear-gradient(92deg,#7c5cff,#38bdf8);color:#fff;font-size:15px;font-weight:800;cursor:pointer}'
      + '#vx-sms-reg-card .vx-msg{min-height:18px;margin-top:10px;font-size:12px;color:#ff8aa0}'
      + '#vx-sms-reg-card .vx-msg.ok{color:#25d6a2}'
      + '#vx-sms-reg-card .vx-help{font-size:11px;color:rgba(255,255,255,.35);margin-top:10px;line-height:1.6}'
      + '#vx-wap-code-row .colorMain{cursor:pointer}'
      + '.register .areaCode{width:auto!important;min-width:0!important;height:100%!important;display:flex!important;align-items:center!important;gap:4px!important;padding-right:6px!important}'
      + '.register .areaCode>span{font-size:16px!important;font-weight:600!important;color:#fff!important;line-height:1!important}'
      + '.register .areaCode .vx-region-code{font-style:normal!important;font-size:16px!important;font-weight:600!important;color:#fff!important;line-height:1!important;letter-spacing:.3px!important;margin-left:4px!important;white-space:nowrap!important}'
      + '#vx-wap-code-row .colorMain{cursor:pointer}'
      + '@media(max-width:480px){#vx-sms-reg-card{padding:20px 16px}#vx-sms-reg-entry{max-width:92%}}';
    var style = document.createElement('style');
    style.id = 'vx-sms-reg-style';
    style.appendChild(document.createTextNode(css));
    document.head.appendChild(style);
  }


  function populateCountries() {
    var sel = document.getElementById('vx-sms-cc');
    if (!sel || sel.options.length > 1) return;
    for (var i = 0; i < VX_COUNTRIES.length; i++) {
      var c = VX_COUNTRIES[i];
      var opt = document.createElement('option');
      opt.value = c.d;
      opt.textContent = '+' + c.d + ' ' + c.n;
      sel.appendChild(opt);
    }
    try {
      var saved = localStorage.getItem('vx_reg_cc');
      if (saved) sel.value = saved;
    } catch (e) {}
    if (sel.value) return;
    // no hard-coded 86: leave placeholder until user chooses
  }

  function saveCountry() {
    try {
      var v = document.getElementById('vx-sms-cc').value;
      if (v) localStorage.setItem('vx_reg_cc', v);
    } catch (e) {}
  }

  function msg(text, ok) {
    var m = document.getElementById('vx-sms-msg');
    if (!m) return;
    m.textContent = text || '';
    m.className = 'vx-msg' + (ok ? ' ok' : '');
  }

  function closeModal() {
    var m = document.getElementById(MODAL_ID);
    if (m) m.remove();
  }

  function openModal() {
    if (document.getElementById(MODAL_ID)) return;
    addStyle();
    var wrap = document.createElement('div');
    wrap.id = MODAL_ID;
    wrap.innerHTML = ''
      + '<div id="vx-sms-reg-card">'
      + '<button class="vx-close" type="button">×</button>'
      + '<h3>'+T('modalTitle')+'</h3>'
      + '<div class="vx-sub">'+T('modalSub')+'</div>'
      + '<label>'+T('phone')+'</label>'
      + '<div class="vx-row"><select class="vx-cc" id="vx-sms-cc"><option value="">'+T('selectCountry')+'</option></select>'
      + '<input class="vx-phone" id="vx-sms-phone" placeholder="'+T('phonePh')+'" inputmode="numeric"></div>'
      + '<label>'+T('smsCode')+'</label>'
      + '<div class="vx-row"><input class="vx-code" id="vx-sms-code" placeholder="'+T('codePh')+'" inputmode="numeric" maxlength="6">'
      + '<button class="vx-send" id="vx-sms-send" type="button">'+T('getCode')+'</button></div>'
      + '<label>'+T('loginPwd')+'</label>'
      + '<input id="vx-sms-pwd" type="password" placeholder="'+T('loginPwdPh')+'">'
      + '<label>'+T('confirmPwd')+'</label>'
      + '<input id="vx-sms-pwd2" type="password" placeholder="'+T('confirmPwdPh')+'">'
      + '<label>'+T('fundPwd')+'</label>'
      + '<input id="vx-sms-fund" type="password" placeholder="'+T('fundPh')+'" inputmode="numeric" maxlength="6">'
      + '<label>'+T('inviteLabel')+'</label>'
      + '<input id="vx-sms-invite" placeholder="'+T('invitePh')+'">'
      + '<button class="vx-submit" id="vx-sms-submit" type="button">'+T('register')+'</button>'
      + '<div class="vx-msg" id="vx-sms-msg"></div>'
      + '<div class="vx-help">'+T('help')+'</div>'
      + '</div>';
    document.body.appendChild(wrap);
    populateCountries();
    wrap.querySelector('.vx-close').addEventListener('click', closeModal);
    wrap.addEventListener('click', function (e) { if (e.target === wrap) closeModal(); });
    document.getElementById('vx-sms-send').addEventListener('click', sendCode);
    document.getElementById('vx-sms-submit').addEventListener('click', submit);
    var phone = document.getElementById('vx-sms-phone');
    if (phone) phone.focus();
  }

  function getTarget() {
    var ccEl = document.getElementById('vx-sms-cc');
    var cc = (ccEl ? ccEl.value : '').replace(/\D/g, '');
    var ph = (document.getElementById('vx-sms-phone').value || '').replace(/\D/g, '');
    return { cc: cc, phone: ph, target: cc + ph };
  }

  function sendCode() {
    var t = getTarget();
    if (!t.cc) { msg(T('selectCountry')); return; }
    if (!t.phone || t.phone.length < 6) { msg(T('invalidPhone')); return; }
    saveCountry();
    var btn = document.getElementById('vx-sms-send');
    btn.disabled = true;
    btn.textContent = T('sending');
    fetch('/api/idcode!execute.action?target=' + encodeURIComponent(t.target), { credentials: 'same-origin' })
      .then(function (r) { return r.json(); })
      .then(function (res) {
        if (res && res.code === '0') {
          msg(T('sentSms'), true);
          var left = 60;
          btn.textContent = left + 's';
          var timer = setInterval(function () {
            left--;
            if (left <= 0) {
              clearInterval(timer);
              btn.disabled = false;
              btn.textContent = T('getCode');
            } else {
              btn.textContent = left + 's';
            }
          }, 1000);
        } else {
          btn.disabled = false;
          btn.textContent = T('getCode');
          msg((res && res.msg) || T('sendFailed'));
        }
      })
      .catch(function () {
        btn.disabled = false;
        btn.textContent = T('getCode');
        msg(T('network'));
      });
  }

  function val(id) { var el = document.getElementById(id); return el ? el.value.trim() : ''; }

  function submit() {
    var t = getTarget();
    var code = val('vx-sms-code');
    var pwd = val('vx-sms-pwd');
    var pwd2 = val('vx-sms-pwd2');
    var fund = val('vx-sms-fund');
    var invite = val('vx-sms-invite');
    if (!t.cc) return msg(T('selectCountry'));
    if (!t.phone || t.phone.length < 6) return msg(T('invalidPhone'));
    if (!code || !/^\d{4,8}$/.test(code)) return msg(T('codeRequired'));
    if (pwd.length < 6 || pwd.length > 12) return msg(T('pwdLen'));
    if (pwd !== pwd2) return msg(T('pwdMismatch'));
    if (!/^\d{6}$/.test(fund)) return msg(T('fundLen'));
    saveCountry();
    var btn = document.getElementById('vx-sms-submit');
    btn.disabled = true;
    btn.textContent = T('registering');
    var body = new URLSearchParams();
    body.append('username', t.target);
    body.append('password', pwd);
    body.append('verifcode', code);
    body.append('usercode', invite);
    body.append('safeword', fund);
    body.append('type', '1');
    fetch('/api/localuser!register.action', {
      method: 'POST',
      credentials: 'same-origin',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
      body: body.toString()
    }).then(function (r) { return r.json(); }).then(function (res) {
      if (res && res.code === '0') {
        msg(T('success'), true);
        try {
          var data = res.data || {};
          if (data.token) { localStorage.setItem('spToken', data.token); localStorage.setItem('real_token', data.token); }
          if (data.username) localStorage.setItem('username', data.username);
        } catch (e) {}
        setTimeout(function () { closeModal(); location.hash = '#/secureList'; }, 700);
      } else {
        btn.disabled = false;
        btn.textContent = T('register');
        msg((res && res.msg) || T('failed'));
      }
    }).catch(function () {
      btn.disabled = false;
      btn.textContent = T('register');
      msg(T('network'));
    });
  }

  function wapTabType() {
    var tabs = Array.prototype.slice.call(document.querySelectorAll('.re-tab .textColor1'));
    var activeIndex = -1;
    for (var i = 0; i < tabs.length; i++) {
      if (tabs[i].classList.contains('active')) {
        activeIndex = i;
        var t = (tabs[i].innerText || '').toLowerCase();
        if (t.indexOf('手机') >= 0 || t.indexOf('手機') >= 0 || t.indexOf('phone') >= 0) return 1;
        if (t.indexOf('邮箱') >= 0 || t.indexOf('郵箱') >= 0 || t.indexOf('email') >= 0) return 2;
      }
    }
    /* 语言/文字匹配失败时按 tab 顺序：0 账号，1 邮箱，2 手机号 */
    if (activeIndex === 1) return 2;
    if (activeIndex === 2) return 1;
    return 0;
  }

  function setWapCodeVisible() {
    var row = document.getElementById('vx-wap-code-row');
    if (!row) return;
    var type = wapTabType();
    row.style.display = (type === 1 || type === 2) ? 'block' : 'none';
    var input = document.getElementById('vx-wap-code');
    if (input) input.placeholder = type === 2 ? T('emailCodePh') : T('codePh');
  }

  function wapMsg(text, ok) {
    var m = document.getElementById('vx-wap-code-msg');
    if (!m) return;
    m.textContent = text || '';
    m.style.color = ok ? '#25d6a2' : '#ff6b8b';
  }

  function wapInputByPlaceholder(kw) {
    var inputs = document.querySelectorAll('.register input');
    for (var i = 0; i < inputs.length; i++) {
      if ((inputs[i].placeholder || '').indexOf(kw) >= 0) return inputs[i];
    }
    return null;
  }

  function wapDial() {
    var el = document.querySelector('.register .areaCode span');
    if (!el) return '';
    return (el.innerText || '').replace(/\D/g, '');
  }

  function wapTarget() {
    var type = wapTabType();
    if (type === 1) {
      var ph = wapInputByPlaceholder('手机号');
      if (!ph) ph = wapInputByPlaceholder('手機號');
      var phone = ph ? (ph.value || '').replace(/\D/g, '') : '';
      var cc = wapDial();
      if (!cc) {
        var area = document.querySelector('.register .areaCode');
        if (area) cc = (area.innerText || '').replace(/\D/g, '');
      }
      return { type: 1, cc: cc, phone: phone, target: cc + phone };
    }
    if (type === 2) {
      var em = wapInputByPlaceholder('邮箱');
      if (!em) em = wapInputByPlaceholder('郵箱');
      if (!em) {
        var allInputs = document.querySelectorAll('.register input');
        for (var ei = 0; ei < allInputs.length; ei++) {
          var ep = (allInputs[ei].placeholder || '').toLowerCase();
          if (allInputs[ei].id !== 'vx-wap-code' && allInputs[ei].type === 'text' &&
              (ep.indexOf('email') >= 0 || ep.indexOf('邮箱') >= 0 || ep.indexOf('郵箱') >= 0 || ep.indexOf('e-mail') >= 0)) {
            em = allInputs[ei];
            break;
          }
        }
      }
      var email = em ? (em.value || '').trim() : '';
      return { type: 2, email: email, target: email };
    }
    return { type: 0, target: '' };
  }

  function wapSendCode() {
    var t = wapTarget();
    if (t.type === 1) {
      if (!t.cc) { wapMsg(T('selectCountry')); return; }
      if (!t.phone || t.phone.length < 6) { wapMsg(T('invalidPhone')); return; }
    } else if (t.type === 2) {
      if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(t.email)) { wapMsg(T('invalidEmail')); return; }
    } else {
      return;
    }
    wapMsg('');
    var btn = document.getElementById('vx-wap-code-send');
    btn.style.pointerEvents = 'none';
    btn.innerText = T('sending');
    fetch('/api/idcode!execute.action?target=' + encodeURIComponent(t.target), { credentials: 'same-origin' })
      .then(function (r) { return r.json(); })
      .then(function (res) {
        if (res && res.code === '0') {
          wapMsg(t.type === 2 ? T('sentEmail') : T('sentSms'), true);
          var left = 60;
          btn.innerText = left + 's';
          var timer = setInterval(function () {
            left--;
            if (left <= 0) {
              clearInterval(timer);
              btn.style.pointerEvents = '';
              btn.innerText = T('getCode');
            } else {
              btn.innerText = left + 's';
            }
          }, 1000);
        } else {
          btn.style.pointerEvents = '';
          btn.innerText = T('getCode');
          wapMsg((res && res.msg) || T('sendFailed'));
        }
      })
      .catch(function () {
        btn.style.pointerEvents = '';
        btn.innerText = T('getCode');
        wapMsg(T('network'));
      });
  }

  function wapSubmit() {
    if (window.__vxSubmitting) return;
    window.__vxSubmitting = true;
    setTimeout(function(){ window.__vxSubmitting = false; }, 1200);
    var t = wapTarget();
    var codeEl = document.getElementById('vx-wap-code');
    var code = codeEl ? codeEl.value.trim() : '';
    var pwdInputs2 = document.querySelectorAll('.register input[type="password"]');
    var pwdEl = pwdInputs2[0] || wapInputByPlaceholder('密码（6-12');
    var pwd2El = pwdInputs2[1] || wapInputByPlaceholder('请确认密码');
    var inviteEl = wapInputByPlaceholder('邀请码');
    if (!inviteEl) {
      var textInputs2 = document.querySelectorAll('.register input');
      for (var tj = 0; tj < textInputs2.length; tj++) {
        var tp2 = (textInputs2[tj].placeholder || '').toLowerCase();
        if (tp2.indexOf('invite') >= 0 || tp2.indexOf('邀请') >= 0 || tp2.indexOf('邀請') >= 0) { inviteEl = textInputs2[tj]; break; }
      }
    }
    var pwd = pwdEl ? pwdEl.value || '' : '';
    var pwd2 = pwd2El ? pwd2El.value || '' : '';
    var invite = inviteEl ? inviteEl.value || '' : '';
    if (t.type === 1) {
      if (!t.cc) return wapMsg(T('selectCountry'));
      if (!t.phone || t.phone.length < 6) return wapMsg(T('invalidPhone'));
    } else if (t.type === 2) {
      if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(t.email)) return wapMsg(T('invalidEmail'));
    } else {
      return;
    }
    if (!code) return wapMsg(T('codeRequired'));
    if (!pwd || pwd.length < 6) return wapMsg(T('pwdLen'));
    if (pwd !== pwd2) return wapMsg(T('pwdMismatch'));
    var body = new URLSearchParams();
    body.append('username', t.target);
    body.append('password', pwd);
    body.append('verifcode', code);
    body.append('usercode', invite);
    body.append('safeword', '000000');
    body.append('type', String(t.type));
    fetch('/api/localuser!register.action', {
      method: 'POST',
      credentials: 'same-origin',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
      body: body.toString()
    }).then(function (r) { return r.json(); }).then(function (res) {
      if (res && res.code === '0') {
        wapMsg(T('success'), true);
        try {
          var d = res.data || {};
          if (d.token) { localStorage.setItem('spToken', d.token); localStorage.setItem('real_token', d.token); }
          if (d.username) localStorage.setItem('username', d.username);
        } catch (e) {}
        // 注册成功后直接进入首页，不再跳转到额外的验证码页面
        setTimeout(function () { location.hash = '#/index'; }, 500);
      } else {
        wapMsg((res && res.msg) || T('failed'));
      }
    }).catch(function () { wapMsg(T('network')); });
  }

  function injectWapCode() {
    if (!document.querySelector('.register')) return;
    if (document.getElementById('vx-wap-code-row')) { setWapCodeVisible(); return; }
    var pwdInputs = document.querySelectorAll('.register input[type="password"]');
    var confirm = pwdInputs.length > 1 ? pwdInputs[1] : wapInputByPlaceholder('请确认密码');
    var invite = wapInputByPlaceholder('邀请码');
    if (!invite) {
      var textInputs = document.querySelectorAll('.register input');
      for (var ti = 0; ti < textInputs.length; ti++) {
        var tp = (textInputs[ti].placeholder || '').toLowerCase();
        if (tp.indexOf('invite') >= 0 || tp.indexOf('邀请') >= 0 || tp.indexOf('邀請') >= 0) { invite = textInputs[ti]; break; }
      }
    }
    var anchorInput = invite || confirm;
    if (!anchorInput) return;
    var holder = anchorInput.closest('.inputCom');
    if (!holder) return;
    addStyle();
    var row = document.createElement('div');
    row.id = 'vx-wap-code-row';
    row.className = 'inputCom';
    row.setAttribute('data-v-1cf045b4','');
    row.setAttribute('data-v-2a818d9c','');
    row.style.position = 'relative';
    row.style.height = '82.9px';
    row.style.margin = '0';
    row.style.padding = '0';
    row.innerHTML = '<div class="iptbox inputBackground inputBackgroundss inputBorder" data-v-1cf045b4 data-v-2a818d9c style="position:absolute;left:0;right:0;top:50%;transform:translateY(-50%);display:flex;align-items:center;gap:6px;height:63.6px;padding:0 18px;box-sizing:border-box;border:1px solid #26284a;border-radius:10px;background:transparent">'
      + '<input id="vx-wap-code" class="inputBackground" data-v-1cf045b4 data-v-2a818d9c maxlength="6" inputmode="numeric" placeholder="'+T('codePh')+'" style="flex:1;min-width:0;border:0;outline:0;background:transparent;color:#fff;height:62px;font-size:15.7px;padding:0 0 0 4px">'
      + '<span id="vx-wap-code-send" class="colorMain" data-v-1cf045b4 data-v-2a818d9c style="padding:0 0 0 10px;white-space:nowrap;font-size:15.7px;line-height:62px;color:#a78bfa">'+T('getCode')+'</span>'
      + '</div><div id="vx-wap-code-msg" style="position:absolute;left:0;top:100%;margin-top:2px;font-size:12px;min-height:0;line-height:16px"></div>';
    holder.parentNode.insertBefore(row, holder.nextSibling);
    document.getElementById('vx-wap-code-send').addEventListener('click', wapSendCode);
    setWapCodeVisible();
    if (!window.__vxWapTabBound) {
      window.__vxWapTabBound = true;
      document.addEventListener('click', function (e) {
        if (e.target.closest && e.target.closest('.re-tab .textColor1')) {
          setTimeout(setWapCodeVisible, 30);
        }
      }, true);
    }
  }

  function ensureEntry() {
    if (!isRegisterPage()) {
      var old = document.getElementById(MOUNT_ID);
      if (old) old.remove();
      closeModal();
      return;
    }
    var target = document.getElementById('wrap_app') || document.querySelector('.register-page') || null;
    if (!target) {
      // Mobile H5: put the code input directly inside the register form, no extra floating button.
      injectWapCode();
      return;
    }
    if (document.getElementById(MOUNT_ID)) return;
    addStyle();
    var box = document.createElement('div');
    box.id = MOUNT_ID;
    box.innerHTML = '<button type="button">'+T('entry')+'</button>';
    box.querySelector('button').addEventListener('click', openModal);
    target.insertBefore(box, target.firstChild);
  }

  var timer = setInterval(ensureEntry, 800);
  setInterval(updateWapRegionCode, 600);
  setTimeout(updateWapRegionCode, 1000);
  window.addEventListener('hashchange', function () { setTimeout(ensureEntry, 300); });
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', ensureEntry);
  } else {
    ensureEntry();
  }

  /* 邮箱/手机号注册统一由本脚本提交，避免原版邮箱 tab 误走手机号校验 */
  window.__vxWapSubmitRegister = wapSubmit;
  document.addEventListener('click', function (e) {
    if (!isRegisterPage()) return;
    var btn = e.target.closest ? e.target.closest('.register .btnMain, .register .btn, .register button, .register [class*="btn"]') : null;
    if (!btn) {
      var reg = e.target.closest ? e.target.closest('.register') : null;
      var txt = (e.target.innerText || '').trim().toLowerCase();
      if (reg && (txt === '注册' || txt === 'register' || txt === 'sign up')) {
        btn = e.target;
      }
    }
    if (!btn) return;
    var type = wapTabType();
    if (type !== 1 && type !== 2) return;
    e.preventDefault();
    e.stopImmediatePropagation();
    e.stopPropagation();
    wapSubmit();
  }, true);

  /* 原版邮箱 tab 会误报「请输入正确的手机号码」，邮箱 tab 下隐藏该提示 */
  setInterval(function () {
    try {
      if (wapTabType() !== 2) return;
      var nodes = document.querySelectorAll('.register *');
      for (var i = 0; i < nodes.length; i++) {
        var el = nodes[i];
        if (el.children && el.children.length) continue;
        var t = (el.innerText || '').replace(/\s+/g, '');
        if (t === '请输入正确的手机号码' || t === '請輸入正確的手機號碼') {
          el.style.display = 'none';
        }
      }
    } catch (e) {}
  }, 400);

  /* 强制替换注册按钮，彻底移除原版邮箱 tab 的手机号校验 */
  function hardenRegisterButton() {
    try {
      if (!isRegisterPage()) return;
      var reg = document.querySelector('.register');
      if (!reg) return;
      var all = reg.querySelectorAll('.btnMain, .btn, button');
      for (var i = 0; i < all.length; i++) {
        var btn = all[i];
        var txt = (btn.innerText || '').trim().toLowerCase();
        if (txt !== '注册' && txt !== 'register' && txt !== 'sign up') continue;
        if (btn.getAttribute('data-vx-hardened') === '1') continue;
        var clone = btn.cloneNode(true);
        clone.setAttribute('data-vx-hardened', '1');
        (function (node) {
          node.addEventListener('click', function (e) {
            e.preventDefault();
            e.stopImmediatePropagation();
            e.stopPropagation();
            wapSubmit();
          }, true);
        })(clone);
        btn.parentNode.replaceChild(clone, btn);
      }
    } catch (e) {}
  }
  setInterval(hardenRegisterButton, 500);
  setTimeout(hardenRegisterButton, 800);

  /* 用独立按钮替代原版注册按钮，确保不会被原版手机号校验拦截 */
  function ensureNativeRegisterButton() {
    try {
      if (!isRegisterPage()) return;
      var reg = document.querySelector('.register');
      if (!reg) return;
      var type = wapTabType();
      var orig = null;
      var els = reg.querySelectorAll('.btnMain,.btn,button');
      for (var i = 0; i < els.length; i++) {
        if (els[i].id === 'vx-native-submit') continue;
        var txt = (els[i].innerText || '').trim().toLowerCase();
        if (txt === '注册' || txt === 'register' || txt === 'sign up') { orig = els[i]; break; }
      }
      var nativeBtn = document.getElementById('vx-native-submit');
      if (type !== 1 && type !== 2) {
        if (nativeBtn) nativeBtn.style.display = 'none';
        if (orig) orig.style.display = '';
        return;
      }
      if (!nativeBtn) {
        nativeBtn = document.createElement('div');
        nativeBtn.id = 'vx-native-submit';
        nativeBtn.className = 'btn btnMain';
        nativeBtn.style.cssText = 'display:flex;align-items:center;justify-content:center;width:100%;height:46px;line-height:46px;text-align:center;cursor:pointer;margin-top:18px;border-radius:8px;background:linear-gradient(92deg,#7c5cff,#c86bff);color:#fff;font-size:16px;font-weight:600;box-sizing:border-box;';
        nativeBtn.innerText = (orig && orig.innerText || '注册').trim();
        nativeBtn.addEventListener('click', function (e) {
          e.preventDefault();
          e.stopImmediatePropagation();
          e.stopPropagation();
          wapSubmit();
        }, true);
        if (orig && orig.parentNode) {
          orig.parentNode.insertBefore(nativeBtn, orig.nextSibling);
        } else {
          reg.appendChild(nativeBtn);
        }
      } else {
        nativeBtn.style.display = 'block';
      }
      if (orig) orig.style.display = 'none';
    } catch (e) {}
  }
  setInterval(ensureNativeRegisterButton, 500);
  setTimeout(ensureNativeRegisterButton, 900);

  /* 移除进阶认证里的“手持证件照”上传项（后端允许为空） */
  function hideKycHoldUploader() {
    try {
      var roots = document.querySelectorAll('.authentication, .identity');
      for (var r = 0; r < roots.length; r++) {
        var wraps = roots[r].querySelectorAll('.upload-wrap');
        if (wraps.length >= 3) {
          var third = wraps[2].closest ? wraps[2].closest('.items-center') : wraps[2].parentElement;
          if (third && third.style.display !== 'none') third.style.display = 'none';
        }
        var nodes = roots[r].querySelectorAll('div');
        for (var i = 0; i < nodes.length; i++) {
          var el = nodes[i];
          if (el.children && el.children.length) continue;
          var t = (el.innerText || '').replace(/\s+/g, '');
          if (t === '手持证件照' || /hand.?held/i.test(t) || t === '手持身份证照片') {
            var row = el.closest('.items-center') || el.parentElement;
            if (row && row.style.display !== 'none') row.style.display = 'none';
          }
        }
      }
    } catch (e) {}
  }
  setInterval(hideKycHoldUploader, 500);
  setTimeout(hideKycHoldUploader, 800);
})();
