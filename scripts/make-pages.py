#!/usr/bin/env python3
"""소개 · 지원 · 개인정보처리방침 페이지(docs/, GitHub Pages)를 언어마다 만든다.

글을 고치거나 언어를 더하면 T 를 고치고:  python3 scripts/make-pages.py
"""
import pathlib

BASE = "https://m1zz.github.io/ManmulPouch"
DOCS = pathlib.Path(__file__).resolve().parent.parent / "docs"
ROOT_LANG = "ko"
LANG_NAMES = {"ko": "한국어", "en": "English"}
PAGES = ("index", "support", "privacy")

CSS = """
  :root { color-scheme: dark; }
  body { font-family: -apple-system, BlinkMacSystemFont, "Apple SD Gothic Neo", "Segoe UI", Roboto, sans-serif;
    max-width: 720px; margin: 0 auto; padding: 40px 20px 80px; line-height: 1.7; color: #E9E0C9;
    background: radial-gradient(circle at 50% 0%, #1A3328 0%, #0F1E18 55%, #07100A 100%) fixed; overflow-wrap: anywhere; }
  h1 { font-size: 30px; margin: 12px 0 4px; }
  h2 { font-size: 19px; margin-top: 36px; color: #F9DF8A; }
  .tagline { color: #9BA08B; margin-top: 0; }
  a { color: #D2A039; }
  .card { background: #2B1B14; border: 1px dashed rgba(138,94,23,.7); border-radius: 14px; padding: 16px 20px; margin: 12px 0; }
  .card h3 { font-size: 16px; margin: 0 0 4px; } .card p { margin: 0; color: #cfc6ae; }
  ul { padding-left: 20px; } li { margin: 4px 0; }
  img.icon { width: 96px; height: 96px; border-radius: 22px; display: block; }
  nav { display: flex; gap: 14px; flex-wrap: wrap; font-size: 14px; margin-bottom: 20px; }
  nav a[aria-current] { font-weight: 700; text-decoration: none; color: #E9E0C9; }
  footer { margin-top: 56px; border-top: 1px solid rgba(233,224,201,.15); padding-top: 18px; color: #9BA08B; font-size: 14px; }
"""

MAIL = '<a href="mailto:leeo@kakao.com">leeo@kakao.com</a>'


def card(title, text):
    return f'<div class="card"><h3>{title}</h3><p>{text}</p></div>'


def items(rows):
    return "<ul>\n" + "\n".join(f"<li><b>{name}</b> {text}</li>" for name, text in rows) + "\n</ul>"


