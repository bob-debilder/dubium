"""Generate accepted-paper pages from manuscript-register.csv; run before adding an accepted paper."""
import csv
import datetime as dt
import html
import re
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parent
def esc(s): return html.escape(s, quote=True)
def slug(s):
    s = s.replace("Ø", "O").replace("ø", "o")
    s = unicodedata.normalize("NFKD", s).encode("ascii", "ignore").decode().lower()
    return re.sub(r"[^a-z0-9]+", "-", s).strip("-")
def date(s):
    d = dt.date.fromisoformat(s)
    return f"{d.day} {d.strftime('%B')} {d.year}"
with (ROOT / "manuscript-register.csv").open(encoding="utf-8", newline="") as f:
    rows = [r for r in csv.DictReader(f) if r["accepted"] and re.fullmatch(r"Dubium-\d+", r["identifier"])]
rows.sort(key=lambda r: (r["accepted"], r["identifier"]), reverse=True)
for r in rows:
    r["names"] = [a.strip() for a in r["authors"].split(";")]
def author_href(name): return f"author-{slug(name)}.html"
def article(r):
    names = ", ".join(f'<a href="{author_href(a)}">{esc(a)}</a>' for a in r["names"])
    return (f'<article class="publication-entry" data-date="{esc(r["accepted"])}" data-title="{esc(r["title"])}">\n'
            f'<h3><a href="{esc(r["identifier"])}.html">{esc(r["title"])}</a></h3>\n'
            f'<p>{names}<br><small>{esc(r["identifier"])} · Accepted {date(r["accepted"])}</small></p>\n</article>\n')
def raw(s): return "\n```{=html}\n" + s + "\n```\n"
def write(name, text): (ROOT / name).write_text(text, encoding="utf-8")
notice = "\n::: {.satire-notice}\n**Satire.** Publications on this website are fictional scholarly works and are not evidence of real-world scientific findings.\n:::\n"
write("index.qmd", '---\npagetitle: "Dubium | Satirical research"\n---\n\n::: {.masthead}\n# Dubium\n\nResearch in the advancement of doubt.\n:::\n\nAn independent publishing project for mock research papers and scholarly satire.\n\n## Recently accepted publications\n' + raw("".join(article(r) for r in rows[:10])) + "\n[Complete publication archive](papers.qmd) · [Instructions to Authors](instructions-to-authors.qmd)\n" + notice)
years = sorted({r["accepted"][:4] for r in rows}, reverse=True)
archive = (
    '<div class="row g-3 align-items-end mb-3">\n'
    '<div class="col-md-8"><label for="archive-search" class="form-label">Search publications</label>'
    '<input type="search" class="form-control" id="archive-search" placeholder="Title, author, or manuscript ID" autocomplete="off"></div>\n'
    '<div class="col-md-4"><label for="archive-year" class="form-label">Acceptance year</label>'
    '<select id="archive-year" class="form-select"><option value="">All years</option>'
    + "".join(f'<option value="{y}">{y}</option>' for y in years)
    + '</select></div></div>\n'
    '<p id="archive-count" class="text-muted" role="status" aria-live="polite"></p>\n'
)
for y in years:
    archive += f'<section class="publication-year" data-year="{y}"><h2>{y}</h2>\n' + "".join(article(r) for r in rows if r["accepted"].startswith(y)) + "</section>\n"
archive += """<script>
(() => {
  const search = document.getElementById('archive-search');
  const year = document.getElementById('archive-year');
  const count = document.getElementById('archive-count');
  const sections = [...document.querySelectorAll('.publication-year')];
  const normalise = value => value.toLowerCase().normalize('NFD')
    .replace(/[\\u0300-\\u036f]/g, '').replace(/ø/g, 'o');
  function filterPublications() {
    const terms = normalise(search.value.trim()).split(/\\s+/).filter(Boolean);
    let visibleCount = 0;
    for (const section of sections) {
      let sectionCount = 0;
      const matchesYear = !year.value || section.dataset.year === year.value;
      for (const paper of section.querySelectorAll('.publication-entry')) {
        const text = normalise(paper.textContent);
        const matches = matchesYear && terms.every(term => text.includes(term));
        paper.hidden = !matches;
        if (matches) sectionCount++;
      }
      section.hidden = sectionCount === 0;
      visibleCount += sectionCount;
    }
    count.textContent = visibleCount === 0 ? 'No matching publications.'
      : visibleCount + (visibleCount === 1 ? ' publication' : ' publications');
  }
  search.addEventListener('input', filterPublications);
  year.addEventListener('change', filterPublications);
  filterPublications();
})();
</script>"""
write("papers.qmd", '---\ntitle: "Publication archive"\n---\n\nAll accepted papers and research bulletins, grouped by acceptance year.\n' + raw(archive))
authors = sorted({a for r in rows for a in r["names"]})
for a in authors:
    body = '<label for="author-sort">Sort by</label> <select id="author-sort"><option value="date">Acceptance date (newest first)</option><option value="title">Title (A–Z)</option></select>\n<div id="author-publications">\n'
    body += "".join(article(r) for r in rows if a in r["names"]) + "</div>\n"
    body += """<script>
document.getElementById('author-sort').addEventListener('change', function () {
  const list = document.getElementById('author-publications');
  Array.from(list.children).sort((a,b) => this.value === 'title'
    ? a.dataset.title.localeCompare(b.dataset.title)
    : b.dataset.date.localeCompare(a.dataset.date) || b.dataset.title.localeCompare(a.dataset.title))
    .forEach(article => list.appendChild(article));
});
</script>"""
    write(f"author-{slug(a)}.qmd", f'---\ntitle: "{a}"\n---\n\nAccepted publications.\n' + raw(body) + "\n[Complete publication archive](papers.qmd)\n")
