# 13주차 선택 과제 참고자료 ② — Mainz-Linez illusion

- 과제 원문: <https://michaelbach.de/ot/mot-MainzLinez/index.html>
- 원본 소스: <https://michaelbach.de/ot/mot-MainzLinez/capp/OTView.j> (2026-12-20 다시 받아 확인)
- 보조 소스: 같은 사이트 공용 프레임워크 `MBIllus02.j` — `xm = viewWidth/2`, `ym = viewHeight/2`, `strokeXAtX`, `fillCircleAtX`, `sineWaveGivenAngle` 정의 확인
- 요약: 회색 배경 위에 흰 사인파 선 6개와 빨간 공 6개, 검은 X 표시 3개가 있다. 화면 중앙은 회전 좌표계 기준으로 그려지며, 공들은 모두 **직선(선을 따라)** 으로 움직이는데, X 표시(또는 공이 아닌 곳)를 응시하면 공이 물결치는 곡선 경로를 따라가는 것처럼 보이고, 공을 눈으로 쫓으면 직선으로 보인다. 선을 숨기면(스페이스) 모든 공이 직선으로 움직인다는 게 분명해진다.

> 이 문서는 수치·원리 정리와 PTB3 대응 매핑 안내만 담는다. 정답 실행 코드는 넣지 않는다.

---

## 1. OTView.j 기본값 (`- (void) reset`)

| 변수 | 초기값 | 의미 |
|---|---|---|
| `colorBack` | `CPColor colorWithWhite: 0.5 alpha: 1` | 배경 회색 (0~1 기준 0.5) |
| `speed` | `60` | 공 운동의 각속도 계수 |
| `angle` | `90` | 전체 회전 각도 (도) |
| `amplitude` | `20` | 사인파 선의 진폭 (px) |
| `isLineVisible` | `YES` | 선 표시 여부 |
| `isBallsFront` | `YES` | 공을 선 앞(위)에 그릴지 여부 |
| `lineWidth` | `5` | 흰 선의 굵기 (px) |
| `radius` | `15` | 빨간 공의 반지름 (px), 검은 X의 기준 크기 |
| `offset` | `0` | 회전 전 좌표(y 방향)에서 공 중심을 기준선에서 옮기는 거리 (px). angle=90이면 화면에서 가로 이동 |
| `period` | `2 * Math.round(xm / 5)` | 사인파 한 주기 길이 (px) |
| `colorLines` | `whiteColor` | 선 색 = 흰색 `(1, 1, 1)` |
| `colorBall` | `redColor` | 공 색 = 빨강 `(1, 0, 0)` |
| `running` | `YES` | 애니메이션 실행 여부 |
| `size` | `xm * 0.8` | 무대 반폭 (선·공·X 배치의 기준 길이, px) |

- `xm`, `ym`은 `MBIllus02`의 `initWithFrame`에서 `viewWidth / 2`, `viewHeight / 2`로 정해진다.
- `size`는 `reset` 마지막 줄에서 계산된다. 예를 들어 `viewWidth = 800`이면 `xm = 400`, `period = 2 * round(400/5) = 160 px`, `size = 320 px`가 된다.

---

## 2. 그리기 순서와 좌표 변환 (`drawRect:`)

원본은 캔버스 변환(CoreGraphics CTM)을 써서 좌표계를 먼저 돌린 뒤 그린다.

```
1) 배경: colorBack으로 화면 전체 채우기
2) CGContextTranslateCTM(xm, ym)          // 원점을 화면 중앙으로 이동
3) CGContextScaleCTM(1, -1)               // y축 뒤집기 (회전 전 좌표계는 +y가 위)
4) CGContextRotateCTM(-angle * PI / 180)  // 시계 방향으로 angle도 회전
5) d ∈ {0.3, 0.6, 0.9} 각각에 대해
       drawLineAndBallAtY(+size * d)
       drawLineAndBallAtY(-size * d)      // 합계 6줄 + 공 6개
6) 검은 X 3개: strokeXAtX(0, 0, radius), strokeXAtX(size, 0, radius), strokeXAtX(-size, 0, radius)
7) 다음 프레임 예약
```

### 2-1. angle = 90일 때 화면에 보이는 모습

회전 전 좌표(원점 중앙, +y 위)에서 가로 방향으로 뻗는 선 `y = ±0.3·size, ±0.6·size, ±0.9·size`가 회전 후에는 **세로선 6개**가 된다.

