(function () {
  if (window.__pulseDesktopLockInit) return;
  window.__pulseDesktopLockInit = true;

  // Only block on desktop (not mobile/tablet)
  var mq = window.matchMedia('(min-width: 769px)');

  var css = [
    'html.pulse-desktop-locked,html.pulse-desktop-locked body{background:#0f172a!important;overflow:hidden!important;height:100%!important;}',
    'html.pulse-desktop-locked body>*:not(#pulseDesktopLock){display:none!important;}',
    '#pulseDesktopLock{display:none;}',
    'html.pulse-desktop-locked #pulseDesktopLock{display:flex!important;position:fixed;inset:0;z-index:2147483647;align-items:center;justify-content:center;padding:40px;background:radial-gradient(ellipse at top,#1e293b 0%,#0f172a 60%);font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,Oxygen,Ubuntu,Cantarell,sans-serif;color:#e2e8f0;text-align:center;}',
    '#pulseDesktopLock .plk-card{max-width:520px;width:100%;background:rgba(255,255,255,.04);border:1px solid #334155;border-radius:20px;padding:48px 36px;box-shadow:0 25px 60px rgba(0,0,0,.6);backdrop-filter:blur(12px);}',
    '#pulseDesktopLock .plk-icon{width:80px;height:80px;margin:0 auto 24px;border-radius:50%;background:#1e293b;border:1px solid #475569;display:flex;align-items:center;justify-content:center;}',
    '#pulseDesktopLock .plk-badge{display:inline-block;padding:7px 16px;border-radius:999px;background:#334155;border:1px solid #475569;color:#94a3b8;font-size:12px;font-weight:700;letter-spacing:.05em;text-transform:uppercase;margin-bottom:20px;}',
    '#pulseDesktopLock h1{font-size:28px;font-weight:800;color:#f1f5f9;margin:0 0 14px;line-height:1.25;}',
    '#pulseDesktopLock p{font-size:17px;line-height:1.7;color:#94a3b8;margin:0 0 24px;}',
    '#pulseDesktopLock .plk-hint{font-size:14px;font-weight:600;color:#cbd5e1;background:#0f172a;border:1px solid #334155;border-radius:12px;padding:14px 18px;text-align:left;}',
    '#pulseDesktopLock .plk-footer{margin-top:24px;font-size:12px;color:#64748b;font-weight:600;}',
    '#pulseDesktopLock .plk-dev{margin-top:20px;}',
    '#pulseDesktopLock .plk-dev-btn{background:#0f172a;border:1px solid #334155;color:#e2e8f0;padding:10px 16px;border-radius:10px;font-size:13px;cursor:pointer;display:inline-block;}',
    '#pulseDesktopLock .plk-dev-wrap{margin-top:14px;display:none;}',
    '#pulseDesktopLock .plk-dev-input{width:100%;padding:11px;border:1px solid #475569;border-radius:10px;font-size:14px;box-sizing:border-box;margin-bottom:10px;color:#e2e8f0;background:#0b0f19;}',
    '#pulseDesktopLock .plk-dev-submit{width:100%;background:#2563eb;color:#fff;border:none;padding:11px;border-radius:10px;font-size:14px;cursor:pointer;}',
    '#pulseDesktopLock .plk-dev-submit:hover{background:#1d4ed8;}'
  ].join('\n');

  var style = document.createElement('style');
  style.id = 'pulse-desktop-lock-style';
  style.textContent = css;
  (document.head || document.documentElement).appendChild(style);

  var lockSvg = '<svg width="40" height="40" viewBox="0 0 24 24" fill="none" stroke="#94a3b8" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="11" width="18" height="11" rx="2" ry="2"></rect><path d="M7 11V7a5 5 0 0 1 10 0v4"></path></svg>';

  function ensureOverlay() {
    if (document.getElementById('pulseDesktopLock')) return;
    var overlay = document.createElement('div');
    overlay.id = 'pulseDesktopLock';
    overlay.setAttribute('role', 'alert');
    overlay.innerHTML =
      '<div class="plk-card">' +
        '<div class="plk-icon">' + lockSvg + '</div>' +
        '<div class="plk-badge">Version 2.00 Coming Soon</div>' +
        '<h1>PulseCAD Version 2.00</h1>' +
        '<p>We&rsquo;re actively working on PulseCAD Version 2.00. The new site isn&rsquo;t available yet &mdash; thanks for your patience while we build it.</p>' +
        '<div class="plk-hint">Version 2.00 is in development. Please check back soon.</div>' +
        '<div class="plk-dev"><button class="plk-dev-btn" id="plkDevBtn">Enter dev code</button></div>' +
        '<div class="plk-dev-wrap" id="plkDevWrap">' +
          '<input type="text" class="plk-dev-input" id="plkDevInput" placeholder="Dev code" maxlength="16" autocomplete="off">' +
          '<button class="plk-dev-submit" id="plkDevSubmit">Unlock</button>' +
          '<div id="plkDevMsg" style="font-size:12px;margin-top:6px;color:#f87171;"></div>' +
        '</div>' +
        '<div class="plk-footer">PULSECAD</div>' +
      '</div>';
    if (document.body) {
      document.body.insertBefore(overlay, document.body.firstChild);
    } else {
      document.addEventListener('DOMContentLoaded', function () { ensureOverlay(); apply(); });
    }

    var devBtn = document.getElementById('plkDevBtn');
    var devWrap = document.getElementById('plkDevWrap');
    var devInput = document.getElementById('plkDevInput');
    var devSubmit = document.getElementById('plkDevSubmit');
    var devMsg = document.getElementById('plkDevMsg');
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
          document.documentElement.classList.remove('pulse-desktop-locked');
          if (overlay) overlay.style.display = 'none';
          localStorage.setItem('pulseDesktopUnlocked', '1');
        } else {
          devMsg.textContent = 'Invalid code.';
          devInput.value = '';
        }
      });
    }
  }

  function apply() {
    if (localStorage.getItem('pulseDesktopUnlocked') === '1') return;
    var blocked = mq.matches;
    document.documentElement.classList.toggle('pulse-desktop-locked', blocked);
    if (blocked) ensureOverlay();
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', apply);
  } else {
    apply();
  }

  if (mq.addEventListener) mq.addEventListener('change', apply);
  else if (mq.addListener) mq.addListener(apply);
  window.addEventListener('orientationchange', apply);
})();
