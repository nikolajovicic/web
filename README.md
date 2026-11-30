# Moje web aplikacije

Svaka web aplikacija je **zaseban folder** u korenu ovog repozitorijuma.
Sve se automatski objavljuje na GitHub Pages pri svakom push-u na `main`:

- Spisak svih aplikacija: `https://nikolajovicic.github.io/web/`
- Pojedinačna aplikacija: `https://nikolajovicic.github.io/web/<ime-foldera>/`

## Dodavanje nove aplikacije

**Obična (statička) aplikacija** — HTML/CSS/JS bez build koraka:

```
moja-app/
  index.html
  style.css
  app.js
```

**Aplikacija sa build korakom** (Vite, React, ...) — folder sa `package.json`
koji ima `build` skriptu. Build mora da napravi `dist/`, `build/` ili `out/`
folder sa `index.html`. Pošto se aplikacija servira sa `/web/<ime>/`, koristi
relativne putanje (npr. u Vite-u: `base: './'` u `vite.config.js`).

Commit + push na `main` — aplikacija se pojavljuje u spisku za minut-dva.
Naziv u spisku se uzima iz `<title>` taga.

## Jednokratno podešavanje

Na GitHub-u: **Settings → Pages → Build and deployment → Source: GitHub Actions**.

## Lokalno pokretanje

```bash
bash scripts/build.sh
python3 -m http.server -d _site 8000
# otvori http://localhost:8000/
```