T = {
    "ko": {
        "name": "만물 주머니", "tag": "필요할 때 꺼내 쓰는 소품",
        "titles": {"index": "소개", "support": "지원", "privacy": "개인정보처리방침"},
        "index": "<p>동전, 주사위, 호루라기, 생일초. 필요한 순간에는 꼭 없는 물건들을 주머니 하나에 담았습니다.</p>"
                 "<h2>주머니에 든 것</h2>" + items([
                     ("황금 동전", "위로 튕기고 손바닥으로 덮어 잡습니다"),
                     ("주사위", "하나부터 여섯 개까지, 흔들어서 굴립니다"),
                     ("제비뽑기", "여럿 가운데 한 명만 빨간 제비를 뽑습니다"),
                     ("심판 세트", "호루라기와 옐로카드, 레드카드"),
                     ("계수기", "누를 때마다 하나씩 올라갑니다"),
                     ("모래시계", "1분, 3분, 5분, 10분"),
                     ("탁상 벨", "누르면 땡 하고 울립니다"),
                     ("전광판", "글자를 화면 가득 띄웁니다"),
                     ("생일초", "마이크에 후 불면 꺼집니다"),
                     ("폭죽", "줄을 당기면 색종이가 터집니다"),
                 ]) + "<p>iPhone에서 쓸 수 있습니다. 광고도, 계정도, 인터넷 연결도 필요 없습니다.</p>",
        "support": "<h2>자주 묻는 질문</h2>"
                   + card("소리가 나지 않아요", "아이폰이 무음 모드이면 소리가 나지 않습니다. 무음 모드를 풀고 음량을 올려 주세요.")
                   + card("촛불이 불어도 꺼지지 않아요", "설정 앱에서 만물 주머니의 마이크를 허용했는지 확인해 주세요. 허용하지 않아도 촛불을 옆으로 쓸면 꺼집니다.")
                   + card("동전을 어떻게 잡나요", "동전을 위로 튕긴 뒤 공중에 있을 때 손바닥으로 화면을 덮으면 잡힙니다. 잡지 않으면 바닥에 떨어져 멈춥니다.")
                   + card("전광판이 세로로 나와요", "크게 띄우면 글자가 가로로 길게 나옵니다. 아이폰을 옆으로 눕혀서 들어 주세요. 화면을 다시 누르면 닫힙니다.")
                   + card("동전과 주사위 결과는 공정한가요", "결과는 아이폰이 만드는 예측할 수 없는 난수로 정해지며, 애니메이션은 결과에 영향을 주지 않습니다.")
                   + f"<h2>문의</h2><p>궁금한 점이나 고쳤으면 하는 점은 {MAIL} 으로 보내 주세요.</p>",
        "privacy": '<p class="tagline">시행일: 2026년 12월 13일</p>'
                   "<h2>수집하는 정보</h2><p>만물 주머니는 개인정보를 수집하지 않습니다. 계정이 없고, 광고와 분석 도구가 없으며, 인터넷으로 아무것도 보내지 않습니다.</p>"
                   "<h2>마이크</h2><p>생일초를 입으로 불어 끄는 기능에서만 마이크를 씁니다. 소리의 크기만 그 순간 확인하며, 녹음하거나 저장하거나 밖으로 보내지 않습니다. 마이크를 허용하지 않아도 앱의 다른 기능은 그대로 쓸 수 있습니다.</p>"
                   "<h2>기기에 저장되는 것</h2><p>계수기 숫자, 전광판에 적은 글자, 동전과 카드를 쓴 횟수는 사용자의 기기 안에만 저장됩니다. 앱을 지우면 함께 지워집니다.</p>"
                   "<h2>어린이</h2><p>이 앱은 누구에게서도 개인정보를 수집하지 않습니다.</p>"
                   "<h2>바뀌는 경우</h2><p>이 방침이 바뀌면 이 페이지에 새 시행일과 함께 올립니다.</p>"
                   f"<h2>문의</h2><p>{MAIL}</p>",
    },
    "en": {
        "name": "Prop Pouch", "tag": "Props for when you need one",
        "titles": {"index": "About", "support": "Support", "privacy": "Privacy Policy"},
        "index": "<p>A coin, dice, a whistle, birthday candles. The little things you never have on you when you need them, all in one pouch.</p>"
                 "<h2>What's inside</h2>" + items([
                     ("Gold Coin", "Flick it up and catch it under your palm"),
                     ("Dice", "One to six of them, rolled with a shake"),
                     ("Draw Lots", "One red stick among up to eight"),
                     ("Referee Kit", "A whistle, a yellow card and a red card"),
                     ("Tally Counter", "One click, one more"),
                     ("Hourglass", "1, 3, 5 or 10 minutes"),
                     ("Desk Bell", "Press it and it rings"),
                     ("LED Sign", "Your words across the whole screen"),
                     ("Birthday Candles", "Blow on the microphone to put them out"),
                     ("Party Popper", "Pull the string for confetti"),
                 ]) + "<p>For iPhone. No ads, no account and no internet connection needed.</p>",
        "support": "<h2>Frequently asked questions</h2>"
                   + card("I can't hear anything", "Sounds are muted while your iPhone is in Silent mode. Turn Silent mode off and raise the volume.")
                   + card("The candles won't blow out", "Check that Prop Pouch is allowed to use the microphone in the Settings app. Without it, you can still swipe across the flames to put them out.")
                   + card("How do I catch the coin?", "Flick the coin up, then cover the screen with your palm while it is in the air. If you don't catch it, it lands on the table by itself.")
                   + card("The sign appears sideways", "The full-screen sign runs along the long side of the screen. Hold your iPhone sideways to show it, and tap the screen to close it.")
                   + card("Are the coin and dice fair?", "Results come from unpredictable random numbers generated by your iPhone. The animation never changes the outcome.")
                   + f"<h2>Contact</h2><p>Questions or suggestions are welcome at {MAIL}.</p>",
        "privacy": '<p class="tagline">Effective December 13, 2026</p>'
                   "<h2>What we collect</h2><p>Prop Pouch does not collect personal information. There is no account, no advertising and no analytics, and the app sends nothing over the internet.</p>"
                   "<h2>Microphone</h2><p>The microphone is used only so you can blow out the birthday candles. The app checks how loud the sound is at that moment. Nothing is recorded, stored or sent anywhere. Every other part of the app works without microphone access.</p>"
                   "<h2>What stays on your device</h2><p>The tally count, the text you type on the sign, and how many times you have used the coin and cards are stored only on your device. Deleting the app deletes them.</p>"
                   "<h2>Children</h2><p>The app does not collect personal information from anyone.</p>"
                   "<h2>Changes</h2><p>If this policy changes, the new version will be posted on this page with a new effective date.</p>"
                   f"<h2>Contact</h2><p>{MAIL}</p>",
    },
}


def url(lang, page):
    folder = "" if lang == ROOT_LANG else lang + "/"
    return f"{BASE}/{folder}{page}.html"


def current(flag):
    return ' aria-current="page"' if flag else ""


for lang, t in T.items():
    for page in PAGES:
        heading = t["name"] if page == "index" else t["titles"][page]
        title = t["name"] if page == "index" else t["name"] + " " + t["titles"][page]
        lead = t["tag"] if page == "index" else t["name"]
        icon = ("" if lang == ROOT_LANG else "../") + "icon.png"
        alternates = "\n".join(f'<link rel="alternate" hreflang="{other}" href="{url(other, page)}">' for other in T)
        lang_nav = "".join(f'<a href="{url(other, page)}" hreflang="{other}"{current(other == lang)}>{LANG_NAMES[other]}</a>'
                           for other in T)
        page_nav = "".join(f'<a href="{p}.html"{current(p == page)}>{t["titles"][p]}</a>' for p in PAGES)
        html = f"""<!DOCTYPE html>
<html lang="{lang}">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>{title}</title>
<link rel="canonical" href="{url(lang, page)}">
{alternates}
<link rel="alternate" hreflang="x-default" href="{url('en', page)}">
<style>{CSS}</style>
</head>
<body>
<nav aria-label="Language">{lang_nav}</nav>
<img class="icon" src="{icon}" alt="">
<h1>{heading}</h1>
<p class="tagline">{lead}</p>
<nav>{page_nav}</nav>
{t[page]}
<footer>© 2026 Leeo</footer>
</body>
</html>
"""
        folder = DOCS if lang == ROOT_LANG else DOCS / lang
        folder.mkdir(parents=True, exist_ok=True)
        (folder / f"{page}.html").write_text(html, encoding="utf-8")
        print(folder / f"{page}.html")
