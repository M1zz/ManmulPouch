#!/usr/bin/env python3
"""Rebuild ManmulPouch/Localizable.xcstrings from the Korean literals in the source.

Korean is the source language; every literal must have an English line below.
Run after adding or changing any on-screen text:  python3 scripts/make-strings.py
"""
import glob, json, re, sys, os

ROOT = os.path.join(os.path.dirname(__file__), "..", "ManmulPouch")

EN = {
    # Home
    "만물 주머니": "Prop Pouch",
    "필요할 때 꺼내 쓰는 소품": "Props for when you need one",
    "동전과 주사위, 제비는 누구도 미리 알 수 없게 정해집니다": "No one can predict how the coin, dice or lots will land",
    "황금 동전": "Gold Coin", "앞 아니면 뒤": "Heads or tails",
    "주사위": "Dice", "하나부터 여섯 개": "Roll one to six",
    "제비뽑기": "Draw Lots", "한 명만 당첨": "One short straw",
    "심판 세트": "Referee Kit", "호루라기와 카드": "Whistle and cards",
    "계수기": "Tally Counter", "눌러서 세기": "Click to count",
    "모래시계": "Hourglass", "뒤집어서 시간 재기": "Flip to time it",
    "탁상 벨": "Desk Bell", "눌러서 부르기": "Ring for attention",
    "전광판": "LED Sign", "멀리서도 보이는 글자": "Words seen from afar",
    "생일초": "Birthday Candles", "불어서 끄는 촛불": "Blow them out",
    "폭죽": "Party Popper", "당겨서 터뜨리기": "Pull to pop",
    "개발자 응원하기": "Tip the Developer", "응원 고맙습니다": "Thank you for the tip",
    # Feedback & support
    "의견과 지원": "Feedback & Support", "닫기": "Close",
    "주사위 지난 결과 보기": "Earlier dice rolls",
    "주사위를 여러 번 굴릴 때 앞서 나온 합계 다섯 개를 함께 보여 줍니다.": "See your last five totals while you keep rolling.",
    "지난 결과": "Earlier",
    # Siri & Shortcuts
    "동전 던지기": "Flip a Coin", "동전을 던져 앞뒤를 알려 줍니다.": "Flips a coin and tells you heads or tails.",
    "앞면이 나왔어요.": "It's heads.", "뒷면이 나왔어요.": "It's tails.",
    "주사위 굴리기": "Roll a Die", "주사위 하나를 굴려 나온 눈을 알려 줍니다.": "Rolls one die and tells you the number.",
    "나온 눈: %lld": "You rolled: %lld",
    # Coin
    "운에 맡기고 싶을 때": "When you leave it to luck",
    "동전을 위로 튕기세요": "Flick the coin up",
    "손바닥으로 화면을 덮어 잡으세요": "Cover the screen with your palm to catch it",
    "다시 튕기세요": "Flick again",
    "앞": "Heads", "뒤": "Tails",
    "손 안에 있다": "It's in your hand",
    "탭해서 손을 펴세요": "Tap to open your hand",
    "손 안에서 확인": "Caught in hand",
    "바닥에 떨어졌다": "Landed on the table",
    # Referee
    "판정이 필요할 때": "When someone has to make the call",
    "카드를 위로 밀어 꺼내세요": "Swipe a card up to show it",
    "삑 ———": "Tweet ———",
    "길게 눌러 부세요": "Press and hold to blow",
    "경고": "Booked", "퇴장": "Sent off",
    "탭해서 집어넣기": "Tap to put it away",
    # Dice
    "숫자가 필요할 때": "When you need a number",
    "기기를 흔들거나 판을 탭해도 굴러갑니다": "Shake the phone or tap the tray to roll",
    "합계": "Total", "눈": "Pips",
    "구르는 중…": "Rolling…", "굴리기": "Roll",
    # Candle
    "축하가 필요할 때": "When there's something to celebrate",
    "후 ———": "Whoosh ———",
    "소원이 이루어지길": "May your wish come true",
    "마이크를 향해 후— 불어보세요": "Blow toward the microphone",
    "촛불을 옆으로 쓸면 꺼집니다": "Swipe across the flames to put them out",
    "초를 탭해서 불을 붙이세요": "Tap a candle to light it",
    "성냥으로 모두 켜기": "Light them all",
    # Counter
    "하나씩 셀 때": "When you're counting heads",
    "어디든 누르면 하나 올라갑니다": "Press anywhere to add one",
    "하나 빼기": "Take one off", "0으로": "Reset",
    "숫자를 0으로 되돌릴까요?": "Set the count back to zero?",
    "0으로 되돌리기": "Reset to zero",
    # Hourglass
    "시간을 잴 때": "When you need to keep time",
    "분": "minutes",
    "시간이 다 됐습니다": "Time's up",
    "누르면 잠시 멈춥니다": "Tap to pause",
    "모래시계를 누르면 시작합니다": "Tap the hourglass to start",
    "뒤집기": "Flip",
    # Bell
    "누군가를 부를 때": "When you need someone's attention",
    "벨을 누르면 땡 하고 울립니다": "Press the bell to ring it",
    # Sign
    "멀리서 알릴 때": "When they need to see it from afar",
    "여기예요": "Over here",
    "보여 줄 글자": "Your message",
    "색 %lld": "Color %lld",
    "움직임": "Motion",
    "흐르는 글자": "Scrolling", "멈춘 글자": "Still",
    "화면을 가로로 가득 채웁니다 · 다시 누르면 닫힙니다": "Fills the screen sideways · Tap again to close",
    "크게 띄우기": "Show full screen",
    # Popper
    "축하할 때": "When it's time to cheer",
    "줄을 아래로 당기면 터집니다": "Pull the string down to pop",
    "폭죽 터뜨리기": "Pop the party popper",
    # Lots
    "한 명을 정할 때": "When one person has to be picked",
    "명": "people",
    "당첨": "Picked", "꽝": "Safe",
    "빨간 제비가 나왔습니다": "The red one is out",
    "돌아가며 제비를 하나씩 뽑으세요": "Take turns pulling one stick each",
    "다시 섞기": "Shuffle again",
    "제비 %lld": "Stick %lld",
}

found = set()
for path in glob.glob(os.path.join(ROOT, "**", "*.swift"), recursive=True):
    for line in open(path, encoding="utf-8"):
        code = line.split("//")[0]
        for literal in re.findall(r'"((?:[^"\\]|\\.)*)"', code):
            if re.search(r"[가-힣]", literal):
                found.add(re.sub(r"\\\([^)]*\)+", "%lld", literal))

missing, stale = sorted(found - EN.keys()), sorted(EN.keys() - found)
if missing or stale:
    sys.exit(f"번역 없음: {missing}\n소스에 없음: {stale}")

catalog = {"sourceLanguage": "ko", "version": "1.0", "strings": {
    # 한국어도 값을 적는다. 비워 두면 빌드에 한국어 표가 생기지 않아, 한국어 기기에서 영어로 뜬다.
    key: {"localizations": {lang: {"stringUnit": {"state": "translated", "value": text}}
                            for lang, text in (("en", EN[key]), ("ko", key))}}
    for key in sorted(found)}}
with open(os.path.join(ROOT, "Localizable.xcstrings"), "w", encoding="utf-8") as out:
    json.dump(catalog, out, ensure_ascii=False, indent=2, sort_keys=True)
    out.write("\n")
print(f"Localizable.xcstrings: {len(found)}개")
