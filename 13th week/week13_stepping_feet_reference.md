# 13주차 선택 과제 참고자료 ① — Stepping feet motion illusion

- 과제 원문: <https://michaelbach.de/ot/mot-feetLin/index.html>
- 원본 소스: <https://michaelbach.de/ot/mot-feetLin/capp/OTView.j> (2026-12-20 다시 받아 확인)
- 보조 소스: 같은 사이트 공용 프레임워크 `MBIllus02.j` (색 대비 변환 `contrast2Hi`/`contrast2Lo`, `strokeXAtX` 등)
- 요약: 검은 회색·흰 회색 세로 격자(grating) 위에서 **노란 발(위)과 파란 발(아래)** 이 같은 속도로 함께 오른쪽으로 이동한다. 눈으로는 두 발이 번갈아 내딛는 것(Stepping feet)처럼 보이지만, 실제 이동은 항상 동시에 일어난다.

> 이 문서는 수치·원리 정리와 PTB3 대응 매핑 안내만 담는다. 정답 실행 코드는 넣지 않는다.

---

## 1. OTView.j 기본값

`- (void) reset`에서 설정하는 초기값이다.

| 변수 | 초기값 | 의미 |
|---|---|---|
| `feetPos` | `0` | 두 발 왼쪽 모서리의 x 위치(화면 픽셀) |
| `feetWidth` | `2 * 3 * 5` = `30` | 모양 팝업에서 다시 설정됨(아래 표) |
| `feetHeight` | `24` | 발의 높이(px) |
| `polarity` | `1` | 이동 방향(+1: 오른쪽, −1: 왼쪽) |
| `contrastHi` | `YES` | 격자 고대비 토글(체크박스) |
| `autoShapeSwitch` | `YES` | 5초마다 Step/Wiggle 자동 전환 |
| `selector` | `0` | 색 조합(0: 파랑–노랑, 1: 빨강–초록, 2: 흑백) |
| `selectorShape` | `0` | 모양(0: Step/직사각형, 1: Wiggle) |
| `move` | `YES` | 이동 여부 |
| `running` | `YES` | 애니메이션 실행 여부 |

### 1-1. 모양(`selectorShapeDidChange`) — Step vs Wiggle

| 항목 | `0` Step (직사각형, 기본값) | `1` Wiggle (평행사변형) |
|---|---|---|
| `feetWidth` | `2 * 3 * 5 * 2` = `60` | `2 * 3 * 5` = `30` |
| `barsPerFoot` | `8` | `4` |
| `speed` | `2` | `1.5` |
| 막대 하나의 폭 `feetWidth / barsPerFoot` | `60 / 8` = **7.5 px** | `30 / 4` = **7.5 px** |
| 실제 이동 속도 (`speed * 10` px/s) | **20 px/s** | **15 px/s** |

두 모양 모두 막대 폭이 7.5 px로 같고, 발 폭이 막대 개수에 맞춰 바뀐다. (Wiggle은 Akiyoshi Kitaoka가 덧붙인 변형이다.)

> 참고: 홈페이지 본문에는 “bars/foot 스테퍼의 기본값은 4”라고 적혀 있지만, 소스의 `selectorShapeDidChange`는 Step에서 8, Wiggle에서 4를 넣는다. 수치는 소스 쪽이 실제 동작값이다.

### 1-2. 색 조합(`selectorDidChange`)

| `selector` | 조합 | `lightnessFootLight` | `lightnessFootDark` | `contrastHiValue` |
|---|---|---|---|---|
| `0` (기본값) | 파랑–노랑 | `97` | `65` | `0.9` |
| `1` | 빨강–초록 | `95` | `30` | `0.65` |
| `2` | 흑백 | `97` | `65` | `0.9` |

---

## 2. 색상 계산 (0~1 범위)

### 2-1. 격자 막대 색

```
gratingContrast = contrastHi ? contrastHiValue : 0.1
colorBarLight   = contrast2Hi(gratingContrast) = 0.5 * (1 + gratingContrast)
colorBarDark    = contrast2Lo(gratingContrast) = 0.5 * (1 - gratingContrast)
```

