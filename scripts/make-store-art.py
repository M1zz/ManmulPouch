#!/usr/bin/env python3
"""스토어 그림을 만든다: HTML → 헤드리스 Chrome.

  docs/screenshots/marketing/<언어>/NN-….png    1242x2688  스크린샷 6장
  docs/screenshots/creative/<언어>/header.png   3840x1646  제품 페이지 맨 위
  docs/screenshots/creative/<언어>/search.png   3840x2560  검색 결과

사용법: scripts/capture-screenshots.sh 로 원본을 찍은 뒤
        python3 scripts/make-store-art.py [언어 ...]     (없으면 전부)

⚠️ 헤더 · 검색 결과의 글은 안전 영역 안에만 둔다(Apple PSD 템플릿에서 잰 값, 밖은 기기에 따라 잘린다).
⚠️ 가격 · 할인 · 주소 · 수상 · 다른 플랫폼 이름은 넣지 않는다(Apple 가이드).
⚠️ 문구는 언어마다 따로 쓴다. 번역기에 돌리지 않는다.
"""
import pathlib, subprocess, sys, tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
SHOTS = ROOT / "docs" / "screenshots"
ICON = ROOT / "docs" / "icon.png"
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

# (원본 캡처, 배치, 헤드라인, 보조 문장). 1장은 검색 결과 그림과 같은 이야기다.
SLIDES = {
    "ko": [
        ("01-home", "top", "소품 열 가지를<br>주머니 하나에", "필요할 때 꺼내 쓰세요"),
        ("02-dice", "bottom", "공정하게<br>정해야 할 때", "동전, 주사위, 제비뽑기"),
        ("03-sign", "top", "멀리서도 보이는<br>전광판", "적은 글자를 화면 가득"),
        ("04-hourglass", "bottom", "뒤집으면 시작되는<br>모래시계", "1분부터 10분까지"),
        ("05-counter", "top", "누를 때마다<br>하나씩", "보지 않고도 세는 계수기"),
        ("06-popper", "bottom", "축하할 일이<br>생겼다면", "폭죽과 생일초"),
    ],
    "en": [
        ("01-home", "top", "Ten props,<br>one pouch", "Right there when you need one"),
        ("02-dice", "bottom", "Settle it<br>fair and square", "A coin, dice and lots"),
        ("03-sign", "top", "A sign they can<br>read from afar", "Your words across the whole screen"),
        ("04-hourglass", "bottom", "Flip it<br>and time starts", "An hourglass for 1 to 10 minutes"),
        ("05-counter", "top", "One click,<br>one more", "A tally counter you can use without looking"),
        ("06-popper", "bottom", "Something<br>to celebrate?", "A party popper and birthday candles"),
    ],
}

# 검색 결과: 눈썹글(그 나라 검색어) · 헤드라인 · 보조 문장
SEARCH = {
    "ko": ("동전 던지기 · 주사위", "소품 열 가지를<br>주머니 하나에", "호루라기, 전광판, 생일초까지"),
    "en": ("Coin flip & dice", "Ten props,<br>one pouch", "Whistle, LED sign, candles and more"),
}

# 헤더: 한 가지 약속만
HEADER = {
    "ko": ("만물 주머니", "필요할 땐 꼭 없는 소품,<br>주머니 하나에"),
    "en": ("Prop Pouch", "The props you never<br>have on you"),
}

# (가로, 세로, 안전 영역 left, top, right, bottom)
SPEC = {
    "header": (3840, 1646, (1097, 493, 2743, 1154)),
    "search": (3840, 2560, (836, 765, 3004, 1795)),
}

# 앱 화면과 같은 색: 펠트 초록 바탕, 금색, 뼈색 글자
BASE_CSS = """
* { margin:0; padding:0; box-sizing:border-box; }
html,body { width:%(W)dpx; height:%(H)dpx; overflow:hidden; }
body { position:relative; background:radial-gradient(circle at 50%% 24%%, #24503C 0%%, #0F1E18 58%%, #07100A 100%%);
  font-family:-apple-system, "SF Pro Display", "Apple SD Gothic Neo", sans-serif; }
.text { position:absolute; display:flex; flex-direction:column; justify-content:center; }
.eyebrow { font-weight:700; color:#D2A039; letter-spacing:0.02em; line-height:1.15; }
.headline { font-weight:800; color:#E9E0C9; letter-spacing:-0.02em; line-height:1.16; }
.sub { font-weight:500; color:#9BA08B; letter-spacing:-0.01em; line-height:1.35; }
:lang(ko) .headline, :lang(ko) .sub, :lang(ko) .eyebrow { word-break:keep-all; }
.phone { position:absolute; background:#0b0b0c; border:5px solid #8A5E17; overflow:hidden;
  box-shadow:0 50px 130px rgba(0,0,0,.6); }
.phone img { width:100%%; display:block; }
.icon { position:absolute; box-shadow:0 30px 80px rgba(0,0,0,.55); }
"""

# 글이 상자를 넘거나, 적어 둔 줄(<br>)보다 더 쪼개지면 맞을 때까지 줄인다.
# 끝까지 안 맞으면 표시만 하고 그림은 만들지 않는다 - 잘린 글이 스토어에 올라가는 것보다 낫다.
FIT_JS = """
<script>
function lines(el) {
  return Math.round(el.getBoundingClientRect().height / parseFloat(getComputedStyle(el).lineHeight));
}
function over(box, el, want) {
  return box.scrollHeight > box.clientHeight + 1 || box.scrollWidth > box.clientWidth + 1 || lines(el) > want;
}
document.fonts.ready.then(() => {
  const box = document.querySelector('.text');
  for (const el of box.querySelectorAll('[data-max]')) {
    const want = el.querySelectorAll('br').length + 1;
    let size = +el.dataset.max;
    el.style.fontSize = size + 'px';
    while (size > +el.dataset.min && over(box, el, want)) { size -= 4; el.style.fontSize = size + 'px'; }
    if (over(box, el, want)) document.body.dataset.overflow = '1';
  }
  document.body.dataset.done = '1';
});
</script>
"""


