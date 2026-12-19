// kursstil-tangentlogg.js — visar vilka tangenter en presentatör skickar.
// Aktivera med #+tangentlogg: ja i presentationen. Ta bort efter test.
(function () {
  function init() {
    var log = document.createElement('div');
    log.style.cssText = 'position:fixed;top:10px;left:10px;z-index:9999;background:rgba(0,0,0,.85);' +
      'color:#fff;font:12px monospace;padding:8px 10px;max-width:45vw;max-height:40vh;overflow:auto;white-space:pre-wrap;';
    log.textContent = 'Tangentlogg: tryck på presentatörens knappar\n';
    document.body.appendChild(log);
    document.addEventListener('keydown', function (e) {
      if (e.repeat) return;
      log.textContent += 'key: ' + e.key + '  code: ' + e.code + '  keyCode: ' + e.keyCode + '\n';
      log.scrollTop = log.scrollHeight;
    }, true);
  }
  if (window.Reveal && typeof Reveal.on === 'function') {
    if (Reveal.isReady && Reveal.isReady()) init(); else Reveal.on('ready', init);
  } else if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else { init(); }
})();
