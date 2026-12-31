// Theme, app color, language and videos for the MyFlix pages. Loaded in the head, so nothing flashes.
(() => {
  const root = document.documentElement;
  const store = {
    get: (k) => { try { return localStorage.getItem(k); } catch { return null; } },
    set: (k, v) => { try { localStorage.setItem(k, v); } catch { /* Private window: it just isn't remembered. */ } },
  };
  // ---- Theme and color ----
  const system = matchMedia('(prefers-color-scheme: light)');
  const theme = () => store.get('myflix-theme') || (system.matches ? 'light' : 'dark');
  const paint = () => {
    root.dataset.theme = theme();
    root.dataset.color = store.get('myflix-color') || 'cinema';
    document.querySelector('meta[name="theme-color"]')?.setAttribute('content', root.dataset.theme === 'light' ? '#fbfbfc' : '#0f0f12');
    document.querySelectorAll('[data-color][aria-pressed]').forEach((b) => b.setAttribute('aria-pressed', b.dataset.color === root.dataset.color));
  };
  paint();
  system.addEventListener('change', paint);

  // ---- Language ----
  // Each language is a page of its own (built by tools/build-myflix-site.py). The English address takes people to
  // theirs: the one they picked here or on the portfolio, else the browser's.
  const languages = ['en', 'ar', 'es', 'fr', 'de', 'it', 'tr', 'ru', 'hi', 'ja', 'ko', 'zh'];
  const known = (l) => languages.find((k) => k === (l || '').slice(0, 2).toLowerCase());
  const site = new URL('.', document.currentScript.src);
  const go = (lang, replace) => {
    const to = new URL(lang === 'en' ? './' : `${lang}/`, site);
    to.hash = location.hash;
    if (replace) location.replace(to); else location.assign(to);
  };
  const asked = known(new URLSearchParams(location.search).get('lang'));
  const wanted = asked || (root.lang === 'en' && (known(store.get('myflix-lang')) || known(store.get('portfolio-lang'))
    || (navigator.languages || []).map(known).find(Boolean)));
  if (asked) store.set('myflix-lang', asked);
  if (wanted && wanted !== root.lang) go(wanted, true);

  document.addEventListener('DOMContentLoaded', () => {
    const picker = document.getElementById('language');
    picker.value = root.lang; // Some browsers restore the last pick when going back.
    window.addEventListener('pageshow', () => { picker.value = root.lang; });
    picker.addEventListener('change', () => { store.set('myflix-lang', picker.value); go(picker.value); });
    document.querySelectorAll('.languages a').forEach((a) => a.addEventListener('click', () => store.set('myflix-lang', a.hreflang)));

    paint();
    document.getElementById('theme').addEventListener('click', () => { store.set('myflix-theme', theme() === 'light' ? 'dark' : 'light'); paint(); });

    // The app's scenes and pets: pictures that turn into short silent films while they're on screen.
    const still = matchMedia('(prefers-reduced-motion: reduce)');
    const film = (box) => {
      let video = box.querySelector('video');
      if (!video) {
        video = document.createElement('video');
        Object.assign(video, {muted: true, playsInline: true, src: box.querySelector('img').src.replace('.webp', '.mp4')});
        video.setAttribute('aria-hidden', 'true');
        video.addEventListener('playing', () => box.classList.add('on'));
        video.addEventListener('ended', () => box.classList.remove('on'));
        box.append(video);
      }
      return video;
    };
    const play = (box) => { const video = film(box); video.currentTime = 0; return video.play().catch(() => {}); };

    const pets = new IntersectionObserver((seen) => seen.forEach(({target, isIntersecting}) => {
      if (isIntersecting && !still.matches) { film(target).loop = true; film(target).play().catch(() => {}); } else target.querySelector('video')?.pause();
    }), {threshold: 0.3});
    document.querySelectorAll('.zoo .film').forEach((box) => pets.observe(box));

    // The scenes take turns, one at a time, unless somebody picks one.
    const scenes = [...document.querySelectorAll('.scenes button')];
    let turn = 0, timer;
    const next = () => { play(scenes[turn].querySelector('.film')); turn = (turn + 1) % scenes.length; timer = setTimeout(next, 2700); };
    new IntersectionObserver(([{isIntersecting}]) => {
      clearTimeout(timer);
      if (isIntersecting && !still.matches) next();
    }, {threshold: 0.25}).observe(document.querySelector('.scenes'));
    scenes.forEach((b) => b.addEventListener('click', () => {
      store.set('myflix-color', b.dataset.color);
      paint();
      if (still.matches) return;
      clearTimeout(timer);
      play(b.querySelector('.film'));
      timer = setTimeout(next, 4000);
    }));

    // Videos open here; YouTube is only contacted once somebody presses play.
    const player = document.getElementById('player'), frame = player.querySelector('div'), line = player.querySelector('p');
    // The videos speak Arabic and English. In every other language the page writes the words under them, in time with the player.
    const spoken = ['ar', 'en'].includes(document.documentElement.lang);
    const captions = spoken ? null : () => (captions.ready ??= fetch('captions.json').then((r) => (r.ok ? r.json() : {})).catch(() => ({})));
    let stop = () => {};
    const subtitle = async (video, id) => {
      stop();
      const lines = captions && (await captions())[id];
      line.hidden = !lines;
      if (!lines || !video.isConnected) return;
      const from = new URL(video.src).origin;
      let time = 0, heard = 0, playing = false;
      const hear = (e) => {
        if (e.source !== video.contentWindow || e.origin !== from) return;
        let info;
        try { ({info} = JSON.parse(e.data)); } catch { return; }
        if (typeof info?.playerState === 'number') playing = info.playerState === 1;
        if (typeof info?.currentTime === 'number') { time = info.currentTime; heard = performance.now(); }
      };
      // YouTube's player starts telling the time once it's asked.
      const tick = setInterval(() => {
        if (!heard) return video.contentWindow?.postMessage('{"event":"listening","id":1,"channel":"widget"}', from);
        const now = time + (playing ? Math.min(1, (performance.now() - heard) / 1000) : 0);
        const text = lines.find(([a, z]) => now >= a && now < z)?.[2] ?? '';
        if (line.textContent !== text) line.textContent = text;
      }, 100);
      addEventListener('message', hear);
      stop = () => { clearInterval(tick); removeEventListener('message', hear); line.textContent = ''; line.hidden = true; };
    };
    document.querySelectorAll('.video').forEach((a) => a.addEventListener('click', (e) => {
      if (e.metaKey || e.ctrlKey || e.shiftKey || !player.showModal) return;
      e.preventDefault();
      const video = document.createElement('iframe');
      video.src = `https://www.youtube-nocookie.com/embed/${new URL(a.href).searchParams.get('v')}?autoplay=1&rel=0&playsinline=1&enablejsapi=1`;
      subtitle(video, new URL(a.href).searchParams.get('v'));
      video.allow = 'autoplay; encrypted-media; picture-in-picture; fullscreen';
      video.referrerPolicy = 'strict-origin-when-cross-origin';
      video.title = a.innerText.trim();
      frame.replaceChildren(video);
      player.classList.toggle('wide', a.classList.contains('tour'));
      player.showModal();
    }));
    player.addEventListener('close', () => { stop(); frame.replaceChildren(); });
    player.querySelector('button').addEventListener('click', () => player.close());
    player.addEventListener('click', (e) => { if (e.target === player) player.close(); });
  });
})();