| 조건 | `gratingContrast` | 밝은 막대 `colorBarLight` | 어두운 막대 `colorBarDark` |
|---|---|---|---|
| 고대비 ON, 파랑–노랑/흑백 (`0.9`) | 0.9 | **0.95** | **0.05** |
| 고대비 ON, 빨강–초록 (`0.65`) | 0.65 | **0.825** | **0.175** |
| 고대비 OFF (`0.1`) | 0.1 | **0.55** | **0.45** |

### 2-2. 발 색

`drawRect:` 안에서 `selector`로 분기한다.

| `selector` | 밝은 발 `colorFootLight` (RGB) | 어두운 발 `colorFootDark` (RGB) |
|---|---|---|
| `0` 파랑–노랑 (기본값) | **`(0.97, 0.97, 0)`** (= `lightnessFootLight/100`, `lightnessFootLight/100`, 0) — 노랑 | **`(0, 0, 0.65)`** (= 0, 0, `lightnessFootDark/100`) — 파랑 |
| `1` 빨강–초록 | `(0, 0.95, 0)` — 초록 | `(0.30, 0, 0)` — 어두운 빨강 |
| `2` 흑백 | `colorBarLight` | `colorBarDark` |

### 2-3. PTB3 0~255 색 체계로 옮길 때 (참고 환산)

`PsychDefaultSetup(1)`은 키보드 이름만 통일하고 색은 0~255 체계를 유지한다. 위 0~1 값을 255배 해서 반올림하면 된다.

| 값 | ×255 | 값 | ×255 |
|---|---|---|---|
| 0.97 | 247.4 → 247 | 0.65 | 165.8 → 166 |
| 0.95 | 242.3 → 242 | 0.30 | 76.5 → 77 |
| 0.90 | 229.5 → 230 | 0.05 | 12.8 → 13 |
| 0.825 | 210.4 → 210 | 0.175 | 44.6 → 45 |
| 0.55 | 140.3 → 140 | 0.45 | 114.8 → 115 |
| 0.5 (배경 회색, 기본 창 배경) | 127.5 | | |

---

## 3. 격자(grating) 그리기

```
barWidth = feetWidth / barsPerFoot          // 7.5 px (Step·Wiggle 동일)
x = 0; phase = NO;
while x < contentWidth:
    phase = !phase
    if phase: colorBarDark   else: colorBarLight
    FillRect(x, 0, barWidth, contentHeight)
    x += barWidth
```

- 막대는 화면 왼쪽 끝(`x = 0`)에서 시작해 **어두운 막대가 먼저** 나오고, 이후 밝음·어두움을 번갈아 전체 높이로 그린다.
- `barsPerFoot`가 짝수(8, 4)라서 발 하나의 폭이 정수 개의 (어두운 막대 + 밝은 막대) 쌍을 덮는다. 홀수(예: 5)로 두면 발이 번갈아 내딛는 대신 길어졌다 짧아지는 벌레(worm)처럼 보인다.

---

## 4. 발 그리기

좌표는 Cocoa(원점 왼쪽 아래, y가 위로 증가) 기준이다. 화면 폭을 `contentWidth`, 높이를 `contentHeight`라 하자.

### 4-1. Step (`selectorShape === 0`) — 직사각형 두 개

| 발 | 원본 사각형 `CGRectMake(x, y, w, h)` | 위치 설명 |
|---|---|---|
| 어두운 발 (파랑) | `(feetPos, contentHeight - 80 - feetHeight, feetWidth, feetHeight)` | 위쪽, 위 가장자리에서 80 px 띄움 |
| 밝은 발 (노랑) | `(feetPos, 80, feetWidth, feetHeight)` | 아래쪽, 아래 가장자리에서 80 px 띄움 |

