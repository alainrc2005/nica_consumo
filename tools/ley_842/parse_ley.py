#!/usr/bin/env python3
"""Parse the official consolidated text of Ley 842 (La Gaceta 137, 26-jul-2022)
from pdftohtml XML output into a structured JSON file."""
import json
import re
import sys
import unicodedata
import xml.etree.ElementTree as ET

HEADING_FONT = '9'  # bold Arial 17px in pdftohtml XML


def norm(s: str) -> str:
    s = re.sub(r'\s+', ' ', s).strip()
    s = re.sub(r'\s+([,.;:])', r'\1', s)
    return s


def page_lines(page):
    """Return visual lines of a page: dict(text, top, right, fonts, all_bold)."""
    els = []
    for t in page.findall('text'):
        txt = ''.join(t.itertext()).strip()
        if not txt:
            continue
        els.append((float(t.get('top')), float(t.get('left')), float(t.get('width')), t.get('font'), txt))
    els.sort(key=lambda e: (e[0], e[1]))
    groups = []
    for top, left, w, font, txt in els:
        if groups and abs(top - groups[-1][0]) <= 2.5:
            groups[-1][1].append((left, w, font, txt))
        else:
            groups.append([top, [(left, w, font, txt)]])
    out = []
    for top, items in groups:
        items.sort(key=lambda e: e[0])
        # Join font runs with a single space, then tidy punctuation spacing.
        text = norm(' '.join(it[3] for it in items))
        fonts = {it[2] for it in items}
        out.append({
            'top': top,
            'text': text,
            'right': max(it[0] + it[1] for it in items),
            'fonts': fonts,
            'all_bold': fonts == {HEADING_FONT},
        })
    # The official PDF has a formatting glitch at Article 23: the bold
    # "Artículo 23" run shares its line with the (regular) article title and
    # the first body line. Split it back into heading + body.
    fixed = []
    for line in out:
        prefix = ('Artículo 23 Sobre el deber de información mínima '
                  'Las personas proveedoras de bienes y')
        if line['text'].startswith(prefix):
            fixed.append({
                'top': line['top'],
                'text': 'Artículo 23 Sobre el deber de información mínima',
                'right': 300,
                'fonts': {HEADING_FONT},
                'all_bold': True,
            })
            fixed.append({
                'top': line['top'] + 1,
                'text': 'Las personas proveedoras de bienes y',
                'right': line['right'],
                'fonts': {'12'},
                'all_bold': False,
            })
        else:
            fixed.append(line)
    return fixed


def plain(s: str) -> str:
    """Normalise for accent-insensitive search (lowercase, no diacritics)."""
    s = s.lower()
    s = ''.join(c for c in unicodedata.normalize('NFD', s) if unicodedata.category(c) != 'Mn')
    s = s.replace('ñ', 'n')  # covered by NFD, kept for clarity
    s = re.sub(r'[^a-z0-9]+', ' ', s)
    return re.sub(r'\s+', ' ', s).strip()