- 세로선은 중앙 기준 가로 위치 `±0.3·size, ±0.6·size, ±0.9·size`에 놓인다 (중앙에는 선이 없음).
- 공은 회전 전 x 위치 `ballPos`를 따라 움직이므로 회전 후에는 세로선 위를 **위–아래로 왕복**한다. 위아래 범위는 중앙에서 ±`size`.
- 검은 X 3개는 회전 전 `(0, 0)`, `(±size, 0)`에 그려지므로 회전 후에는 **중앙, 그 위 size, 그 아래 size** 자리에 세로로 나란히 놓인다. 즉 X 세 개가 보는 지점(응시점) 역할을 한다.
- `offset`은 회전 전 y 방향으로 공을 옮기는 값이라, 회전 후에는 공이 자기 선에서 **가로로** 어긋난다. 기본값 0이면 공 중심이 자기 선의 기준선 위에 정확히 놓인다.

---

## 3. 사인파 선 (`drawOneLineAtY:`)

```
if !isLineVisible: return
CGContextBeginPath
CGContextSetLineWidth(lineWidth = 5)
CGContextSetStrokeColor(colorLines = 흰색)
MoveTo(-size, y)
for x = -size; x < size; x += 2:
    d = amplitude * sin(2π * (x % period) / period)
    AddLineTo(x, y + d)
StrokePath
```

- 가로 범위: `x = -size`부터 `size` 직전까지, **2 px 간격**으로 샘플링한다 (점 개수 ≈ `size`개 + 시작점).
- 세로 변위: `d = amplitude * sin(2π * x / period)` — 진폭 `amplitude = 20 px`, 주기 `period = 2 * round(xm/5)` (예: 160 px).
- `x % period`는 JavaScript 나머지 연산이라 x가 음수일 때 부호가 음수로 나오지만, 사인 주기가 `period`와 같아서 `mod`(0 이상)를 써도 값은 완전히 같다.
- 기준선 `y`는 `±0.3·size`, `±0.6·size`, `±0.9·size` 여섯 곳.
- 선 하나의 가로 길이는 `2 * size = 1.6 * xm = 0.8 * viewWidth`로 화면 폭의 80%다.

---

## 4. 공 그리기와 운동 (`drawLineAndBallAtY:`)

```
if isBallsFront: drawOneLineAtY(y)                       // ① 공이 앞이면 선을 먼저
CGContextSetFillColor(colorBall = 빨강)
ballPos = size * sin(speed / 60 * animationTimeStamp_s)
fillCircleAtX(ballPos, y + offset, radius = 15)          // ② 중심 (ballPos, y+offset), 반지름 15
if !isBallsFront: drawOneLineAtY(y)                      // ③ 공이 뒤면 선을 나중에
```

- `animationTimeStamp_s`: `performance.now()`/`requestAnimationFrame` 타임스탬프(ms)를 1000으로 나눈 **절대 경과 시간(초)**.
- 공의 가로 위치: `ballPos = size * sin((speed / 60) * t)`.
  - 기본 `speed = 60` → 각속도 `60/60 = 1 rad/s` → 한 왕복 주기 `2π ≈ 6.28초`.
  - 진폭은 `size` (중앙에서 ±0.8·xm 만큼 왕복, 선 길이와 같은 범위).
- 공 6개는 모두 **같은 `ballPos`** 를 쓴다(모두 같은 위상으로 함께 움직임). 각 공의 세로 기준 위치만 `y = ±0.3size, ±0.6size, ±0.9size`로 다르다.
- 원본에는 주석 처리된 삼각파 대안(`triangleWaveGivenAngle`)이 있고 실제로는 사인파(`sineWaveGivenAngle = Math.sin`)만 쓴다.
- `offset` (기본 0): 공 중심을 자기 선의 기준선에서 `y + offset`만큼 옮긴다. 0이 아니면 공 궤적이 선의 물결에서 벗어나 착시가 사라진다고 홈페이지에 적혀 있다.

---

## 5. 전경 순서 토글 — `isBallsFront` (기본 `YES`)

- `YES`: 선을 먼저 그리고 공을 나중에 그린다 → **공이 선 앞**에 보인다.
- `NO`: 공을 먼저 그리고 선을 나중에 그린다 → **선이 공 앞**에 보인다(공이 선에 가려지는 부분이 생김).
- 홈페이지 문구: “key `b` reverses view order of balls/lines.”

---

## 6. 키보드 (`keyDown:`)

