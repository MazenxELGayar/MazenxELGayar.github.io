#!/usr/bin/env python3
"""Builds the MyFlix site's language pages and its search files.

    python3 tools/build-myflix-site.py

Edit the English in myflix/index.html and the other languages in tools/myflix-i18n/, then run this and commit
the result. It writes:
  - the SEO block and the language lists inside myflix/index.html (between the "built:" comments)
  - myflix/<lang>/index.html, a real page per language, so each has its own address in search results
  - myflix/sitemap.xml
"""
import html, json, re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SITE = ROOT / 'myflix'
URL = 'https://mazenxelgayar.github.io/myflix/'
HOME = 'https://mazenxelgayar.github.io/'
LANGS = {'en': ('English', 'en_US'), 'ar': ('العربية', 'ar_EG'), 'es': ('Español', 'es_ES'), 'fr': ('Français', 'fr_FR'),
         'de': ('Deutsch', 'de_DE'), 'it': ('Italiano', 'it_IT'), 'tr': ('Türkçe', 'tr_TR'), 'ru': ('Русский', 'ru_RU'),
         'hi': ('हिन्दी', 'hi_IN'), 'ja': ('日本語', 'ja_JP'), 'ko': ('한국어', 'ko_KR'), 'zh': ('中文', 'zh_CN')}
MARKETING = ROOT.parent / 'myflix_plus/marketing/translations'
# When each video went up and how long it is, as YouTube reports them.
VIDEOS = {
    'KjsuxISuPws': ('2026-12-23T23:14:55-08:00', 'PT2M7S'), 'xwMn1ITMxCs': ('2026-12-23T23:13:54-08:00', 'PT2M26S'),
    'gAgmfqAneIU': ('2026-12-25T06:45:40-08:00', 'PT52S'), 'GQN_kSFz4Cw': ('2026-12-28T07:52:23-08:00', 'PT48S'),
    'WMJd-brmSHg': ('2026-12-25T06:49:49-08:00', 'PT1M16S'), 'OgqItkC-SFo': ('2026-12-28T07:46:39-08:00', 'PT1M39S'),
    'ErP7V9uHlHI': ('2026-12-25T06:55:23-08:00', 'PT33S'), '3fG_6ogIHFg': ('2026-12-26T13:44:52-08:00', 'PT36S'),
    'ftfNEan3YiE': ('2026-12-29T14:18:19-08:00', 'PT55S'), 'XTfu5qZrqtI': ('2026-12-29T14:21:15-08:00', 'PT59S'),
    'MSt9xiRy_Tg': ('2026-12-25T06:52:38-08:00', 'PT56S'), 'Je2b3jpnI6Q': ('2026-12-28T07:49:18-08:00', 'PT54S'),
}
SOCIAL = ['https://www.youtube.com/@MyFlixPlus', 'https://www.instagram.com/mazenx.myflix/',
          'https://www.facebook.com/profile.php?id=61597487113799', 'https://github.com/MyflixPlus']
FEATURES = ['f1_a', 'f1_b', 'f1_c', 'f2_a', 'f2_b', 'f2_c', 'f4_a', 'g1_3t', 'g2_1t', 'g2_4t', 'g3_1t', 'g3_3t', 'g3_4t']


def address(lang):
    return URL if lang == 'en' else f'{URL}{lang}/'


def plain(text):
    return html.unescape(re.sub(r'<[^>]+>', '', text))


def between(page, name, content):
    pattern = re.compile(rf'(<!-- built:{name} -->).*?(<!-- /built:{name} -->)', re.S)
    page, count = pattern.subn(lambda m: m[1] + content + m[2], page)
    assert count == 1, name
    return page