- 두 사각형의 x는 항상 같은 `feetPos`, 폭 `feetWidth = 60`, 높이 `feetHeight = 24`.
- 위·아래 사이 간격은 `contentHeight - 2*80 - 2*24`.

### 4-2. Wiggle (`selectorShape === 1`) — 평행사변형 두 개

먼저 지역 상수를 계산한다.

```
h      = 5 * feetHeight     = 5 * 24  = 120   (평행사변형의 수직 높이)
deltaV = 26                                   (화면 가장자리에서 띄우는 거리)
deltaH = feetWidth / 3      = 30 / 3  = 10    (위·아래 변의 수평 어긋남)
w      = feetWidth / 2      = 30 / 2  = 15    (변의 가로 폭)
```

**어두운 발(위쪽)** 경로 — `_feetPos`를 `p`로 줄여 쓰면:

```
(p,          contentHeight - deltaV)          = (p,      H - 26)
(p + w,      contentHeight - deltaV)          = (p + 15, H - 26)
(p + w + deltaH, contentHeight - deltaV - h)  = (p + 25, H - 146)
(p + deltaH, contentHeight - deltaV - h)      = (p + 10, H - 146)
```

**밝은 발(아래쪽)** 경로:

```
(p,          deltaV + h)   = (p,      146)
(p + w,      deltaV + h)   = (p + 15, 146)
(p + w + deltaH, deltaV)   = (p + 25, 26)
(p + deltaH, deltaV)       = (p + 10, 26)
```

- 두 도형 모두 닫힌 4점 평행사변형이다. 수직 높이 120 px 동안 수평으로 10 px 기울어진 모양(`deltaH / h = 10/120 = 1/12`).
- 위쪽 어두운 발은 화면 맨 위에서 26~146 px, 아래쪽 밝은 발은 화면 맨 아래에서 26~146 px 범위에 그려진다.
- PTB3(원점 왼쪽 위, y 아래로 증가)에서는 `y_PTB = contentHeight - y_Cocoa`로 뒤집으면 된다. 어두운 발은 `(p, 26) → (p+15, 26) → (p+25, 146) → (p+10, 146)`, 밝은 발은 `(p, H-146) → (p+15, H-146) → (p+25, H-26) → (p+10, H-26)`이 된다.

---

## 5. 이동(모션)과 방향 반전

매 프레임 `drawRect:` 안에서 발을 그리기 직전에 실행한다.

```
if move:
    feetPos += polarity * speed * animationTimeDelta_s * 10
    if feetPos <= 0:               polarity =  1
    if feetPos + feetWidth > contentWidth: polarity = -1
```

- `animationTimeDelta_s`는 이전 프레임과의 경과 시간(초), `animationTimeStamp_ms`는 브라우저 `requestAnimationFrame`의 타임스탬프(ms)에서 나온다.
- Step: `speed = 2` → 초당 `2 * 10 = 20` px. Wiggle: `speed = 1.5` → 초당 `15` px.
- 왼쪽 벽(`feetPos <= 0`)에 닿으면 오른쪽으로, 오른쪽 벽(`feetPos + feetWidth > contentWidth`)에 닿으면 왼쪽으로 `polarity`가 뒤집힌다.
- **두 발은 언제나 같은 `feetPos`를 쓴다** → 물리적 이동은 완전히 동일하다. 번갈아 내딛는 것처럼 보이는 것은 착시다.

---

## 6. 자동 모양 전환(`autoShapeSwitch`)

```
if autoShapeSwitch:
    if animationTimeStamp_s > autoShapeSwitchTime + 5:
        autoShapeSwitchTime = animationTimeStamp_s
        selectorShape = |1 - selectorShape|      // 0 ↔ 1
        selectorShapeDidChange()                 // feetWidth·barsPerFoot·speed 재설정
```

- 기본값은 5초마다 Step ↔ Wiggle 자동 전환.
- 홈페이지에서 아무 컨트롤이나 조작하면 `any_action`이 `autoShapeSwitch`를 `NO`로 꺼서 자동 전환이 멈춘다.

---

