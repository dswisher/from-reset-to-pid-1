---
type: story
color: purple
depends_on:
  - quarto-book-setup
---

# Publish the HTML book to GitHub Pages

Use GitHub Actions to check that the Quarto book builds on pull requests and publish the HTML when changes land on the default branch.

## Walkthrough

1. Add a workflow that installs Quarto and runs `quarto render book --to html` from the repository root. Check out both `book/` and `labs/` so Quarto can read the assembly snippets.
2. In **Settings → Pages**, set **Source** to **GitHub Actions**. On pushes to the default branch, upload `book/_book` as a Pages artifact and deploy it with GitHub's Pages actions. Pull requests should build but never deploy.
3. Verify the published site and add its URL to the repository README.

## Acceptance criteria

- [ ] A pull request builds the HTML book without deploying it.
- [ ] A push to the default branch publishes the HTML book without a `gh-pages` branch or checked-in HTML.
- [ ] The site loads at the documented Pages URL, and chapter navigation, the assembly excerpt, and the light/dark toggle work.

PDF publishing is out of scope. The workflow does not need NASM or QEMU.