def seo(lang, words, videos):
    attr = lambda text: html.escape(plain(text), quote=True)
    title, description = words['title'], words['description']
    spoken = 'ar' if lang == 'ar' else 'en'
    lines = [f'<title>{html.escape(title, quote=False)}</title>',
             f'<meta name="description" content="{attr(description)}">',
             '<meta name="author" content="Mazen EL-Gayar">',
             '<meta name="robots" content="index, follow, max-image-preview:large, max-snippet:-1, max-video-preview:-1">',
             f'<link rel="canonical" href="{address(lang)}">',
             f'<link rel="alternate" hreflang="x-default" href="{URL}">',
             *(f'<link rel="alternate" hreflang="{l}" href="{address(l)}">' for l in LANGS),
             '<meta property="og:type" content="website">', '<meta property="og:site_name" content="MyFlix">',
             f'<meta property="og:title" content="{attr(words["hero_title"])}">',
             f'<meta property="og:description" content="{attr(description)}">',
             f'<meta property="og:url" content="{address(lang)}">',
             f'<meta property="og:image" content="{URL}img/og.jpg">', '<meta property="og:image:type" content="image/jpeg">',
             '<meta property="og:image:width" content="1200">', '<meta property="og:image:height" content="630">',
             f'<meta property="og:image:alt" content="{attr(words["alt1"])}">',
             f'<meta property="og:locale" content="{LANGS[lang][1]}">',
             *(f'<meta property="og:locale:alternate" content="{LANGS[l][1]}">' for l in LANGS if l != lang),
             '<meta name="twitter:card" content="summary_large_image">',
             f'<meta name="twitter:title" content="{attr(words["hero_title"])}">',
             f'<meta name="twitter:description" content="{attr(description)}">',
             f'<meta name="twitter:image" content="{URL}img/og.jpg">']
    person, brand = {'@id': f'{HOME}#person'}, {'@id': f'{URL}#organization'}
    free = {'@type': 'Offer', 'price': '0', 'priceCurrency': 'USD'}
    app = lambda key, **more: {'@type': 'SoftwareApplication', '@id': f'{URL}#{key}', 'applicationCategory': 'MultimediaApplication',
                                'isAccessibleForFree': True, 'offers': free, 'url': address(lang), 'author': person, 'publisher': brand, **more}
    graph = [
        {'@type': 'Organization', '@id': brand['@id'], 'name': 'MyFlix', 'url': URL, 'logo': f'{URL}icon.png',
         'email': 'myflixplus@gmail.com', 'founder': person, 'sameAs': SOCIAL},
        {'@type': 'Person', '@id': person['@id'], 'name': 'Mazen EL-Gayar', 'url': HOME},
        {'@type': 'WebSite', '@id': f'{URL}#website', 'name': 'MyFlix', 'url': URL, 'publisher': brand, 'inLanguage': list(LANGS)},
        {'@type': 'WebPage', '@id': f'{address(lang)}#webpage', 'url': address(lang), 'name': title, 'description': description,
         'inLanguage': lang, 'isPartOf': {'@id': f'{URL}#website'}, 'about': [{'@id': f'{URL}#plus'}, {'@id': f'{URL}#remote'}],
         'primaryImageOfPage': f'{URL}img/og.jpg'},
        app('plus', name='MyFlix Plus', operatingSystem='Windows, Android, Android TV', description=plain(words['hero_text']),
            downloadUrl='https://apps.microsoft.com/detail/9p61pw36ppqw', image=f'{URL}img/plus-icon.png',
            screenshot=[f'{URL}img/{n}.webp' for n in ('home', 'show', 'player', 'popcorn')],
            featureList=[plain(words[k]) for k in FEATURES]),
        app('remote', name='MyFlix Remote', operatingSystem='Android, Windows',
            description=f'{plain(words["dl_remote"])} {plain(words["dl_remote_note"])}',
            downloadUrl='https://play.google.com/store/apps/details?id=com.mazenx.myflix_remote', image=f'{URL}img/remote-icon.png',
            screenshot=[f'{URL}img/{n}.webp' for n in ('remote', 'remote-library', 'remote-react', 'remote-pets')]),
        {'@type': 'FAQPage', '@id': f'{address(lang)}#questions', 'inLanguage': lang, 'mainEntity': [
            {'@type': 'Question', 'name': plain(words[f'q{n}']), 'acceptedAnswer': {'@type': 'Answer', 'text': plain(words[f'a{n}'])}}
            for n in range(1, 5)]},
        *({'@type': 'VideoObject', 'name': plain(words[f'ad_{cover}']), 'description': plain(words['v_text']), 'inLanguage': spoken,
           'thumbnailUrl': f'{URL}img/ads/{cover}-{spoken}.webp', 'uploadDate': VIDEOS[ids[spoken]][0], 'duration': VIDEOS[ids[spoken]][1],
           'embedUrl': f'https://www.youtube.com/embed/{ids[spoken]}', 'url': f'https://www.youtube.com/watch?v={ids[spoken]}',
           'publisher': brand} for cover, ids in videos),
    ]
    data = json.dumps({'@context': 'https://schema.org', '@graph': graph}, ensure_ascii=False, separators=(',', ':')).replace('</', '<\\/')
    return '\n' + '\n'.join(lines) + f'\n<script type="application/ld+json">{data}</script>\n'


def translate(page, words):
    def text(m):
        return m[1] + words[m[3]] + m[4]
    page = re.sub(r'(<(\w+)[^>]* data-i18n="(\w+)"[^>]*>).*?(</\2>)', text, page, flags=re.S)
    for data, real in (('data-i18n-alt', 'alt'), ('data-i18n-label', 'aria-label')):
        page = re.sub(rf'{real}="[^"]*"([^>]*?) {data}="(\w+)"',
                      lambda m: f'{real}="{html.escape(words[m[2]], quote=True)}"{m[1]}', page)
    return re.sub(r' data-i18n="\w+"', '', page)


