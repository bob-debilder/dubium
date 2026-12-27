# Dubium

Quarto website for https://dubium.ca. This is an explicitly satirical project.

## Local development

```sh
quarto preview
quarto render
```

Source content is stored as `.qmd` files. Add approved public content only.
The rendered static website is in `_site/` and is intentionally ignored by Git.
The GitHub Actions workflow builds and deploys it from the `main` branch.

## First publication

From this directory, in a terminal with network access:

```sh
gh auth status
gh repo create bob-debilder/dubium --public --source=. --remote=origin --push
```

If the repository already exists, inspect it first rather than overwrite it.
On GitHub, visit Settings → Pages and select **GitHub Actions** as the publishing
source. Then run the Publish Quarto website workflow from the Actions tab.

## Custom domain

Verify the domain in your GitHub account's Pages settings. Configure the
custom domain `dubium.ca` in this repository's Pages settings before pointing
DNS records at GitHub Pages. GitHub Actions deployments use the Pages setting,
not the CNAME file, to activate the domain. The source CNAME is retained as
documentation and for compatibility with branch-based publication.

Follow the current official instructions:
- https://docs.github.com/en/pages/configuring-a-custom-domain-for-your-github-pages-site/managing-a-custom-domain-for-your-github-pages-site
- https://quarto.org/docs/publishing/github-pages.html

Once the DNS check succeeds, enable HTTPS enforcement. Do not modify mail
records. Do not publish drafts, private source material, or sensitive data.

## Computational papers

The build supports static Quarto Markdown and R analysis using R, knitr and
rmarkdown. Dubium-0005 regenerates its computational figure and fitted estimates
on every render. Before adding other executable analysis, configure any additional
runtime and dependencies in the workflow, or use appropriately verified frozen results.


## Corresponding authors

For each new publication, select one corresponding author uniformly from its
actual author list with R:

```r
corresponding_author <- sample(authors, size = 1)
```

Record the selected name and its agreed firstname@dubiumrx.ca address in the
paper's source. Do not repeat the draw when revising or rendering that paper.
The author roster is Robbert de Bilder, Igor von Grindstein, Gerald Peck,
Ella Longley, Desmond Doubleday, and Callie Katt. Include only actual
contributors to each satirical paper in its author list.

The institutional affiliation is Occam Café Laboratory, Peachland, British Columbia, Canada (fictional institutional address).
Use Peachland, British Columbia, Canada for all Dubium and DubiumRx publications authored by Robbert de Bilder or Igor von Grindstein.
Correspondence aliases are proposed; configure forwarding separately.

The journal name is Dubium, without a trademark symbol. Callie Katt is Editor-in-Chief (callie@dubiumrx.ca). Corporate and product trademarks retain their marks.

## Manuscript identifiers and dates

Assign each manuscript a permanent, sequential identifier of the form
`Dubium-0001`, starting at 0001 and never reusing a number. Append a lowercase
Greek beta (β) directly to the identifier for a draft (e.g. `Dubium-0001β`).
Remove the beta on acceptance; retain the serial number.

Display the manuscript identifier and dates of submission and acceptance on
the first page of the PDF and in the HTML article's front matter. Use documented
dates; do not invent historical submission dates when records are missing.
Use the following register to avoid duplicate identifiers. The first three
serial numbers are assigned in order of their original appearance in the journal.
The submission and acceptance dates for these inaugural manuscripts are
assigned as 22 December 2026 by editorial decision.

| Identifier | Manuscript | Submitted | Accepted |
| --- | --- | --- | --- |
| Dubium-0001 | The DUBIOUS-01 trial | 22 December 2026 | 22 December 2026 |
| Dubium-0002 | Rhizomatic and Neural Networks | 22 December 2026 | 22 December 2026 |
| Dubium-0003 | Skepticillin | 22 December 2026 | 22 December 2026 |
| Dubium-0005 | Instrument-Specific Chromatic Induction of Dietary Preference in an Elderly Scandinavian Male | 22 December 2026 | 23 December 2026 |

Dubium-0004 is assigned to The Precision of Ignorance (accepted 27 December 2026). Do not reuse any assigned identifier.

## Permanent document URLs

Use the exact manuscript identifier as the Quarto source filename and as the
HTML and PDF basename, e.g. `Dubium-0002.qmd`,
`https://dubium.ca/Dubium-0002.html`, and
`https://dubium.ca/Dubium-0002.pdf`. Earlier descriptive HTML URLs redirect
to serial-number URLs, and earlier PDF names point to identical copies of
the generated serial-number PDFs.

## Internet Archive preservation

After successful GitHub Pages deployment, the archive job reads the accepted
manuscripts in `manuscript-register.csv` and retrieves the public serial-number
HTML and PDF. Add a register row when a new paper is accepted. Drafts and
entries without an acceptance date are excluded. The archive item uses the
manuscript ID and records title, authors, acceptance date, and canonical source.
Existing archive files are not overwritten. A changed file requires an explicit
revision decision. The Wayback Machine receives the two public URLs.

Obtain Internet Archive S3-like keys from https://archive.org/account/s3.php
and set the repository secrets `IA_ACCESS_KEY` and `IA_SECRET_KEY`. Never put
credentials in a file or a commit. With either key absent, the archive job
reports a skip. Deposit and capture links are recorded in the GitHub Actions
run summary, not committed automatically. A failed archive job does not undo
the successful website deployment. Rerun the workflow to retry.

The deposited HTML is the published HTML; external styling and scripts may
require the associated website or the Wayback capture.

## Visitor counter

The public footer displays the cumulative GoatCounter page-visit total for
dubium.ca. The dashboard at https://dubium.goatcounter.com/ is restricted
to logged-in account users. Visits are counted only on the live domain; local
previews and archived copies do not contribute. The total is not a count of
distinct people and can omit visits blocked by browsers or ad blockers.

## Hyperlinked citations and references

For web-accessible sources, link each reference and corresponding in-text
citation in both HTML and PDF. Prefer DOI URLs, followed by stable authoritative
landing pages. Retain the chosen citation style and full bibliographic details,
and verify the destination. For manually formatted references, use Markdown
links; for citation-processed manuscripts, use linked citations to bibliography
entries that contain clickable DOI or URL links.
