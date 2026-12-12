// Builds portfolio.json: the site's content for apps (the mazenx_portfolio Flutter package in
// flutter/), read from the site itself so the two can't drift apart:
//   - index.html        every section, project, job, link, image and number
//   - translations.js   every text, in every language
//
// The Pages deploy runs it, so the live https://mazenxelgayar.github.io/portfolio.json always
// matches the site. Run it by hand to refresh the package's bundled copy:
//
//   node tools/build-portfolio-json.mjs portfolio.json
//   node tools/build-portfolio-json.mjs flutter/mazenx_portfolio/assets/portfolio.json
//
// Format (version 2):
//   - A text is {"k": key} (look it up in strings[language], falling back to strings.en) or
//     {"t": literal} (the same in every language: tool names, numbers).
//   - Strings keep <em>…</em> around the accent part of a title; everything else is plain text
//     with \n for line breaks.
//   - Image and file paths are relative to baseUrl. An image is {"src", "srcDark"?,
//     "darkTint"?, "lightTint"?, "alt"?, "align"?}: srcDark replaces src on a dark page; a tint
//     ("white" or "ink") recolours the picture to one colour in that mode, as the site does
//     with filters; align ("top", "bottom", "left", "right", "top-left"…, default centre, from
//     the img's data-align) says which part stays when the picture is cropped to fill a box.
//   - A link is {"text", "url", "icon"}; a url starting with # points to a section ("#work")
//     or a project ("#project-packages") on the same page.
//
// Changing the site's markup (class names, data-i18n keys) can break this script: it stops
// with an error rather than writing a half-empty file. Run it after editing index.html.

import { readFileSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import vm from 'node:vm';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const out = process.argv[2] ?? join(root, 'portfolio.json');

// ── A small HTML parser (the site's own markup only: well formed, no scripts in the body) ──

const VOID = new Set(['area', 'base', 'br', 'col', 'embed', 'hr', 'img', 'input', 'link', 'meta', 'source', 'track', 'wbr']);

const decode = (s) =>
  s
    .replace(/&nbsp;/g, ' ')
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>')
    .replace(/&quot;/g, '"')
    .replace(/&#39;/g, "'")
    .replace(/&amp;/g, '&');

function parse(html) {
  const doc = { tag: '#root', attrs: {}, children: [], parent: null };
  let node = doc;
  const re = /<!--[\s\S]*?-->|<!doctype[^>]*>|<(\/?)([a-zA-Z][\w-]*)((?:\s+[^\s=>/]+(?:\s*=\s*(?:"[^"]*"|'[^']*'|[^\s>]+))?)*)\s*(\/?)>|([^<]+)/gi;
  let m;
  while ((m = re.exec(html))) {
    if (m[0].startsWith('<!')) continue;
    if (m[5] !== undefined) {
      node.children.push({ text: decode(m[5]) });
      continue;
    }
    const [, closing, rawTag, rawAttrs, selfClose] = m;
    const tag = rawTag.toLowerCase();
    if (closing) {
      let n = node;
      while (n && n.tag !== tag) n = n.parent;
      if (n) node = n.parent;
      continue;
    }
    const attrs = {};
    for (const a of rawAttrs.matchAll(/([^\s=>/]+)(?:\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s>]+)))?/g)) {
      attrs[a[1].toLowerCase()] = decode(a[2] ?? a[3] ?? a[4] ?? '');
    }
    const el = { tag, attrs, children: [], parent: node };
    node.children.push(el);
    if (tag === 'script' || tag === 'style') {
      // Their text isn't markup: skip to the closing tag.
      const end = html.toLowerCase().indexOf(`</${tag}`, re.lastIndex);
      re.lastIndex = end < 0 ? html.length : end;
    }
    if (!VOID.has(tag) && !selfClose) node = el;
  }
  return doc;
}

const classes = (el) => (el.attrs?.class ?? '').split(/\s+/).filter(Boolean);
const hasClass = (el, c) => classes(el).includes(c);
const elements = (el) => (el.children ?? []).filter((c) => c.tag);

// Selectors: "tag", ".class", "tag.class", "#id", "[attr]", "[attr=value]", combined, with
// descendant (space) and child (>) steps.
function matches(el, simple) {
  const m = simple.match(/^([a-z0-9]*)((?:[.#][\w-]+|\[[^\]]+\])*)$/i);
  if (!m) throw new Error(`Bad selector part: ${simple}`);
  if (m[1] && el.tag !== m[1].toLowerCase()) return false;
  for (const p of m[2].match(/[.#][\w-]+|\[[^\]]+\]/g) ?? []) {
    if (p[0] === '.' && !hasClass(el, p.slice(1))) return false;
    if (p[0] === '#' && el.attrs.id !== p.slice(1)) return false;
    if (p[0] === '[') {
      const [k, v] = p.slice(1, -1).split('=');
      if (!(k in el.attrs)) return false;
      if (v !== undefined && el.attrs[k] !== v.replace(/^["']|["']$/g, '')) return false;
    }
  }
  return true;
}

function* descendants(el) {
  for (const c of elements(el)) {
    yield c;
    yield* descendants(c);
  }
}

function all(el, selector) {
  const steps = [];
  let child = false;
  for (const t of selector.replace(/\s*>\s*/g, ' > ').trim().split(/\s+/)) {
    if (t === '>') child = true;
    else {
      steps.push({ part: t, child });
      child = false;
    }
  }
  let set = [el];
  for (const step of steps) {
    const next = [];
    for (const s of set) {
      for (const c of step.child ? elements(s) : descendants(s)) {
        if (matches(c, step.part) && !next.includes(c)) next.push(c);
      }
    }
    set = next;
  }
  return set;
}

function one(el, selector, { optional = false } = {}) {
  const found = all(el, selector)[0];
  if (!found && !optional) {
    throw new Error(`index.html: nothing matches "${selector}" in <${el.tag} class="${el.attrs?.class ?? ''}">`);
  }
  return found ?? null;
}

const textOf = (el) =>
  (el.children ?? []).map((c) => (c.text !== undefined ? c.text : c.tag === 'br' ? '\n' : textOf(c))).join('');

// ── Text, images and links ──

const tidy = (s) => s.replace(/[ \t\r\n]+/g, ' ').replace(/\s*[↗↓↑]\s*$/, '').trim();

/** A text: its translation key, or the literal text when it has none. */
function text(el) {
  if (!el) return null;
  const key = el.attrs['data-i18n'];
  return key ? { k: key } : { t: tidy(textOf(el)) };
}

// Pictures the site turns white in dark mode with a CSS filter (brightness(0) invert(1)):
// the class of the picture, or of the box around it.
const whiteInDark = (() => {
  const css = readFileSync(join(root, 'styles.css'), 'utf8');
  const found = { box: new Set(), img: new Set() };
  for (const rule of css.matchAll(/([^{}]+)\{([^}]*)\}/g)) {
    if (!/brightness\(0\)\s*invert\(1\)/.test(rule[2])) continue;
    for (const selector of rule[1].split(',')) {
      if (!selector.includes('html[data-theme="dark"]')) continue;
      const parts = selector.trim().split(/\s+/);
      const last = parts.at(-1);
      if (last === 'img') {
        const box = parts.at(-2)?.match(/\.([\w-]+)$/);
        if (box) found.box.add(box[1]);
      } else {
        for (const c of last.match(/\.[\w-]+/g) ?? []) found.img.add(c.slice(1));
      }
    }
  }
  return found;
})();

/** Light and dark versions of a picture, from the img elements in [el]. */
function image(el) {
  const imgs = el.tag === 'img' ? [el] : all(el, 'img');
  if (!imgs.length) return null;
  const isDark = (i) => classes(i).some((c) => /(^|-)dark$/.test(c));
  const isLight = (i) => classes(i).some((c) => /(^|-)light$/.test(c));
  const light = imgs.find(isLight) ?? imgs.find((i) => !isDark(i)) ?? imgs[0];
  const dark = imgs.find(isDark);
  const result = { src: light.attrs.src };
  if (dark && dark.attrs.src !== light.attrs.src) result.srcDark = dark.attrs.src;
  const whiteBox = [...whiteInDark.box].some((c) => hasClass(el, c));
  const shownDark = dark ?? light;
  if (whiteBox || [...whiteInDark.img].some((c) => hasClass(shownDark, c))) result.darkTint = 'white';
  if (hasClass(light, 'filter-ink')) result.lightTint = 'ink';
  if (light.attrs.alt) result.alt = light.attrs.alt;
  if (light.attrs['data-align']) result.align = light.attrs['data-align'];
  return result;
}

function iconFor(url, el) {
  if (el?.attrs && 'download' in el.attrs) return 'download';
  if (url.startsWith('mailto:')) return 'email';
  if (url.startsWith('tel:')) return 'phone';
  if (url.startsWith('#project-packages') || /pub\.dev/.test(url)) return 'code';
  if (url.startsWith('#')) return 'section';
  if (/linkedin\.com\/company\/144794199/.test(url)) return 'studio';
  if (/linkedin\.com/.test(url)) return 'linkedin';
  if (/github\.com/.test(url)) return 'github';
  if (/wa\.me|whatsapp/.test(url)) return 'whatsapp';
  if (/play\.google|apps\.apple|apps\.microsoft/.test(url)) return 'store';
  if (/drive\.google|udemy\.com/.test(url)) return 'certificate';
  if (/ipn\.eg|instapay/.test(url)) return 'instapay';
  if (/paypal/.test(url)) return 'paypal';
  if (/\.pdf$/.test(url)) return 'download';
  return 'website';
}

const link = (a) => ({ text: text(a), url: a.attrs.href, icon: iconFor(a.attrs.href, a) });

// ── The site ──

const doc = parse(readFileSync(join(root, 'index.html'), 'utf8'));

function heading(el) {
  return {
    eyebrow: text(one(el, '.eyebrow')),
    title: text(one(el, 'h2')),
    note: text(one(el, '.section-note', { optional: true })),
  };
}

function project(article) {
  const visual = one(article, '.project-visual');
  const visualClass = classes(visual).find((c) => c.endsWith('-visual') && c !== 'project-visual');
  const info = one(article, '.project-info');
  const [first, ...rest] = elements(one(info, '.project-topline'));
  const title = one(info, 'h3');
  return {
    id: (article.attrs.id ?? '').replace(/^project-/, '') || tidy(textOf(title)).toLowerCase().replace(/[^a-z0-9]+/g, '-'),
    visual: {
      image: image(visual),
      // Game covers and screenshots fill the picture; logos sit whole on a backdrop.
      cover: ['game-visual', 'bone-visual', 'addiction-visual', 'myflix-visual'].includes(visualClass),
      label: text(one(visual, '.visual-label')),
    },
    topline: text(first),
    side: rest.flatMap((s) => {
      const parts = all(s, 'span[data-i18n]');
      return parts.length ? parts.map(text) : [text(s)];
    }),
    title: text(title),
    summary: text(elements(info).find((c) => c.tag === 'p' && !hasClass(c, 'project-long'))),
    facts: all(info, '.project-facts li').map((li) => ({
      value: { t: tidy(textOf(one(li, 'b'))) },
      label: text(one(li, 'span')),
    })),
    long: text(one(info, '.project-long', { optional: true })),
    tags: all(info, '.tag-list span').map((s) => tidy(textOf(s))),
    apps: all(info, '.app-logos .app-logo').map((tile) => {
      const caption = one(tile, '.app-logo-caption', { optional: true });
      return {
        image: image(tile),
        name: tile.attrs.title ?? all(tile, 'img')[0]?.attrs.alt ?? '',
        ...(caption ? { caption: { t: tidy(textOf(caption)) } } : {}),
        // A picture with its own background (class app-logo-fill): it fills the tile.
        ...(hasClass(tile, 'app-logo-fill') ? { fills: true } : {}),
      };
    }),
    links: all(info, '.project-links a').map(link),
    contribution: text(one(info, '.contribution p', { optional: true })),
  };
}

const header = one(doc, 'header.site-header');
const hero = one(doc, 'section.hero');
const heroArt = one(hero, '.hero-art');
const work = one(doc, 'section#work');
const experience = one(doc, 'section#experience');
const studio = one(doc, 'section#studio');
const about = one(doc, 'section#about');
const toolkit = one(doc, 'section.toolkit-section');
const languages = one(doc, 'section#languages');
const education = one(doc, 'section#education');
const honors = one(doc, 'section#honors');
const support = one(doc, 'section#support');
const contact = one(doc, 'section#contact');
const footer = one(doc, 'footer.site-footer');

const email = one(contact, '.contact-email');
const phone = one(contact, '.phone-link');
const mailto = new URL(email.attrs.href);

const content = {
  brand: { logo: image(one(header, '.brand-logo')), name: text(one(header, '.brand span')) },
  nav: all(header, 'nav.site-nav > a').map(link),
  // The order of the site's sections: apps on the default order follow it.
  sectionOrder: all(doc, 'section').map((s) => s.attrs.id).filter(Boolean),
  // The language menu: code and the language's own name ("العربية").
  languageNames: Object.fromEntries(
    all(header, '.lang-option').map((b) => [b.attrs['data-lang'], tidy(textOf(one(b, '.lang-label')))]),
  ),
  // The light / dark switch's labels.
  theme: { dark: { k: 'nav_theme_dark' }, light: { k: 'nav_theme_light' } },
  hero: {
    openToWork: text(one(hero, '.availability span[data-i18n]')),
    eyebrow: text(one(hero, '.eyebrow')),
    title: text(one(hero, 'h1')),
    lede: text(one(hero, '.hero-lede')),
    actions: all(hero, '.hero-actions a').map(link),
    meta: text(one(hero, '.hero-meta span')),
    links: all(hero, '.hero-meta a').map(link),
    photo: image(one(heroArt, 'img')),
    orbitCaption: text(one(heroArt, '.orbit-caption')),
    orbitTags: all(heroArt, '.orbit-tag').map((t) => ({ t: tidy(textOf(t)) })),
  },
  intro: all(one(doc, 'section.intro-strip'), 'p').map(text),
  work: {
    ...heading(work),
    projects: all(work, '.project-grid > article.project-card').map(project),
  },
  experience: {
    ...heading(experience),
    jobs: all(experience, '.timeline > article.timeline-item').map((item) => {
      const logo = one(item, '.experience-company', { optional: true });
      return {
        logo: logo ? image(logo) : null,
        url: logo?.attrs.href ?? null,
        // These logos are pictures with their own background: they fill the tile.
        logoFills: logo ? hasClass(logo, 'mazenx-company') || hasClass(logo, 'penguin-company') : false,
        role: text(one(item, 'h3')),
        description: text(one(item, 'div > p')),
        meta: all(item, '.timeline-meta > span').map(text),
      };
    }),
  },
  studio: {
    cover: image(one(studio, '.studio-brand')),
    ...heading(studio),
    link: link(one(studio, '.studio-link')),
    games: all(studio, '.studio-games > article.project-card').map(project),
  },
  about: {
    eyebrow: text(one(about, '.eyebrow')),
    title: text(one(about, 'h2')),
    lede: text(one(about, '.about-lede')),
    body: text(one(about, '.about-body')),
    stats: all(about, '.about-stats > div').map((d) => ({
      value: { t: tidy(textOf(one(d, 'strong'))) },
      label: text(one(d, 'span')),
    })),
  },
  toolkit: {
    eyebrow: text(one(toolkit, '.eyebrow')),
    title: text(one(toolkit, 'h2')),
    groups: all(toolkit, '.toolkit-list > div').map((d) => ({
      number: { t: tidy(textOf(one(d, 'span'))) },
      title: text(one(d, 'b')),
      tools: tidy(textOf(one(d, 'p'))).split(/\s*·\s*/),
    })),
  },
  languages: {
    eyebrow: text(one(languages, '.eyebrow')),
    title: text(one(languages, 'h2')),
    items: all(languages, '.language-list > div').map((d) => ({
      name: text(one(d, 'b')),
      level: text(one(d, 'span')),
    })),
    note: text(one(languages, '.language-note')),
  },
  education: {
    eyebrow: text(one(education, '.eyebrow')),
    title: text(one(education, 'h2')),
    photo: image(one(education, '.education-photo')),
    schools: all(education, '.education-card').map((card) => ({
      logo: image(one(card, '.edu-logo-tile')),
      title: text(one(card, 'h3')),
      lines: all(card, 'div > p').map(text),
      link: link(one(card, 'a')),
    })),
  },
  honors: {
    eyebrow: text(one(honors, '.eyebrow')),
    title: text(one(honors, 'h2')),
    subtitle: text(one(honors, '.honors-intro > h3')),
    items: all(honors, '.honors-list li').map(text),
    certificatesTitle: text(one(honors, '.certificate-panel h3')),
    certificates: all(honors, '.certificate-links a').map(link),
    photos: all(honors, 'figure').map((f) => ({
      ...image(f),
      wide: ['honors-featured', 'honors-span-2', 'subgallery-wide'].some((c) => hasClass(f, c)),
    })),
  },
  support: {
    eyebrow: text(one(support, '.eyebrow')),
    title: text(one(support, 'h2')),
    note: text(one(support, '.support-note')),
    links: all(support, 'a.support-link').map((a) => ({
      ...link(a),
      text: text(one(a, 'b')),
      caption: text(one(a, '.support-link-label')),
    })),
  },
  contact: {
    eyebrow: text(one(contact, '.eyebrow')),
    title: text(one(contact, 'h2')),
    openToWork: text(one(contact, '.availability span[data-i18n]')),
    email: mailto.pathname,
    emailSubject: mailto.searchParams.get('subject') ?? '',
    phone: phone.attrs.href.replace(/^tel:/, ''),
    phoneLabel: tidy(textOf(phone)),
    copyEmail: text(one(contact, '.copy-email')),
    links: all(contact, '.contact-links a').map(link),
  },
  footer: {
    tagline: text(one(footer, '> span > span[data-i18n]')),
    backToTop: text(one(footer, 'a[data-i18n]')),
  },
};

// ── Text ──

const sandbox = { window: {} };
vm.runInNewContext(readFileSync(join(root, 'translations.js'), 'utf8'), sandbox);
const translations = sandbox.window.PORTFOLIO_TRANSLATIONS;

// Keys the content uses, plus the few the apps add around it.
const used = new Set(['copied_email', 'see_more', 'dialog_close', 'my_contribution', 'cv_download', 'support_see_work']);
const collect = (node) => {
  if (Array.isArray(node)) return node.forEach(collect);
  if (node && typeof node === 'object') {
    if (typeof node.k === 'string') used.add(node.k);
    Object.values(node).forEach(collect);
  }
};
collect(content);

const missing = [...used].filter((k) => !(k in translations.en));
if (missing.length) {
  console.error(`Keys missing from translations.js (en): ${missing.join(', ')}`);
  process.exit(1);
}

// A translation as plain text: <br> becomes a line break, the accent part of a title stays in
// <em>, other tags and trailing arrows go (apps draw their own).
const clean = (value) =>
  decode(
    value
      .replace(/<br\s*\/?>/g, '\n')
      .replace(/<span class="accent-dot">([^<]*)<\/span>/g, '<em>$1</em>')
      .replace(/<span[^>]*>\s*[↗↓↑]\s*<\/span>/g, '')
      .replace(/<(?!\/?em>)[^>]+>/g, ''),
  )
    .replace(/[ \t]+/g, ' ')
    .replace(/ *\n */g, '\n')
    .replace(/\s*[↗↓↑]\s*$/, '')
    .trim();

const strings = {};
for (const [lang, table] of Object.entries(translations)) {
  strings[lang] = {};
  for (const key of used) if (key in table) strings[lang][key] = clean(table[key]);
}

writeFileSync(
  out,
  JSON.stringify({
    version: 2,
    baseUrl: 'https://mazenxelgayar.github.io/',
    rtl: ['ar'],
    languages: Object.keys(translations),
    content,
    strings,
  }),
);
console.log(
  `Wrote ${out}: ${Object.keys(strings).length} languages, ${used.size} keys, ` +
    `${content.work.projects.length} projects, ${content.studio.games.length} games, ` +
    `${content.experience.jobs.length} jobs.`,
);
