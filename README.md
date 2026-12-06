# Terrestrial Hydrology Lab website (GitHub Pages)

Static copy of https://www.httpswwwucterrestrialhydrology.org/ (Wix), rebuilt as plain HTML/CSS so it can be hosted free on GitHub Pages. Same pages, same order, same content and look.

| Page | File | Old Wix URL |
|---|---|---|
| Home | `index.html` | `/` |
| Team | `team.html` | `/copy-of-team` |
| News | `news.html` | `/news` |
| Projects | `projects.html` | `/copy-of-projects1` |
| Publications | `publications.html` | `/publications` |
| Data | `data.html` | `/copy-of-projects` |
| Photos | `photos.html` | `/about-1` |
| Join the Lab | `join.html` | `/copy-of-join-the-lab1` |

Shared style: `css/style.css`. Small scripts (mobile menu, photo lightbox): `js/main.js`. Images: `images/` holds your originals plus web-sized copies made by `tools/prepare-images.ps1`.

## 1. Prepare the images

Put your original photos/figures in `images/`, then run:

```powershell
powershell -ExecutionPolicy Bypass -File tools\prepare-images.ps1
```

It makes resized copies (max 1600 px; TIFF figures become PNG) under the names the pages use, lists any slot still missing, and writes `.gitignore` so only those copies are published, not the originals. Which original goes into which slot is set in the list at the top of the script.

## 2. Preview locally

Double-click `index.html`, or run a small server in this folder:

```powershell
python -m http.server 8000
```

then open http://localhost:8000.

## 3. Publish on GitHub Pages

1. Create a GitHub repository. For the address `https://<username>.github.io/`, name it `<username>.github.io`; any other name gives `https://<username>.github.io/<repo>/`.
2. Upload this folder (`.gitignore` keeps the large originals, `CLAUDE.md` and `.claude/` out):
   ```powershell
   git init
   git add .
   git commit -m "Lab website"
   git branch -M main
   git remote add origin https://github.com/<username>/<repo>.git
   git push -u origin main
   ```
3. On GitHub: **Settings → Pages → Build and deployment → Source: Deploy from a branch**, branch `main`, folder `/ (root)`. The site is live in a minute or two.

### Keep your own domain (optional)

To keep `www.httpswwwucterrestrialhydrology.org`:
1. In **Settings → Pages → Custom domain**, enter `www.httpswwwucterrestrialhydrology.org` and save (GitHub adds a `CNAME` file).
2. At your domain registrar (where the domain was bought — possibly through Wix), set a DNS `CNAME` record for `www` pointing to `<username>.github.io`, and for the bare domain add `A` records to `185.199.108.153`, `185.199.109.153`, `185.199.110.153`, `185.199.111.153`.
3. After DNS works, tick **Enforce HTTPS**. Cancel the Wix premium plan only after the new site is live. If the domain is registered with Wix, transfer it or change its DNS in Wix first.

## Updating content

- **News**: in `news.html`, copy a month block (`<h3 class="news-month">` + `<ul>`) to the top.
- **Publications**: in `publications.html`, add an `<li>` under the right year.
- **Team**: in `team.html`, copy a `<div class="member">` block and change the photo, name and bio.
- **Photos**: add the file to `images/` and copy a line in `photos.html`.
- The header menu is repeated at the top of every page; if you add a page, add its link in each file.
