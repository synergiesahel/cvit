#!/usr/bin/env python3
"""Contrôle de sécurité des pages du site C-VIT.

Pour chaque page, vérifie que :
  1. toute source externe chargée par la page est autorisée par sa balise Content-Security-Policy ;
  2. tout script ou feuille de style externe est figé par une empreinte d'intégrité ;
  3. aucune ressource n'est appelée en http.

Usage : python3 outils/verifier_securite.py   (code de sortie 1 si un point échoue)
"""
import re
import sys
from pathlib import Path
from urllib.parse import urlparse

RACINE = Path(__file__).resolve().parent.parent
PAGES = ["index.html", "tableau-de-bord/index.html", "relais/index.html"]
SANS_EMPREINTE = {"fonts.googleapis.com"}  # feuille générée à la demande : pas d'empreinte possible


def origine(url):
    u = urlparse(url)
    return (u.scheme + "://" + u.netloc) if u.scheme and u.netloc else ""


def autorise(regles, directive, org):
    sources = regles.get(directive) or regles.get("default-src") or []
    hote = urlparse(org).netloc
    for s in sources:
        if s == org or s == "https:":
            return True
        if s.startswith("https://*.") and hote.endswith(s[len("https://*"):]):
            return True
    return False


def controle(page):
    html = (RACINE / page).read_text(encoding="utf8")
    erreurs = []
    m = re.search(r'<meta http-equiv="Content-Security-Policy" content="([^"]+)"', html)
    if not m:
        return ["aucune balise Content-Security-Policy"]
    regles = {}
    for bloc in m.group(1).split(";"):
        mots = bloc.split()
        if mots:
            regles[mots[0]] = [x.strip("'") if x.startswith("'") else x for x in mots[1:]]

    besoins = []  # (directive, adresse, description)
    for balise in re.findall(r"<script\b[^>]*\bsrc=\"(https?://[^\"]+)\"[^>]*>", html):
        besoins.append(("script-src", balise, "script"))
    for tag in re.findall(r"<link\b[^>]*>", html):
        href = re.search(r'href="(https?://[^"]+)"', tag)
        if href and "stylesheet" in tag:
            besoins.append(("style-src", href.group(1), "feuille de style"))
    for attr in ("src", "data-src"):
        for u in re.findall(r"<img\b[^>]*\b" + attr + r'="(https?://[^"]+)"', html):
            besoins.append(("img-src", u, "image"))
    for srcset in re.findall(r'\b(?:srcset|data-srcset)="([^"]+)"', html):
        for part in srcset.split(","):
            u = part.strip().split(" ")[0]
            if u.startswith("http"):
                besoins.append(("img-src", u, "image"))
    for u in re.findall(r'<iframe\b[^>]*\bsrc="(https?://[^"]+)"', html):
        besoins.append(("frame-src", u, "cadre"))
    for u in re.findall(r"url\(['\"]?(https?://[^'\")]+)", html):
        besoins.append(("img-src", u, "image de style"))

    # Adresses écrites dans les scripts : classées selon leur usage
    scripts = "\n".join(re.findall(r"<script>([\s\S]*?)</script>", html))
    for u in set(re.findall(r"[\"'](https?://[^\"'\s<>]+)", scripts)):
        hote = urlparse(u).netloc
        if "{z}" in u or re.search(r"\.(png|jpe?g|webp|svg)(\?|$)", u):
            besoins.append(("img-src", u, "image ou fond de carte dans un script"))
        elif re.search(r"\.js(\?|$)", u):
            besoins.append(("script-src", u, "script chargé par un script"))
            if not re.search(re.escape(u) + r"[\"'];\s*s\.integrity\s*=", scripts):
                erreurs.append("script chargé sans empreinte d'intégrité : " + u)
        elif re.search(r"\.css(\?|$)", u) or hote == "fonts.googleapis.com":
            besoins.append(("style-src", u, "feuille de style dans un script"))
        elif hote.endswith("supabase.co"):
            besoins.append(("connect-src", u, "base de données"))
        # les autres adresses sont des liens ou des mentions : la navigation n'est pas filtrée

    for directive, u, quoi in besoins:
        if u.startswith("http://"):
            erreurs.append(quoi + " appelé en http : " + u)
            continue
        org = origine(u)
        if not autorise(regles, directive, org):
            erreurs.append(quoi + " non autorisé par la règle " + directive + " : " + org)

    for tag in re.findall(r"<(?:script\b[^>]*\bsrc=|link\b[^>]*stylesheet[^>]*\bhref=)\"https?://[^>]*>", html):
        adr = re.search(r'(?:src|href)="(https?://[^"]+)"', tag).group(1)
        if urlparse(adr).netloc in SANS_EMPREINTE:
            continue
        if "integrity=" not in tag:
            erreurs.append("ressource externe sans empreinte d'intégrité : " + adr)
        if re.search(r"@\d+(/|$)|@latest", adr) and not re.search(r"@\d+\.\d+\.\d+", adr):
            erreurs.append("version non figée : " + adr)
    return sorted(set(erreurs))


def main():
    echec = False
    for page in PAGES:
        erreurs = controle(page)
        if erreurs:
            echec = True
            print("ÉCHEC  " + page)
            for e in erreurs:
                print("   - " + e)
        else:
            print("OK     " + page)
    if echec:
        print("\nPour autoriser une nouvelle source : l'ajouter à la balise Content-Security-Policy de la page, voir SECURITE.md.")
    return 1 if echec else 0


if __name__ == "__main__":
    sys.exit(main())