| 키 | 동작 |
|---|---|
| ↑, →, ↓, ← 화살표, **Space** (`" "`) | `isLineVisible = !isLineVisible` — 선 숨기기/보이기 |
| **`B`** (대소문자 무시: `uppercaseString`) | `isBallsFront = !isBallsFront` — 공/선 앞뒤 순서 반전 |
| 그 외 | `super keyDown:` (기본 동작 위임) |

- 선을 숨기면(`isLineVisible = NO`) 빨간 공 6개만 남아, 모두 일직선(화면에서는 세로) 왕복 운동을 하는 것이 그대로 보인다.

---

## 7. 검은 X 표시 3개 (`strokeXAtX:`)

```
CGContextSetStrokeColor(검은색)
CGContextSetLineWidth(2)
strokeXAtX(0, 0, radius)        // 중앙
strokeXAtX(size, 0, radius)
strokeXAtX(-size, 0, radius)
```

`strokeXAtX(x, y, s)`의 정의(`MBIllus02.j`):

```
s = s * 0.5 / sqrt(2)
선 1: (x - s, y - s) → (x + s, y + s)
선 2: (x - s, y + s) → (x + s, y - s)
```

- 인자 `s`로 `radius = 15`가 들어가므로 `15 * 0.5 / √2 ≈ 5.303 px`.
- X 하나는 대각선 2개가 이루는 **작은 X자**로, 전체 가로·세로 폭은 약 `2 * 5.303 ≈ 10.6 px`다. 선 굵기는 2 px.
- 세 X의 중심은 회전 좌표계 기준 `(0, 0)`, `(+size, 0)`, `(-size, 0)` → `angle = 90`이면 화면에서 중앙과 그 위·아래 `size` 거리.

---

## 8. 착시 원리와 관찰 포인트 (홈페이지 정리)

- 이름은 2025년 ECVP(European Conference on Visual Perception)가 열린 독일 도시 Mainz와 Linez(선)를 비튼 말장난이다. Ian M. Thornton, Anna Riga, Sunčica Zdravković, Dejan Todorović가 처음 시연했다(Thornton et al., 2025, *i-Perception* 16:20416695251399121).
- 관찰: X 중 하나를 계속 응시하면 빨간 공들이 **곡선(물결) 경로**를 따라가는 것처럼 보인다. 반대로 공 하나를 눈으로 쫓으면 그 공은 더 이상 곡선으로 보이지 않고 직선으로 움직인다. 선을 꺼도(스페이스) 모든 공이 직선으로 움직인다는 것이 분명해진다.
- 작동 기전(사이트 설명): 아직 완전히 밝혀지지 않았으나, 저자들은 **잔상(afterimage)** 이 역할을 한다고 설득력 있게 주장한다. 공이 선의 일부를 지나갈 때 잔상을 “풀어 놓는다”는 것. `offset` 슬라이더로 공 궤적을 흰 곡선에서 어긋나게 하면 착시가 사라진다.
- 실험적으로 만져 볼 수 있는 파라미터: `speed`, 색, 크기, `angle`, `offset`, 배경색 등.

---

## 9. PTB3로 옮길 때 매핑 포인트 (개념 안내)

> 아래는 함수·좌표 대응 요약이다. 전체 실행 코드는 직접 작성한다.

### 9-1. 색 (0~255 체계)

`PsychDefaultSetup(1)`은 색을 0~255로 유지한다.

| 원본 (0~1) | PTB (0~255) |
|---|---|
| 배경 `0.5` 회색 | `white/2` (≈127.5) 또는 128 |
| 선 흰색 `(1, 1, 1)` | `[255, 255, 255]` (`white`) |
| 공 빨강 `(1, 0, 0)` | `[255, 0, 0]` |
| X 검정 `(0, 0, 0)` | `black` |

### 9-2. 좌표계 주의점 (원점·y축 방향)

- PTB는 **원점 왼쪽 위, y가 아래로 증가**한다. 원본은 중앙 원점에 `scale(1, -1)`로 +y를 위로 만든 회전 좌표계를 쓴다.
- 두 가지 길이 있다.
  1. **수식을 그대로 옮기기**: 원점 중앙 `(centerX, centerY)` 기준의 회전 좌표 `(u, v)`(+v가 위)를 계산한 뒤, PTB 픽셀로 `screenX = centerX + u`, `screenY = centerY - v`로 뒤집어 넣는다.
  2. **캔버스 변환 재현**: `Screen('glTranslate', ...)`, `Screen('glRotate', ...)`, `Screen('glScale', ...)`로 원본과 같은 순서(translate → y 반전 → rotate)를 적용할 수도 있다. 단 PTB 기본 y축이 아래로 향하므로 `glScale(1, -1)`만 그대로 켜면 부호가 달라질 수 있어, 어느 쪽이든 `angle = 90`에서 **세로선 6개, 세로 배열 X 3개**가 나오는지로 검증하는 게 안전하다.