## 7. 컨트롤(토글) 목록

`OTView.j`에는 `keyDown` 오버라이드가 없다. 조작은 모두 `AppController.j`의 GUI 버튼·체크박스·슬라이더·팝업으로 한다.

| 컨트롤 | 하는 일 |
|---|---|
| `Hi contrast` 체크박스 | 격자 대비를 `contrastHiValue`(0.9 또는 0.65) ↔ `0.1`로 토글 (`contrastHi`) |
| `Color` 체크박스 (홈페이지) | 격자 색을 끄고 발과 격자 명도를 맞춰 보이는 화면(Level-1 설명용) |
| 모양 팝업 `Step` / `Wiggle` | `selectorShape`를 0/1로 바꾸고 크기·막대 수·속도 재설정 |
| `bars/foot` 스테퍼 | 발 하나당 막대 개수(짝수면 번갈아 내딛는 착시, 홀수면 벌레처럼 보임) |
| 위·아래 명도 슬라이더 | 각 발의 명도(`lightnessFootLight`, `lightnessFootDark`) 조절 (2010년 추가) |
| 색 조합 팝업 | `selector` 0(파랑–노랑) / 1(빨강–초록) / 2(흑백) |
| Run/Stop, Reset 등 버튼 | 실행·정지·초기화 |

---

## 8. 착시 원리 (사이트 본문 정리)

- 최초 시연: Stuart Anstis (2003). 실제로는 두 발이 항상 동시에 같은 속도로 움직인다. 발을 똑바로 보기보다 **두 발 사이**를 볼 때 번갈아 내딛는 느낌이 더 강하다.
- **Level 1 설명**: 밝은 발의 가장자리는 밝은 막대 위를 지날 때 격자와 명도가 같아져 융합되고, 어두운 막대 위를 지날 때만 보인다. 즉 시간의 절반은 운동 단서가 없어 “움직이지 않음”이 기본 지각이 된다. 어두운 발은 그 반대 위상에서 같은 일이 일어나 두 발이 번갈아 내딛는 것처럼 보인다. `Color` 체크박스를 끄면 이 과정이 눈에 보인다. 격자 대비를 줄이면 등휘도(equiluminance)가 깨져 착시가 사라지고, 홀수 `bars/foot`의 벌레 같은 운동도 이 설명으로 풀린다.
- **Level 2 설명**: Level 1에 더해, 그 가장자리 정보가 **색에만** 담겨 있어 대세포(magnocellular) 운동 시스템이 보지 못한다는 설명. (Michael Bach는 이 Level 2 설명을 가장 선호한다고 적었다.)
- **Level 3 설명**: 발과 격자 사이에 약간의 대비가 있어도 착시가 남는다(슬라이더로 구현 가능). Anstis(2004)는 이를 저대비 조건에서 운동이 느려지는 현상(Thompson 1982)으로 설명한다.
- **Level 2007 (Howe et al., 2007)**: 더 복잡한 설명을 제시했으나 Bach는 세미나에서 논리와 근거를 따라가기 어려웠다고 적었고, 그래서 자신의 선호는 Level 1+2로 돌아갔다고 한다.
- 슬라이더 관찰: 노란 발을 격자의 밝은 막대보다 더 밝게 하면 더 이상 뒤처져 보이지 않고, 아주 어둡게 하면 파란 발과 함께 움직인다.
- 참고 문헌: Kitaoka & Anstis (2021) *Journal of Illusion* 2:5612 리뷰; Anstis (2003) *Neural Netw* 16:933–938; Anstis (2004) *Vision Res* 44:2171–2178; Thompson (1982) *Vision Res* 22:377–380; Howe et al. (2006) *Journal of Vision* 6:1396–1405.

---

## 9. PTB3로 옮길 때 매핑 포인트 (개념 안내)

> 아래는 함수·좌표 대응 요약이다. 전체 실행 코드는 직접 작성한다.

### 9-1. 화면·색

