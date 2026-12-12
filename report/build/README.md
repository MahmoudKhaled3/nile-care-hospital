# Building the two PDFs

Both documents are built from the sources in this repository, so the committed PDFs can be reproduced
rather than trusted.

```
python3 report/build/build.py report    # -> report/Nile-Care-report.pdf
python3 report/build/build.py guide     # -> team/ASSEMBLY-GUIDE.pdf
```

Requirements: `pandoc` and `weasyprint`. The script writes its intermediate `combined.md`,
`combined.html` and `assembly.html` here and leaves them untracked.

The report is assembled in reading order: the status page, `report/declaration.md`, Chapters 1 and 2 from
`report/chapters-1-2.md`, Chapters 3 to 11 from their own files, and the reference list that closes
`chapters-1-2.md`.

One table needs a landscape page: the inter-VLAN policy matrix in section 3.6 has nine columns and is
clipped in portrait. It is wrapped in a `landscape` fenced div in `report/chapter-3-architecture.md`, and
`report.css` gives that class an A4 landscape page. If the matrix ever grows a column, check the render
again rather than assuming it still fits.
