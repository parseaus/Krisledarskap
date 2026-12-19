#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
shopt -s nullglob

KURS="Krisledarskap"
KURSKOD="1SÄ12R"
LARARE="KA"

# skapa PDF-filer först om DeckTape och pdf.sh finns
if [ -x ./pdf.sh ] && command -v decktape >/dev/null 2>&1; then
  ./pdf.sh
fi

falt() { sed -n "$1" "$2" | head -n 1; }

{
cat <<EOF
<!DOCTYPE html>
<html lang="sv">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>$KURS</title>
<style>
:root {
  --text: #1c1c1c; --accent: #1f4b73; --yta: #f3f0e8; --dampad: #5e5a54;
  --linje: #c9c3b8; --markering: #f4e7b0;
  --serif: "Libertinus Serif", "Linux Libertine O", Georgia, "Times New Roman", serif;
  --sans: "Libertinus Sans", "Linux Biolinum O", "Helvetica Neue", Arial, sans-serif;
  --not: 11rem;
}
* { box-sizing: border-box; }
html { font-size: 17px; }
body { margin: 0; background: #fff; color: var(--text); font-family: var(--serif); line-height: 1.4; }
.sida { max-width: 62rem; margin: 0 auto; padding: 3rem 2rem 2.5rem; }
.rad { display: grid; grid-template-columns: var(--not) 1fr; column-gap: 1.5rem; }
.etikett { font-family: var(--sans); font-size: .72rem; font-weight: 700; letter-spacing: .06em;
           text-transform: uppercase; line-height: 1.5; }
.etikett.accent { color: var(--accent); }
.etikett.dampad { color: var(--dampad); }
h1 { font-family: var(--sans); font-size: 1.85rem; line-height: 1.15; margin: 0; }
.huvud { padding-bottom: 1.6rem; }
h2 { font-family: var(--sans); font-size: 1.08rem; margin: 1.6rem 0 .5rem; }
ol { list-style: none; margin: 0; padding: 0; counter-reset: lektion; }
li { counter-increment: lektion; border-top: 1px solid var(--linje); display: grid; grid-template-columns: 1fr auto; column-gap: 1.5rem; align-items: start; }
li a.post { display: grid; grid-template-columns: var(--not) 1fr; column-gap: 1.5rem; padding: 1rem 0 1.1rem;
       color: inherit; text-decoration: none; }
li a:hover, li a:focus-visible { background: var(--yta); }
.nr::before { content: counter(lektion); display: block; font-family: var(--sans); font-weight: 700;
              font-size: 1.5rem; line-height: 1.1; color: var(--accent); }
.titel { display: block; font-family: var(--sans); font-weight: 700; font-size: 1.08rem; line-height: 1.3; }
li a:hover .titel { text-decoration: underline; text-decoration-color: var(--accent); text-underline-offset: .2em; }
.beskr { display: block; margin-top: .2rem; color: var(--dampad); font-size: .95rem; }
a.pdf { margin-top: 1rem; font-family: var(--sans); font-size: .72rem; font-weight: 700; letter-spacing: .06em;
        text-transform: uppercase; color: var(--accent); text-decoration: none;
        border: 1px solid var(--accent); padding: .1rem .45rem; }
a.pdf:hover, a.pdf:focus-visible { background: var(--accent); color: #fff; }
.tom { color: var(--dampad); }
footer { margin-top: 2rem; border-top: 1px solid var(--linje); padding-top: .5rem; }
@media (max-width: 640px) {
  .rad, li a.post { grid-template-columns: 1fr; row-gap: .4rem; }
  .nr::before { display: inline; margin-right: .6rem; }
}
</style>
</head>
<body>
<div class="sida">
<div class="rad huvud">
  <div><div class="etikett accent">Presentationer</div><div class="etikett dampad">$KURSKOD</div></div>
  <div><h1>$KURS</h1></div>
</div>
<ol>
EOF

n=0
for f in lektioner/*.html; do
  [ -e "$f" ] || continue
  n=$((n+1))
  titel=$(falt 's:.*<title>\(.*\)</title>.*:\1:p' "$f")
  over=$(falt 's:.*<p class="ks-overrubrik">\(.*\)</p>.*:\1:p' "$f")
  under=$(falt 's:.*<p class="ks-undertitel">\(.*\)</p>.*:\1:p' "$f")
  datum=$(falt 's:.*<span class="ks-etk">Datum</span>\([0-9-]*\).*:\1:p' "$f")
  echo "<li><a class=\"post\" href=\"$f\">"
  echo "<span><span class=\"nr\"></span><span class=\"etikett dampad\">${datum}</span></span>"
  echo "<span><span class=\"titel\">${titel:-$(basename "$f" .html)}</span>"
  [ -n "$over" ]  && echo "<span class=\"beskr\">$over</span>"
  [ -n "$under" ] && echo "<span class=\"beskr\">$under</span>"
  echo "</span></a>"
  [ -e "pdf/$(basename "$f" .html).pdf" ] && echo "<a class=\"pdf\" href=\"pdf/$(basename "$f" .html).pdf\">PDF</a>"
  echo "</li>"
done
[ "$n" -eq 0 ] && echo '<li><span class="tom">Inga presentationer ännu.</span></li>'

cat <<EOF
</ol>
<footer class="etikett dampad">$(date +%F) · $LARARE</footer>
</div>
</body>
</html>
EOF
} > index.html

git add -A
git commit -m "Uppdatera ${1:-presentationer}" || echo "Inget nytt att spara"
git push