def raw(lang, name):
    return (SHOTS / "raw" / lang / f"{name}.png").as_uri()


def phone(img, left, top, width, rotate=0):
    radius = int(width * 0.135)
    return (f'<div class="phone" style="left:{left}px;top:{top}px;width:{width}px;border-radius:{radius}px;'
            f'transform:rotate({rotate}deg)"><img src="{img}"></div>')


def slide_html(lang, name, layout, headline, sub):
    W, H = 1242, 2688
    text = (f'<div class="headline" data-max="124" data-min="76">{headline}</div>'
            f'<div class="sub" data-max="54" data-min="38" style="margin-top:36px">{sub}</div>')
    if layout == "top":      # 글 위, 폰이 아래로 넘친다
        return (f'<div class="text" style="left:90px;top:170px;width:{W - 180}px;height:520px;'
                f'align-items:center;text-align:center">{text}</div>'
                + phone(raw(lang, name), 151, 800, 940))
    # 폰이 위에서 내려오고, 글이 아래
    return (phone(raw(lang, name), 151, -230, 940)
            + f'<div class="text" style="left:90px;top:1990px;width:{W - 180}px;height:520px;'
              f'align-items:center;text-align:center">{text}</div>')


def search_html(lang):
    W, H, (l, t, r, b) = SPEC["search"]
    eyebrow, headline, sub = SEARCH[lang]
    sw, sh = r - l, b - t
    col = int(sw * 0.58)
    return (phone(raw(lang, "01-home"), l + col + int(sw * 0.05), t - 420, 1000)
            + f'<div class="text" style="left:{l}px;top:{t}px;width:{col}px;height:{sh}px">'
              f'<div class="eyebrow" style="font-size:92px">{eyebrow}</div>'
              f'<div class="headline" data-max="236" data-min="130" style="margin-top:36px">{headline}</div>'
              f'<div class="sub" data-max="84" data-min="56" style="margin-top:52px">{sub}</div></div>')


def header_html(lang):
    W, H, (l, t, r, b) = SPEC["header"]
    eyebrow, headline = HEADER[lang]
    # 양옆 기기와 아이콘은 안전 영역 밖의 장식이다. 아이폰에서는 잘려도 된다.
    return (phone(raw(lang, "02-dice"), 250, 300, 620, -8)
            + phone(raw(lang, "06-popper"), 2970, 300, 620, 8)
            + f'<div class="text" style="left:{l}px;top:{t}px;width:{r - l}px;height:{b - t}px;'
              f'align-items:center;text-align:center">'
              f'<div class="eyebrow" style="font-size:74px">{eyebrow}</div>'
              f'<div class="headline" data-max="190" data-min="100" style="margin-top:26px">{headline}</div></div>'
            + f'<img class="icon" src="{ICON.as_uri()}" style="left:{W // 2 - 110}px;top:170px;width:220px;'
              f'border-radius:50px">')


def render(lang, W, H, body, out_png):
    page = (f'<!doctype html><html lang="{lang}"><head><meta charset="utf-8"><style>'
            f'{BASE_CSS % {"W": W, "H": H}}</style></head><body>{body}{FIT_JS}</body></html>')
    html_path = pathlib.Path(tempfile.gettempdir()) / f"manmulpouch-art-{lang}-{out_png.stem}.html"
    html_path.write_text(page, encoding="utf-8")
    common = [CHROME, "--headless=new", f"--window-size={W},{H}", "--force-device-scale-factor=1",
              "--disable-gpu", "--virtual-time-budget=3000", "--allow-file-access-from-files"]
    dom = subprocess.run(common + ["--dump-dom", html_path.as_uri()],
                         capture_output=True, text=True, timeout=90).stdout
    if 'data-done="1"' not in dom:
        raise SystemExit(f"글 맞추기가 끝나지 않았다: {out_png}")
    if 'data-overflow="1"' in dom:
        raise SystemExit(f"글이 자리를 넘는다: {out_png} - 문구를 줄일 것")
    out_png.parent.mkdir(parents=True, exist_ok=True)
    for _ in range(3):  # Chrome 은 가끔 아무것도 안 그리고 끝난다
        try:
            done = subprocess.run(common + [f"--screenshot={out_png}", "--hide-scrollbars", html_path.as_uri()],
                                  capture_output=True, timeout=90)
        except subprocess.TimeoutExpired:
            continue
        if done.returncode == 0 and out_png.exists():
            break
    else:
        raise SystemExit(f"Chrome 이 그리지 못했다: {out_png}")
    print(f"── {out_png.relative_to(ROOT)}")


if __name__ == "__main__":
    for lang in sys.argv[1:] or list(SLIDES):
        for name, layout, headline, sub in SLIDES[lang]:
            render(lang, 1242, 2688, slide_html(lang, name, layout, headline, sub),
                   SHOTS / "marketing" / lang / f"{name}.png")
        for kind, make in (("header", header_html), ("search", search_html)):
            W, H, _ = SPEC[kind]
            render(lang, W, H, make(lang), SHOTS / "creative" / lang / f"{kind}.png")