- 중앙 정렬: `[centerX, centerY] = RectCenter(windowRect)`, `xm`에 해당하는 값은 `windowRect(3)/2`(또는 화면 폭 절반). `size = xm * 0.8`도 같은 방식으로 계산한다.
- `period = 2 * round(xm / 5)`도 `xm`이 바뀌면 함께 다시 계산한다.

### 9-3. 선 그리기

- `Screen('DrawLines', window, xy, lineWidth, color)` — `xy`는 **2×N 행렬**(각 열이 점의 x, y), 한 번 호출에 폴리라인 하나.
- 점은 원본처럼 `x = -size : 2 : size` 간격으로 샘플링하고, 각 점의 y를 `y_line + amplitude * sin(2π * x / period)`로 계산한다. (원본의 `x < size` 조건을 MATLAB에서는 `x = -size : 2 : size-2`처럼 맞춘다.)
- 회전(angle)은 [9-2]의 방법으로 점 좌표에 미리 적용한다. `angle = 90`이면 점이 세로선으로 배치된다.
- 선 굵기 `lineWidth = 5`. PTB의 선은 기본적으로 안티앨리어싱이 켜져 있을 수 있어, 원본보다 부드럽게 보이면 `Screen('DrawLines', ..., [], 0)` 등 옵션을 살펴본다.
- 6줄은 세로 기준 위치 `±0.3size, ±0.6size, ±0.9size`에 대응한다.

### 9-4. 공 그리기

- `Screen('FillOval', window, color, [cx - radius, cy - radius, cx + radius, cy + radius])` — 중심 `(cx, cy)`, 반지름 `radius = 15`이면 30×30 px 상자.
- 공 중심은 회전 전 좌표 `(ballPos, y_line + offset)`를 [9-2] 방식으로 변환한 위치. `ballPos = size * sin((speed/60) * t)`.
- 공 6개를 모두 그리려면 선 6개에 대응하는 위치마다 한 번씩 호출한다.

### 9-5. 애니메이션 시간

- `t0 = GetSecs`를 초기화 시점에 저장, 매 프레임 `t = GetSecs - t0`이 원본의 `animationTimeStamp_s`에 대응한다.
- 원본은 절대 시간으로 공 위치를 계산하므로(적분 없음), PTB에서도 `GetSecs` 경과 시간을 그대로 넣으면 된다.
- 프레임 루프: 그리기 → `Screen('Flip', window)` → `ifi = Screen('GetFlipInterval', window)` 확인. `speed = 60`일 때 한 왕복 6.28초.

### 9-6. X 표시

- 선 2개씩 이뤄진 X 하나를 `Screen('DrawLines', window, xy, 2, black)`로 그린다 (`xy` 2×2).
- `strokeXAtX`와 같은 계산: 중심 `(cx, cy)`, `s = radius * 0.5 / sqrt(2)`에 대해 `(cx-s, cy-s)→(cx+s, cy+s)`, `(cx-s, cy+s)→(cx+s, cy-s)`. y축이 뒤집혀도 이 두 대각선은 모양이 같다.
- 세 X의 중심은 회전 좌표계의 `(0,0)`, `(±size, 0)`을 [9-2]로 변환한 위치.

### 9-7. 키보드 입력

- `KbCheck` + `KbName('ESCAPE')` 종료는 보일러플레이트와 동일.
- Space: `KbName('space')` → `isLineVisible` 토글.
- B: `KbName('b')` → `isBallsFront` 토글.
- **주의**: `KbCheck`는 키를 누르고 있는 동안 매 프레임 `true`다. 원본 `keyDown`은 키를 누른 순간 한 번만 불리므로, PTB에서는 이전 프레임의 키 상태를 저장해 **false→true로 바뀐 순간에만** 토글해야 한다.
- 선을 먼저 그릴지 공을 먼저 그릴지는 `isBallsFront` 값에 따라 `DrawLines`/`FillOval` 호출 순서를 바꾸면 된다(나중에 그린 것이 위에 올라온다).