- 배경: `Screen('FillRect', window, gray)` 또는 창 배경색. 회색은 `white/2`(≈127.5).
- 색은 `PsychDefaultSetup(1)`의 0~255 체계로 위 [2-3] 표처럼 환산. 예: 노란 발 `[247, 247, 0]`, 파란 발 `[0, 0, 166]`.
- 알파블렌딩은 보일러플레이트의 `Screen('BlendFunction', ...)` 그대로.

### 9-2. 격자

- 막대 하나씩 `Screen('FillRect', window, color, [x, 0, x+barWidth, screenHeight])`.
- 반복문으로 `x = 0 : barWidth : screenWidth`를 돌며 어두운/밝은 막대를 번갈아 채운다.
- `barWidth = feetWidth / barsPerFoot` (예: 60/8, 30/4 모두 7.5 px).
- 매 프레임 그려도 막대 수가 적어(화면 폭 800 px 기준 약 107개) 부담이 작다. 원한다면 오프스크린 텍스처로 미리 구워도 된다는 점 정도만 기억.

### 9-3. 발

- Step: `Screen('FillRect', window, color, [feetPos, top, feetPos+feetWidth, top+feetHeight])` 꼴의 사각형 두 개.
  - PTB 기준 위쪽(어두운) 발: `top = 80`, 아래쪽(밝은) 발: `top = screenHeight - 80 - feetHeight`.
- Wiggle: 네 꼭짓점으로 **볼록 다각형 채우기** `Screen('FillPoly', window, color, xy, 1)`. `xy`는 2×4 행렬(각 열이 꼭짓점 x, y). 원본의 평행사변형 꼭짓점을 y 반전해 넣는다.
- `Screen('FillPoly')`의 마지막 인자 `1`은 도형이 볼록(convex)임을 알려 주는 옵션이다.

### 9-4. 애니메이션 루프

- 시간은 `GetSecs`로 잰다. 프레임마다 이전 시각을 저장해 `dt = GetSecs - lastT`를 구하면 원본의 `animationTimeDelta_s`에 대응한다.
- `Screen('Flip', window)`로 한 프레임씩 송출하고, `ifi = Screen('GetFlipInterval', window)`로 한 프레임 간격을 확인.
- `feetPos = feetPos + polarity * speed * dt * 10`을 Flip 직후·그리기 전에 갱신하고, 좌우 경계에서 `polarity`를 뒤집는다.
- 원본은 `requestAnimationFrame` 타임스탬프로 절대시간을 받지만, Stepping feet는 **프레임 간 변화량(dt)** 만 쓰므로 PTB에서도 `dt` 누적이 그대로 맞는다.

### 9-5. 키보드 입력

- 보일러플레이트처럼 `KbCheck` + `KbName('ESCAPE')`로 종료.
- 토글을 넣고 싶다면(예: 스페이스로 Step/Wiggle 전환, 위/아래로 대비 전환) `KbCheck`는 키를 누르고 있는 동안 매 프레임 `true`이므로 **이전 프레임 상태와 비교해 눌린 순간(false→true)에만** 토글해야 한다.
- `RestrictKeysForKbCheck([spaceKey, escKey, ...])`로 감시 키를 좁히면 오입력이 줄어든다.

### 9-6. 크기·좌표 주의점

- 원본 수치는 웹 캔버스의 논리 픽셀(예: 7.5 px 막대, 60 px 발) 기준이다. PTB 창 해상도가 다르면 ① 그대로 px로 쓸지 ② `windowRect` 기준 비율로 환산할지 먼저 정한다.
- PTB는 원점 왼쪽 위, y가 아래로 증가. 원본 Cocoa 좌표를 그대로 옮기면 발이 위아래가 뒤바뀌므로 `y_PTB = contentHeight - y_Cocoa`(또는 위 [4-2]에서 뒤집어 둔 좌표)를 쓴다.
- 두 발의 x에 같은 변수를 쓰는지, `feetPos`를 그리기 전에 갱신하는지(또는 갱신 후 그리는지) 순서만 일관되면 된다.