def captions(lang, videos):
    """The subtitles of the page's English videos, from the marketing folder of the app's repo when it's on this computer."""
    words, times = MARKETING / f'{lang}.json', MARKETING / 'en.json'
    if lang == 'ar' or not words.exists():
        return
    words, times = (json.loads(f.read_text('utf8')) for f in (words, times))
    lines = {ids['en']: [[a, z, line] for (a, z, _), line in zip(times[cover]['cues'], words[cover]['cues'])] for cover, ids in videos}
    (SITE / lang).mkdir(exist_ok=True)
    (SITE / lang / 'captions.json').write_text(json.dumps(lines, ensure_ascii=False, separators=(',', ':')), 'utf8')


def main():
    source = (SITE / 'index.html').read_text('utf8')
    english = {m[2]: m[3] for m in re.finditer(r'<(\w+)[^>]* data-i18n="(\w+)"[^>]*>(.*?)</\1>', source, re.S)}
    english |= {m[2]: html.unescape(m[1]) for m in re.finditer(r'alt="([^"]*)"[^>]*? data-i18n-alt="(\w+)"', source)}
    english |= {m[2]: m[1] for m in re.finditer(r'aria-label="([^"]*)"[^>]*? data-i18n-label="(\w+)"', source)}
    english |= {'title': 'MyFlix: your own videos as a streaming library',
                'description': 'MyFlix turns the video folders on your devices into your own streaming-style library, with MyFlix Plus on your '
                               'computer, TV or phone and MyFlix Remote in your pocket. Free, with no ads.'}
    videos = [(m[3], {'ar': m[1], 'en': m[2]}) for m in re.finditer(
        r'data-video-ar="([^"]+)" data-video-en="([^"]+)" data-cover="(\w+)"', source)]
    assert len(videos) == 6

    for lang in LANGS:
        words = english if lang == 'en' else json.loads((ROOT / f'tools/myflix-i18n/{lang}.json').read_text('utf8'))
        assert words.keys() == english.keys(), (lang, words.keys() ^ english.keys())
        up = '' if lang == 'en' else '../'
        page = between(source, 'seo', seo(lang, words, videos))
        page = between(page, 'options', ''.join(
            f'<option value="{l}"{" selected" if l == lang else ""}>{name}</option>' for l, (name, _) in LANGS.items()))
        page = between(page, 'languages', ''.join(
            f'<a href="{up}{"" if l == "en" else l + "/"}{"./" if l == "en" and not up else ""}" hreflang="{l}" lang="{l}"'
            f'{" aria-current=page" if l == lang else ""}>{name}</a>' for l, (name, _) in LANGS.items()))
        if lang == 'en':
            (SITE / 'index.html').write_text(page, 'utf8')
            continue
        page = translate(page, words)
        page = page.replace('<html lang="en">', f'<html lang="{lang}" dir="{"rtl" if lang == "ar" else "ltr"}">')
        page = page.replace('<!doctype html>', '<!doctype html>\n<!-- Built by tools/build-myflix-site.py: edit myflix/index.html or tools/myflix-i18n/. -->')
        page = re.sub(r'(href|src)="(?=(?:img/|icon\.png|site\.|privacy\.html|terms\.html))', r'\1="../', page)
        if lang == 'ar':
            page = re.sub(r'watch\?v=[^"]+" data-video-ar="([^"]+)"', r'watch?v=\1" data-video-ar="\1"', page)
            page = re.sub(r'(img/ads/\w+)-en\.webp', r'\1-ar.webp', page)
        page = re.sub(r' data-video-ar="[^"]+" data-video-en="[^"]+" data-cover="\w+"', '', page)
        assert 'data-i18n' not in page, lang
        captions(lang, videos)
        (SITE / lang).mkdir(exist_ok=True)
        (SITE / lang / 'index.html').write_text(page, 'utf8')

    links = ''.join(f'    <xhtml:link rel="alternate" hreflang="{l}" href="{address(l)}"/>\n' for l in LANGS)
    links += f'    <xhtml:link rel="alternate" hreflang="x-default" href="{URL}"/>\n'
    rows = ''.join(f'  <url>\n    <loc>{address(l)}</loc>\n{links}  </url>\n' for l in LANGS)
    rows += ''.join(f'  <url><loc>{URL}{p}.html</loc></url>\n' for p in ('privacy', 'terms'))
    (SITE / 'sitemap.xml').write_text('<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" '
                                      f'xmlns:xhtml="http://www.w3.org/1999/xhtml">\n{rows}</urlset>\n', 'utf8')
    print(f'{len(LANGS)} pages and sitemap.xml written')


main()
