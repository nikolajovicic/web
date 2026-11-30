#!/usr/bin/env bash
# Pravi _site/ folder: svaka aplikacija (folder u korenu repozitorijuma)
# dobija svoj podfolder, a _site/index.html je spisak svih aplikacija.
#
# - Statička aplikacija: folder sa index.html -> kopira se kakav jeste.
# - Aplikacija sa build korakom: folder sa package.json koji ima "build"
#   skriptu -> pokreće se npm install + npm run build, pa se kopira
#   izlazni folder (dist/, build/ ili out/).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/_site"
rm -rf "$OUT"
mkdir -p "$OUT"

links=""
for dir in "$ROOT"/*/; do
  name="$(basename "$dir")"
  case "$name" in
    _site|scripts|node_modules|.*) continue ;;
  esac

  if [ -f "$dir/package.json" ] && grep -q '"build"' "$dir/package.json"; then
    echo "==> $name: npm build"
    (cd "$dir" && { [ -f package-lock.json ] && npm ci || npm install; } && npm run build)
    built=""
    for candidate in dist build out; do
      if [ -f "$dir/$candidate/index.html" ]; then built="$dir/$candidate"; break; fi
    done
    if [ -z "$built" ]; then
      echo "GREŠKA: $name nema dist/, build/ ili out/ sa index.html posle build-a" >&2
      exit 1
    fi
    cp -r "$built" "$OUT/$name"
  elif [ -f "$dir/index.html" ]; then
    echo "==> $name: statička"
    mkdir -p "$OUT/$name"
    (cd "$dir" && tar --exclude=node_modules -cf - .) | (cd "$OUT/$name" && tar -xf -)
  else
    continue
  fi

  title="$name"
  if [ -f "$OUT/$name/index.html" ]; then
    t="$(grep -o -i '<title>[^<]*</title>' "$OUT/$name/index.html" | head -1 | sed -E 's/<\/?[tT][iI][tT][lL][eE]>//g')"
    [ -n "$t" ] && title="$t"
  fi
  links="$links      <li><a href=\"./$name/\">$title</a> <code>/$name/</code></li>
"
done

touch "$OUT/.nojekyll"
cat > "$OUT/index.html" <<HTML
<!doctype html>
<html lang="sr">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Moje web aplikacije</title>
  <style>
    :root { color-scheme: light dark; }
    body { font-family: system-ui, sans-serif; max-width: 640px; margin: 3rem auto; padding: 0 1rem; line-height: 1.5; }
    ul { list-style: none; padding: 0; }
    li { padding: .75rem 1rem; border: 1px solid #8884; border-radius: 8px; margin-bottom: .5rem; }
    a { font-weight: 600; text-decoration: none; }
    code { opacity: .6; margin-left: .5rem; }
  </style>
</head>
<body>
  <h1>Moje web aplikacije</h1>
  <ul>
$links  </ul>
</body>
</html>
HTML

echo "Gotovo: $OUT"
