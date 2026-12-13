#!/bin/zsh
# 스토어 그림에 쓸 원본 화면을 언어마다 찍는다 → docs/screenshots/raw/<언어>/
# 사용법: scripts/capture-screenshots.sh [언어 ...]   (없으면 ko en)
# 앱의 `-prop <이름>` 은 그 소품을 바로 열고, `-demo YES` 는 동작 중인 모습으로 띄운다.
set -e
cd "$(dirname "$0")/.."
SIM="${SIM:-iPhone 18 Pro Max}"
BUNDLE=com.leeo.manmulpouch
DD="${TMPDIR:-/tmp}/manmulpouch-shots"

xcodebuild -project ManmulPouch.xcodeproj -scheme ManmulPouch -quiet \
  -destination "platform=iOS Simulator,name=$SIM" -derivedDataPath "$DD" build
xcrun simctl boot "$SIM" 2>/dev/null || true
xcrun simctl bootstatus "$SIM" >/dev/null
xcrun simctl install "$SIM" "$DD/Build/Products/Debug-iphonesimulator/ManmulPouch.app"
xcrun simctl privacy "$SIM" grant microphone $BUNDLE
xcrun simctl status_bar "$SIM" override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3

shot() {  # 언어 파일이름 기다릴초 [앱 인자...]
  local lang=$1 name=$2 wait=$3; shift 3
  xcrun simctl terminate "$SIM" $BUNDLE 2>/dev/null || true
  xcrun simctl launch "$SIM" $BUNDLE -AppleLanguages "($lang)" -AppleLocale "$lang" "$@" >/dev/null
  sleep "$wait"
  xcrun simctl io "$SIM" screenshot "docs/screenshots/raw/$lang/$name.png" 2>/dev/null
  echo "── $lang $name"
}

langs=("$@"); (( $#langs )) || langs=(ko en)
for lang in $langs; do
  mkdir -p "docs/screenshots/raw/$lang"
  case $lang in
    ko) sign="여기예요!" ;;
    *)  sign="OVER HERE!" ;;
  esac
  shot $lang 01-home 3
  shot $lang 02-dice 8 -prop dice -demo YES
  shot $lang 03-sign 3 -prop sign -sign.text "$sign" -sign.scrolls NO -sign.color 0
  shot $lang 04-hourglass 3 -prop hourglass -demo YES
  shot $lang 05-counter 3 -prop counter -tally.count 128
  shot $lang 06-popper 1.4 -prop popper -demo YES
done