def parse(xml_path):
    root = ET.parse(xml_path).getroot()
    pages = [page_lines(p) for p in root.findall('page')]

    titles = []
    cur_title = None
    cur_chapter = None
    cur_article = None
    cur_para = []          # lines of the paragraph being built
    state = 'before'       # before | title | chapter | article_heading | body
    body_last = None       # last body line info for gap / page-break heuristics

    def flush_para():
        nonlocal cur_para
        if cur_para and cur_article is not None:
            para = norm(' '.join(cur_para))
            if para:
                cur_article['paras'].append(para)
        cur_para = []

    def new_article(num, first_title_text):
        nonlocal cur_article, state, cur_para, body_last
        flush_para()
        cur_article = {
            'number': num,
            'title': first_title_text.strip(),
            'paras': [],
        }
        cur_chapter['articles'].append(cur_article)
        state = 'article_heading'
        cur_para = []
        body_last = None

    prev_page_last_body = None
    for p_idx, lines in enumerate(pages):
        first_body_seen_on_page = False
        for i, line in enumerate(lines):
            text = line['text']
            if state == 'before':
                if line['all_bold'] and re.match(r'^TÍTULO\s+[IVXLC]+$', text):
                    state = 'title'
                else:
                    continue

            if line['all_bold'] and re.match(r'^TÍTULO\s+([IVXLC]+)$', text):
                flush_para()
                cur_title = {
                    'numero': re.match(r'^TÍTULO\s+([IVXLC]+)$', text).group(1),
                    'titulo': '',
                    'capitulos': [],
                }
                titles.append(cur_title)
                cur_chapter = None
                cur_article = None
                state = 'title'
                continue

            if line['all_bold'] and re.match(r'^CAPÍTULO\s+(ÚNICO|[IVXLC]+)$', text):
                flush_para()
                cur_chapter = {
                    'numero': re.match(r'^CAPÍTULO\s+(.*)$', text).group(1),
                    'titulo': '',
                    'articles_data': [],
                    'articles': [],
                }
                cur_title['capitulos'].append(cur_chapter)
                cur_article = None
                state = 'chapter'
                continue

            m = re.match(r'^Artículo\s+(\d+)\s*(.*)$', text)
            if line['all_bold'] and m:
                if state == 'title':
                    raise SystemExit(f'Article heading before chapter! p{p_idx+1}')
                new_article(int(m.group(1)), m.group(2))
                continue

            if line['all_bold'] and state == 'article_heading':
                # Continuation of an article title.
                cur_article['title'] = norm(cur_article['title'] + ' ' + text)
                continue

            if line['all_bold'] and state in ('title', 'chapter'):
                if state == 'title':
                    cur_title['titulo'] = norm(cur_title['titulo'] + ' ' + text)
                else:
                    cur_chapter['titulo'] = norm(cur_chapter['titulo'] + ' ' + text)
                continue

            # Any other line is body text.
            if cur_article is None:
                # Front matter / considerandos: ignore until first article.
                continue
            state = 'body'
            # Decide whether this body line starts a new paragraph.
            new_para = False
            if body_last is None:
                new_para = True
            else:
                gap = line['top'] - body_last['top']
                if body_last['page'] == p_idx:
                    if gap > 31:
                        new_para = True
                else:
                    # Page break: merge only when the previous line was full width
                    # and did not close the sentence.
                    prev_text = body_last['text'].rstrip()
                    merge = (
                        body_last['right'] >= 800
                        and not prev_text.endswith(('.', '!', '?'))
                    ) or (body_last['right'] >= 830 and text[:1].islower())
                    new_para = not merge
            if new_para:
                flush_para()
            cur_para.append(text)
            body_last = {
                'top': line['top'], 'page': p_idx, 'right': line['right'],
                'text': text,
            }
    flush_para()

    # Build clean output structure.
    out_titles = []
    total_articles = 0
    for t in titles:
        chapters = []
        for c in t['capitulos']:
            arts = []
            for a in c['articles']:
                content = '\n\n'.join(a['paras']).strip()
                arts.append({
                    'numero': a['number'],
                    'etiqueta': f"Art. {a['number']}",
                    'titulo': a['title'].strip(),
                    'contenido': content,
                    'contenido_norm': plain(content + ' ' + a['title']),
                })
            total_articles += len(arts)
            chapters.append({
                'numero': c['numero'],
                'titulo': c['titulo'].strip(),
                'articulos': arts,
            })
        out_titles.append({
            'numero': t['numero'],
            'titulo': t['titulo'].strip(),
            'capitulos': chapters,
        })
    return out_titles, total_articles


def main():
    xml_path = sys.argv[1] if len(sys.argv) > 1 else 'ley842.xml'
    out_path = sys.argv[2] if len(sys.argv) > 2 else 'ley_842.json'
    titles, total = parse(xml_path)
    nums = [a['numero'] for t in titles for c in t['capitulos'] for a in c['articulos']]
    assert nums == list(range(1, 139)), f'Unexpected article numbers: missing={set(range(1,139))-set(nums)} dups={[n for n in set(nums) if nums.count(n)>1]} order_ok={nums==sorted(nums)}'
    data = {
        'metadata': {
            'titulo': 'Ley N.º 842, Ley de Protección de los Derechos de las Personas Consumidoras y Usuarias',
            'pais': 'Nicaragua',
            'fuente': 'Texto Consolidado. La Gaceta, Diario Oficial N.º 137 del 26 de julio de 2022. Aprobado el 25 de noviembre de 2021 (Digesto Jurídico Nicaragüense de la Materia de Empresa, Industria y Comercio).',
            'total_titulos': len(titles),
            'total_articulos': total,
            'fts4_ready': True,
        },
        'titulos': titles,
    }
    with open(out_path, 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
    print(f'OK: {len(titles)} títulos, {sum(len(t["capitulos"]) for t in titles)} capítulos, {total} artículos -> {out_path}')
    for t in titles:
        print(f"  TÍTULO {t['numero']}: {t['titulo']}")
        for c in t['capitulos']:
            arts = c['articulos']
            print(f"    CAPÍTULO {c['numero']}: {c['titulo']}  [Arts. {arts[0]['numero']}–{arts[-1]['numero']}] ({len(arts)})")


if __name__ == '__main__':
    main()
