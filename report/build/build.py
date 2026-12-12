"""Build the two PDFs from the sources in this repository.

    python3 report/build/build.py report   # -> report/Nile-Care-report.pdf
    python3 report/build/build.py guide    # -> team/ASSEMBLY-GUIDE.pdf
    python3 report/build/build.py guide-ar # -> team/ASSEMBLY-GUIDE-AR.pdf

Needs pandoc and weasyprint. Run it from anywhere; paths are resolved from this file.
"""
import io, os, re, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
REP = os.path.join(REPO, 'report')


def read(fn):
    return io.open(os.path.join(REP, fn), encoding='utf-8').read()


def shift(line):
    n = 0
    while n < len(line) and line[n] == '#':
        n += 1
    if n and line[n:n + 1] == ' ' and n > 1:
        return line[1:]
    return line


def drop_first_h1(text):
    out, dropped = [], False
    for ln in text.split('\n'):
        if not dropped and ln.startswith('# '):
            dropped = True
            continue
        out.append(ln)
    return '\n'.join(out).strip('\n')


def shift_all(text):
    return '\n'.join(shift(ln) for ln in text.split('\n')).strip('\n')


STATUS = """# Status of this document

This document contains all eleven chapters of the report. Chapters 1, 2, 3, 4, 5, 6, 10 and 11 are
written as report text and are complete as prose. Chapters 7, 8 and 9 describe work that was configured
and staged on a preparation machine; they are complete as documentation, but their measurements are not
yet taken, because the laboratory they measure is still being rebuilt on the final host. Chapter 7
covers the Linux hosts, with the firewall and segmentation controls in Chapter 3 and the Windows
hardening in Chapter 4. Chapter 8 covers the Linux systems. Chapter 9 covers scenarios 4, 5 and 9.

Wherever a value depends on a step that has not run, it appears as `<PENDING>` followed by the command
that produces it, and the evidence register at the end of each chapter names the file that does not
exist yet. No number in this document is a measurement that was not taken, and no control is described
as operating when it is only configured. That distinction is deliberate and it is the one the report
can defend in a review: a chapter that says "staged, not executed, and here is the command that settles
it" is worth more than one that reads finished.
"""

TITLES = [
    ('chapter-3-architecture.md', 'Chapter 3 - Architecture'),
    ('chapter-4-windows.md', 'Chapter 4 - Windows Server implementation'),
    ('chapter-5-linux-stack.md', 'Chapter 5 - Linux server implementation'),
    ('chapter-6-cloud.md', 'Chapter 6 - Cloud disaster recovery'),
    ('chapter-7-linux-hardening.md', 'Chapter 7 - Security implementation'),
    ('chapter-8-linux-backup-replication.md', 'Chapter 8 - Backup, replication and restore'),
    ('chapter-9-linux-scenarios.md', 'Chapter 9 - Test results'),
    ('chapter-10-policies.md', 'Chapter 10 - Security policies'),
    ('chapter-11-conclusion.md', 'Chapter 11 - Conclusion'),
]


def build_report():
    raw = read('chapters-1-2.md')
    i = raw.index('\n## References\n')
    body = raw[:i]
    body = body[body.index('\n## Chapter 1'):]
    ch12 = shift_all(body)
    refs = shift_all(raw[i + 1:])

    parts = ["""---
title: "Nile Care Hospital"
subtitle: "Secure Hybrid Enterprise Infrastructure"
author: "Mahmoud Khaled"
date: "2026-12-12"
---

""", STATUS, '\n---\n\n', read('declaration.md'), '\n---\n\n', ch12, '\n']
    for fn, title in TITLES:
        parts += ['\n---\n\n# ' + title + '\n\n---\n\n', drop_first_h1(read(fn)), '\n']
    parts += ['\n---\n\n', refs, '\n']

    md = os.path.join(HERE, 'combined.md')
    io.open(md, 'w', encoding='utf-8').write('\n'.join(parts))
    html = os.path.join(HERE, 'combined.html')
    subprocess.run(['pandoc', md, '-o', html, '--standalone', '--toc', '--toc-depth=1',
                    '--css', os.path.join(HERE, 'report.css')], check=True)
    from weasyprint import HTML
    HTML(html).write_pdf(os.path.join(REP, 'Nile-Care-report.pdf'))
    print('report/Nile-Care-report.pdf')


def build_guide():
    src = os.path.join(REPO, 'team', 'ASSEMBLY-GUIDE.md')
    html = os.path.join(HERE, 'assembly.html')
    subprocess.run(['pandoc', src, '-o', html, '--standalone', '--toc', '--toc-depth=2',
                    '--css', os.path.join(HERE, 'assembly.css'),
                    '--metadata', 'title=Assembly guide',
                    '--metadata', 'subtitle=From an empty VMware Workstation to the whole estate',
                    '--metadata', 'author=Mahmoud Khaled',
                    '--metadata', 'date=2026-12-12'], check=True)
    from weasyprint import HTML
    HTML(html).write_pdf(os.path.join(REPO, 'team', 'ASSEMBLY-GUIDE.pdf'))
    print('team/ASSEMBLY-GUIDE.pdf')


LRI, PDI = '\u2066', '\u2069'
UNIT_RE = re.compile(r'(?<![\w.\-/])(\d+(?:[.,]\d+)?\s?(?:GB|MB|TB|KB|GHz|MHz|Mbps|vCPU)'
                     r'(?:\s[A-Za-z][A-Za-z-]*)?)(?![\w])')


def ar_bidi(md):
    """Keep a number and its unit one LTR run, and a sentence-final period with
    the bold term it follows, so neither gets reordered or wrapped alone in RTL text."""
    parts = []
    for seg in re.split(r'(`[^`]*`)', md):
        if seg.startswith('`'):
            parts.append(seg)
            continue
        seg = UNIT_RE.sub(lambda m: LRI + m.group(1) + PDI, seg)
        parts.append(seg)
    s = ''.join(parts)
    s = re.sub(r'\*\*([A-Za-z0-9][A-Za-z0-9 :/._…&+\-→]*)\*\*\.',
               lambda m: '**' + m.group(1) + '.**', s)
    return s


def build_guide_ar():
    src = os.path.join(REPO, 'team', 'ASSEMBLY-GUIDE-AR.md')
    prepped = os.path.join('/tmp', 'assembly-ar.prep.md')
    with open(src, encoding='utf-8') as fh:
        with open(prepped, 'w', encoding='utf-8') as out:
            out.write(ar_bidi(fh.read()))
    src = prepped
    html = os.path.join(HERE, 'assembly-ar.html')
    subprocess.run(['pandoc', src, '-o', html, '--standalone', '--toc', '--toc-depth=2',
                    '--css', os.path.join(HERE, 'arabic.css'),
                    '-V', 'lang=ar', '-V', 'dir=rtl',
                    '--metadata', 'title=دليل التجميع',
                    '--metadata', 'subtitle=من VMware Workstation فاضي للـ estate كاملة',
                    '--metadata', 'author=Mahmoud Khaled',
                    '--metadata', 'date=2026-12-12'], check=True)
    from weasyprint import HTML
    HTML(html).write_pdf(os.path.join(REPO, 'team', 'ASSEMBLY-GUIDE-AR.pdf'))
    print('team/ASSEMBLY-GUIDE-AR.pdf')


if __name__ == '__main__':
    what = sys.argv[1] if len(sys.argv) > 1 else 'report'
    if what == 'report':
        build_report()
    elif what == 'guide':
        build_guide()
    elif what == 'guide-ar':
        build_guide_ar()
    else:
        sys.exit('usage: build.py [report|guide|guide-ar]')
