#!/usr/bin/env python3
"""Builds the pictures behind overview.md and overview.en.md from the two HTML pages.

The pages are in docs/lihai-engineering/ of the skill's repository. Run it in a clone of
that repository, not in an installed copy of the skill.

    build_overview.py                                build all the pictures
    build_overview.py --check                        write nothing, only check
    build_overview.py --height en-3-approvals=560    also set a picture's height

Needs only Python. Each <header> or <section> of a page becomes one picture, in the order
the pictures appear in the page's .md file. A picture keeps the height it already has.
Writes nothing when the two languages differ in structure or a page does not fit the rules.
"""
import argparse, os, re, sys
import xml.etree.ElementTree as ET

REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), *[".."] * 4))
ROOT = os.path.join(REPO, "docs", "lihai-engineering")
WIDTH = 1100
PAGES = (("overview.html", "overview.md", "he", "rtl"), ("overview.en.html", "overview.en.md", "en", "ltr"))
# An image can be scaled, so sizes that depend on the window become fixed ones.
FIXED_CSS = (
    ("padding:clamp(24px,4vw,48px) max(5vw,16px)", "padding:44px 55px"),
    ("clamp(30px,5vw,46px)", "46px"),
    ("clamp(23px,3vw,30px)", "30px"),
    ("overflow-x:clip", "min-height:100%"),
    ("body{", ".page{"),
)


def fail(message):
    sys.exit("overview: " + message)


def read(name):
    path = os.path.join(ROOT, name)
    if not os.path.exists(path):
        return ""
    with open(path, encoding="utf-8") as f:
        return f.read()


def body_of(html):
    return re.search(r"<body>(.*)</body>", html, re.S).group(1)


def css_of(html, page):
    css = re.search(r"<style>(.*?)</style>", html, re.S).group(1).strip()
    for old, new in FIXED_CSS:
        if css.count(old) != 1:
            fail(f"{page}: expected this CSS once: {old}")
        css = css.replace(old, new)
    css, found = re.subn(r"@media\(max-width:680px\)\{.*\}\}\s*$", "", css)
    if found != 1 or re.search(r"\dvw|[<&]", css):
        fail(f"{page}: a CSS size still depends on the window, add it to FIXED_CSS")
    return css


def picture(css, part, lang, direction, height):
    soft = " soft" if part.startswith("<header") else ""
    svg = f'''<svg xmlns="http://www.w3.org/2000/svg" width="{WIDTH}" height="{height}" viewBox="0 0 {WIDTH} {height}">
<style>{css}
.soft{{background:var(--soft)}}</style>
<foreignObject x="0" y="0" width="{WIDTH}" height="{height}">
<div xmlns="http://www.w3.org/1999/xhtml" class="page{soft}" lang="{lang}" dir="{direction}" style="height:{height}px">
{part}
</div>
</foreignObject>
</svg>
'''
    ET.fromstring(svg.encode())  # stops here if the picture is not valid
    return svg


def check_languages():
    he, en = (re.findall(r"<[^>]+>", body_of(read(page[0]))) for page in PAGES)
    if he != en:
        at = next((i for i, (a, b) in enumerate(zip(he, en)) if a != b), min(len(he), len(en)))
        fail(f"the two pages differ in structure at tag {at + 1}: Hebrew {he[at:at + 3]}, English {en[at:at + 3]}")
    hebrew = re.search("[\u0590-\u05ff][^<]*", read("overview.en.html"))
    if hebrew:
        fail(f"Hebrew text in the English page: {hebrew.group(0).strip()}")


def build(page_file, md_file, lang, direction, heights):
    html = read(page_file)
    css = css_of(html, page_file)
    body = body_of(html).replace("<br>", "<br/>")
    parts = re.findall(r"<header>.*?</header>|<section.*?</section>", body, re.S)
    parts[-1] += "".join(re.findall(r"<footer>.*?</footer>", body, re.S))
    if re.sub(r"\s", "", "".join(parts)) != re.sub(r"\s", "", body):
        fail(f"{page_file}: some content is outside <header>, <section> and <footer>")
    names = re.findall(r"\]\((images/overview-[^)]+\.svg)\)", read(md_file))
    if len(names) != len(parts):
        fail(f"{md_file} shows {len(names)} pictures, but {page_file} has {len(parts)} parts")
    result = {}
    for name, part in zip(names, parts):
        short = name[len("images/overview-"):-len(".svg")]
        had = re.search(r'<svg [^>]*height="(\d+)"', read(name))
        height = heights.pop(short, None) or (had and int(had.group(1)))
        if not height:
            fail(f"{name} is new, give it a height: --height {short}=600")
        result[name] = picture(css, part, lang, direction, height)
    return result


def main():
    parser = argparse.ArgumentParser(description="Build the overview pictures.")
    parser.add_argument("--check", action="store_true", help="write nothing, only check")
    parser.add_argument("--height", action="append", default=[], metavar="NAME=PIXELS")
    args = parser.parse_args()
    heights = {}
    for item in args.height:
        if not re.fullmatch(r"[\w-]+=[1-9]\d*", item):
            fail(f"write it as NAME=PIXELS, not {item}")
        heights[item.split("=")[0]] = int(item.split("=")[1])

    if not os.path.isdir(ROOT):
        fail(f"no {ROOT}. Run it in a clone of the skill's repository, not in an installed copy")
    check_languages()
    pictures = {}
    for page in PAGES:
        pictures.update(build(*page, heights))
    if heights:
        fail("no such picture: " + ", ".join(heights))
    changed = [name for name, svg in pictures.items() if read(name) != svg]
    unused = sorted({"images/" + f for f in os.listdir(os.path.join(ROOT, "images"))
                     if f.startswith("overview-")} - set(pictures))
    if args.check and (changed or unused):
        fail("out of date: " + ", ".join(changed + unused))
    if not args.check:
        for name in changed:
            with open(os.path.join(ROOT, name), "w", encoding="utf-8") as f:
                f.write(pictures[name])
    print(f"overview: {len(pictures)} pictures {'are up to date' if args.check else 'built'}, same structure in both languages")
    if changed:
        print("Changed, look at each one for cut text or empty space:", *changed, sep="\n  ")
    if unused:
        print("Not used any more, delete:", *unused, sep="\n  ")


if __name__ == "__main__":
    main()
