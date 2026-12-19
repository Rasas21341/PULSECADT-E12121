(function () {
  if (window.__pulseMobileBlockInit) return;
  window.__pulseMobileBlockInit = true;

  var mq = window.matchMedia('(max-width: 768px)');

  var css = [
    'html.pulse-mobile-blocked,html.pulse-mobile-blocked body{background:#0f172a!important;overflow:hidden!important;height:100%!important;}',
    'html.pulse-mobile-blocked body>*:not(#pulseMobileBlock){display:none!important;}',
    '#pulseMobileBlock{display:none;}',
    'html.pulse-mobile-blocked #pulseMobileBlock{display:flex!important;position:fixed;inset:0;z-index:2147483647;align-items:center;justify-content:center;padding:20px;background:radial-gradient(ellipse at top,#1e293b 0%,#0f172a 60%);font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,Oxygen,Ubuntu,Cantarell,sans-serif;color:#e2e8f0;text-align:center;}',
    '#pulseMobileBlock .pmb-card{max-width:420px;width:100%;background:rgba(255,255,255,.96);border:1px solid #e2e8f0;border-radius:16px;padding:36px 28px;box-shadow:0 20px 50px rgba(0,0,0,.45);}',
    '#pulseMobileBlock .pmb-icon{width:72px;height:72px;margin:0 auto 20px;border-radius:50%;background:#fef3c7;border:1px solid #f59e0b;display:flex;align-items:center;justify-content:center;}',
    '#pulseMobileBlock .pmb-badge{display:inline-block;padding:6px 14px;border-radius:999px;background:#fef3c7;border:1px solid #f59e0b;color:#92400e;font-size:12px;font-weight:700;letter-spacing:.04em;text-transform:uppercase;margin-bottom:16px;}',
    '#pulseMobileBlock h1{font-size:26px;font-weight:800;color:#0f172a;margin:0 0 12px;line-height:1.25;}',
    '#pulseMobileBlock p{font-size:16px;line-height:1.6;color:#475569;margin:0 0 20px;}',
    '#pulseMobileBlock .pmb-hint{font-size:14px;font-weight:600;color:#0f172a;background:#f0fdf4;border:1px solid #bbf7d0;border-radius:10px;padding:12px 16px;}',
    '#pulseMobileBlock .pmb-footer{margin-top:20px;font-size:12px;color:#94a3b8;font-weight:600;}',
    '#pulseMobileBlock .pmb-dev{margin-top:16px;}',
    '#pulseMobileBlock .pmb-dev-btn{background:#f0fdf4;border:1px solid #bbf7d0;color:#047857;padding:8px 14px;border-radius:8px;font-size:13px;cursor:pointer;display:inline-block;}',
    '#pulseMobileBlock .pmb-dev-wrap{margin-top:12px;display:none;}',
    '#pulseMobileBlock .pmb-dev-input{width:100%;padding:10px;border:1px solid #cbd5e1;border-radius:8px;font-size:14px;box-sizing:border-box;margin-bottom:8px;}',
    '#pulseMobileBlock .pmb-dev-submit{width:100%;background:#0f172a;color:#fff;border:none;padding:10px;border-radius:8px;font-size:14px;cursor:pointer;}'
  ].join('\n');

  var style = document.createElement('style');
  style.id = 'pulse-mobile-block-style';
  style.textContent = css;
  (document.head || document.documentElement).appendChild(style);

  var phoneSvg = '<svg width="34" height="34" viewBox="0 0 24 24" fill="none" stroke="#92400e" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="7" y="2" width="10" height="20" rx="2.5"></rect><line x1="11" y1="18.5" x2="13" y2="18.5"></line><line x1="4" y1="20" x2="20" y2="4" stroke="#dc2626"></line></svg>';

  function ensureOverlay() {
    if (document.getElementById('pulseMobileBlock')) return;
    var overlay = document.createElement('div');
    overlay.id = 'pulseMobileBlock';
    overlay.setAttribute('role', 'alert');
    overlay.innerHTML =
      '<div class="pmb-card">' +
        '<div class="pmb-icon">' + phoneSvg + '</div>' +
        '<div class="pmb-badge">Desktop Only For Now</div>' +
        '<h1>Not Available on Mobile Yet</h1>' +
        '<p>We&rsquo;re actively trying to find a fix to show the website on mobile. PulseCAD isn&rsquo;t available on phones right now &mdash; thanks for your patience while we work on it.</p>' +
        '<div class="pmb-hint">Please visit us on a desktop or laptop computer to use the full site.</div>' +
        '<div class="pmb-dev"><button class="pmb-dev-btn" id="pmbDevBtn">Enter dev code</button></div>' +
        '<div class="pmb-dev-wrap" id="pmbDevWrap">' +
          '<input type="text" class="pmb-dev-input" id="pmbDevInput" placeholder="Dev code" maxlength="16" autocomplete="off">' +
          '<button class="pmb-dev-submit" id="pmbDevSubmit">Unlock</button>' +
          '<div id="pmbDevMsg" style="font-size:12px;margin-top:6px;color:#dc2626;"></div>' +
        '</div>' +
        '<div class="pmb-footer">PULSECAD</div>' +
      '</div>';
    if (document.body) {
      document.body.insertBefore(overlay, document.body.firstChild);
    } else {
      document.addEventListener('DOMContentLoaded', function () { ensureOverlay(); apply(); });
    }

    var devBtn = document.getElementById('pmbDevBtn');
    var devWrap = document.getElementById('pmbDevWrap');
    var devInput = document.getElementById('pmbDevInput');
    var devSubmit = document.getElementById('pmbDevSubmit');
    var devMsg = document.getElementById('pmbDevMsg');
    if (devBtn && devWrap) {
      devBtn.addEventListener('click', function () {
        var show = devWrap.style.display === 'none';
        devWrap.style.display = show ? 'block' : 'none';
        if (show) devInput.focus();
      });
    }
    if (devSubmit && devInput && devMsg) {
      devSubmit.addEventListener('click', function () {
        if (!window.__pulseDevCode) {
          devMsg.textContent = 'Dev code module not loaded.';
          return;
        }
        var code = devInput.value || '';
        if (window.__pulseDevCode.check(code)) {
          devMsg.textContent = '';
          devWrap.style.display = 'none';
          document.documentElement.classList.remove('pulse-mobile-blocked');
          if (overlay) overlay.style.display = 'none';
          localStorage.setItem('pulseMobileUnlocked', '1');
        } else {
          devMsg.textContent = 'Invalid code.';
          devInput.value = '';
        }
      });
    }
  }

  function apply() {
    if (localStorage.getItem('pulseMobileUnlocked') === '1') return;
    var blocked = mq.matches;
    document.documentElement.classList.toggle('pulse-mobile-blocked', blocked);
    if (blocked) ensureOverlay();
  }

  // Wrap in DOMContentLoaded only if body isn't parsed yet (script is loaded in <head>)
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', apply);
  } else {
    apply();
  }

  if (mq.addEventListener) mq.addEventListener('change', apply);
  else if (mq.addListener) mq.addListener(apply);
  window.addEventListener('orientationchange', apply);
})();
