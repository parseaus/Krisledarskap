// kursstil-plexgear.js — piltangenterna styr föregående/nästa bild.
// Presentatörer som Plexgear skickar pil upp/ner; då ska de bläddra
// framåt och bakåt i stället för att gå mellan staplar.
(function () {
  function plexgear() {
    if (!window.Reveal || !Reveal.configure) return;
    Reveal.configure({
      keyboard: {
        37: 'prev', // vänster
        38: 'prev', // upp
        39: 'next', // höger
        40: 'next'  // ner
      }
    });
  }
  if (window.Reveal && typeof Reveal.on === 'function') {
    if (Reveal.isReady && Reveal.isReady()) plexgear(); else Reveal.on('ready', plexgear);
  } else if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', plexgear);
  } else {
    plexgear();
  }
})();
