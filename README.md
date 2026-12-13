# 만물 주머니 (ManmulPouch)

필요한 순간에는 꼭 없는 소품들을 한 곳에 모아 놓고 쓰는 iOS 앱.
모든 소품은 리얼한 애니메이션과 코드로 합성한 소리로 움직입니다.

## 담긴 물건

| 물건 | 쓸 때 | 인터랙션 |
|------|-------|----------|
| 황금 동전 | 운에 맡길 때 | 위로 플릭해서 튕기고, 공중에서 손바닥으로 화면을 덮어 잡고, 탭해서 손을 펴 확인. 못 잡으면 바닥에 통통 튀며 스스로 멈춤 |
| 주사위 | 숫자가 필요할 때 | 1~6개 선택, 굴리기 버튼 또는 기기 흔들기. 3D 물리로 구르고 합계 표시 |
| 제비뽑기 | 한 명을 정할 때 | 2~8명, 돌아가며 제비를 탭해 뽑기. 하나만 빨간 제비 |
| 심판 세트 | 판정이 필요할 때 | 호루라기를 길게 눌러 불기(합성음 + 연속 햅틱), 옐로/레드 카드를 위로 스와이프해 꺼내기 |
| 계수기 | 하나씩 셀 때 | 어디든 누르면 +1, 하나 빼기, 0으로 |
| 모래시계 | 시간을 잴 때 | 1·3·5·10분, 탭해서 시작/멈춤, 뒤집기로 다시 시작 |
| 탁상 벨 | 누군가를 부를 때 | 누르면 땡 |
| 전광판 | 멀리서 알릴 때 | 글자·색·흐름을 고르고 화면 가득(가로) 띄우기 |
| 생일초 | 축하가 필요할 때 | 초를 탭해서 점화(성냥 긋는 합성음), 마이크에 후— 불면 실제로 꺼짐. 촛농이 서서히 녹아 초가 짧아지고, 끄면 연기가 피어오름 |
| 폭죽 | 축하할 때 | 줄을 아래로 당기면 색종이가 터짐 |

## 실행 방법

1. Xcode 16 이상에서 `ManmulPouch.xcodeproj` 열기
2. 타깃 → Signing & Capabilities에서 본인 Team 선택
3. 필요하면 Bundle Identifier(`com.leeo.manmulpouch`) 변경
4. 실기기에서 실행 권장 — 햅틱과 흔들기 감지는 시뮬레이터에서 제한적
   (시뮬레이터 흔들기: Device > Shake)

iOS 17.0+, 외부 의존성 없음, 소리 에셋 없음(사운드는 전부 코드 합성). 한국어 · 영어.
생일초의 '불어서 끄기'는 마이크 권한이 필요합니다(거부해도 스와이프로 끌 수 있음).

## 구조

```
ManmulPouch/
├── ManmulPouchApp.swift        # 엔트리 + 소품 목록(Prop) + 홈(주머니) 화면
├── Localizable.xcstrings       # 영어 번역 (scripts/make-strings.py 가 만든다)
├── Support/
│   ├── Theme.swift             # 팔레트, 공용 머리글·버튼, FateRandom, 햅틱, 흔들기 감지
│   └── SoundEngine.swift       # AVAudioSourceNode 가산 신디사이저
├── Coin/  Dice/  Lots/         # 정할 때
├── Referee/  Counter/  Hourglass/   # 진행할 때
├── Bell/  Signboard/           # 알릴 때
└── Candle/  Popper/            # 축하할 때
scripts/
├── make-strings.py             # 소스의 한국어 글자 → Localizable.xcstrings (영어 빠지면 실패)
├── make-pages.py               # docs/ 의 소개 · 지원 · 개인정보처리방침 페이지
├── capture-screenshots.sh      # 스토어 그림용 원본 화면 찍기
├── make-store-art.py           # 스크린샷 · 헤더 · 검색 결과 그림 합성
└── predeploy.sh                # 배포 전 게이트 (번역 확인 + 빌드)
```

## 설계 노트

**완벽한 랜덤** — 모든 결과는 `FateRandom`(`SystemRandomNumberGenerator`,
Apple 플랫폼에서 암호학적으로 안전한 `arc4random_buf` 기반)으로 결정됩니다.
동전은 잡는 순간/착지 순간에 결과가 확정되고, 회전은 그 결과 면으로
수렴하도록 역산합니다(`targetRotation`). 애니메이션은 결과에 영향을 주지 않습니다.

**사운드** — 오디오 파일 없이 `SoundEngine`이 사인파 + 화이트노이즈로
동전 울림, 호루라기(38Hz 트레몰로 = 콩알 구르는 소리), 카드 휙,
주사위 딸깍, 성냥 긋기, 촛불 끄는 입김을 실시간 합성합니다. 렌더 스레드에서는 xorshift 노이즈만
사용해 할당이 없습니다.

**새 물건 추가** — 새 폴더에 화면을 만들고 `ManmulPouchApp.swift` 의 `Prop` 에
case 하나(제목 · 한 줄 설명 · 아이콘 · 화면)를 더하면 홈에 나타납니다. 프로젝트가
FileSystemSynchronizedRootGroup 방식이라 파일을 폴더에 넣기만 하면
Xcode가 자동으로 타깃에 포함합니다. 화면 글자를 더했으면
`scripts/make-strings.py` 에 영어를 적고 실행합니다.

**스토어 그림** — `-prop <이름>` 실행 인자는 그 소품을 바로 열고, `-demo YES` 는
동작 중인 모습으로 띄웁니다. `scripts/capture-screenshots.sh` 가 이것으로 원본을 찍습니다.
