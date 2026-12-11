#!/usr/bin/env python3
"""Convert an arXiv URL (or bare ID) to a bibtex @article entry.

Usage: arxiv2bib.py <arxiv-url-or-id> [more urls...]

Uses only the Python standard library and the official arXiv Atom API.
"""
import re
import sys
import urllib.request
import xml.etree.ElementTree as ET

NS = {
    'atom': 'http://www.w3.org/2005/Atom',
    'arxiv': 'http://arxiv.org/schemas/atom',
}

# skipped when picking the title word for the citation key
STOPWORDS = {'a', 'an', 'the', 'on', 'of', 'in', 'for', 'to', 'and',
             'is', 'are', 'towards', 'toward', 'with', 'via', 'from'}


def extract_id(s):
    """Pull the arXiv ID out of an abs/pdf URL or a bare ID, stripping any version."""
    m = re.search(r'(\d{4}\.\d{4,5})(v\d+)?', s)
    if m:
        return m.group(1)
    # old-style IDs like math.PR/0605123
    m = re.search(r'([a-z\-]+(?:\.[A-Z]{2})?/\d{7})(v\d+)?', s)
    if m:
        return m.group(1)
    sys.exit(f'error: could not parse an arXiv ID from: {s}')


def fetch_entry(arxiv_id):
    url = f'https://export.arxiv.org/api/query?id_list={arxiv_id}'
    with urllib.request.urlopen(url, timeout=30) as r:
        root = ET.fromstring(r.read())
    entry = root.find('atom:entry', NS)
    if entry is None or entry.find('atom:id', NS) is None:
        sys.exit(f'error: no entry returned for {arxiv_id}')
    # the API returns an <entry> with an error title if the ID is bad
    title_el = entry.find('atom:title', NS)
    if title_el is not None and title_el.text and title_el.text.strip().lower() == 'error':
        sys.exit(f'error: arXiv API did not recognize ID {arxiv_id}')
    return entry


def format_author(name):
    """'Zhezheng Hao' -> 'Hao, Zhezheng'. Single-token names pass through."""
    parts = name.strip().split()
    if len(parts) == 1:
        return parts[0]
    return f'{parts[-1]}, {" ".join(parts[:-1])}'


def cite_key(authors, year, title):
    surname = re.sub(r'[^a-z]', '', authors[0].strip().split()[-1].lower())
    words = re.findall(r'[A-Za-z]+', title)
    first = next((w.lower() for w in words if w.lower() not in STOPWORDS),
                 words[0].lower() if words else 'untitled')
    return f'{surname}{year}{first}'


def to_bibtex(entry, arxiv_id):
    title = re.sub(r'\s+', ' ', entry.find('atom:title', NS).text).strip()
    authors = [a.find('atom:name', NS).text
               for a in entry.findall('atom:author', NS)]
    year = entry.find('atom:published', NS).text[:4]
    primary = entry.find('arxiv:primary_category', NS).attrib['term']

    fields = [
        ('title', title),
        ('author', ' and '.join(format_author(a) for a in authors)),
        ('year', year),
        ('eprint', arxiv_id),
        ('archivePrefix', 'arXiv'),
        ('primaryClass', primary),
        ('url', f'https://arxiv.org/abs/{arxiv_id}'),
    ]
    width = max(len(k) for k, _ in fields)
    lines = [f'@article{{{cite_key(authors, year, title)},']
    for k, v in fields:
        lines.append(f'  {k:<{width}} = {{{v}}},')
    lines.append('}')
    return '\n'.join(lines)


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__.strip())
    out = []
    for arg in sys.argv[1:]:
        arxiv_id = extract_id(arg)
        out.append(to_bibtex(fetch_entry(arxiv_id), arxiv_id))
    print('\n\n'.join(out))


if __name__ == '__main__':
    main()
