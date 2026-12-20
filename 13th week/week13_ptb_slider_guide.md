# 13주차 선택 과제 참고자료 ③ — MATLAB/PTB 슬라이더 구현 가이드

- 요청: "매트랩에서도 슬라이더 구현이 가능하냐? 너무 어렵나 이건 새 파일로 하나 만들어주라"
- 요약: 슬라이더 UI 자체의 개념과 최소 구현 패턴을 정리한다. 어디에 그리느냐에 따라 방법이 갈린다 — 방법 A(일반 figure 창의 내장 슬라이더), 방법 B(PTB 전체화면 안에 직접 그리기, 추천), 방법 C(키보드 화살표 + 숫자 표시, 발표용 대안).

> 이 문서는 슬라이더 UI의 개념과 최소 구현 패턴만 담는다. Stepping feet / Mainz-Linez 착시 자극의 완성 코드는 넣지 않는다.

---

## 1. 결론 — 가능하고, 생각보다 어렵지 않습니다

- **MATLAB만으로** 슬라이더를 쓰는 건 `uicontrol` 한 줄이면 됩니다. 다만 그건 일반 figure 창의 부품이라 **PTB 전체화면(`Screen('OpenWindow')`) 위에는 직접 올라가지 않습니다.**
- **PTB 화면 안**에서 쓰려면 Psychtoolbox에는 슬라이더 위젯이 따로 없으므로, 트랙·손잡이·(선택)숫자를 직접 그리고 마우스 좌표로 값을 계산합니다. 핵심 로직은 15~20줄입니다.
- 발표·시연이 목적이라면 마우스 슬라이더보다 **키보드 ↑/↓(←/→) + 화면 숫자 표시**가 가장 빠르고 안정적입니다.

### 1-1. 난이도·적합도 비교

| 항목 | 방법 A: 내장 슬라이더 (`uicontrol`/`uislider`) | 방법 B: PTB 화면 안에 직접 그리기 | 방법 C: 키보드 화살표 + 숫자 |
|---|---|---|---|
| 어디에 그리나 | 일반 MATLAB figure 창 | `Screen('OpenWindow')` 전체화면 안 | PTB 전체화면 안 |
| 구현 난이도 | ★☆☆ (거의 공짜) | ★★☆ (핵심 15~20줄) | ★☆☆ (10줄 안팎) |
| PTB 착시 과제에 적합한가 | ✗ 전체화면 위에 못 올림 | ◎ 자극과 같은 화면·같은 루프 | ◎ 발표·시연에 최적 |
| 마우스로 연속 조절 | ○ (별도 창에서) | ◎ | ✗ (키 누를 때마다) |
| 코드 양·디버깅 | 가장 적음 | 보통 (히트박스·드래그 상태) | 적음 |
| 추천 용도 | PTB 없이 일반 그래프에서 값 감 잡기 | 실험 코드 안에 파라미터 조절 UI를 넣을 때 | 수업 발표에서 실시간 시연할 때 |

---

## 2. 방법 A — MATLAB 기본 창의 내장 슬라이더 (`uicontrol` / `uislider`)

### 2-1. 무엇인가

- `uicontrol`은 오래전부터 있는 MATLAB figure 창(axes·버튼·텍스트 상자와 같은 가족)의 UI 부품이다. `'Style', 'slider'`로 슬라이더를 만든다.
  - `'Min'`/`'Max'`/`'Value'`: 값 범위와 현재 값
  - `'Position'`, `'Units'`: 창 안 위치·크기. `'normalized'`로 두면 창 크기에 비례하는 0~1 좌표
  - `'Callback'`: 슬라이더를 움직일 때 실행할 함수. 보통 `@(src, ~) ...`로 `src.Value`를 읽어 그래프나 변수를 갱신
- 최신 MATLAB의 `uislider`는 같은 슬라이더를 함수 하나로 만드는 방식이다. App Designer / `uifigure`에서 쓰도록 만들어졌고(`Limits`, `Value`, `ValueChangedFcn`), 전통적인 `figure` 창에도 부모로 지정해 넣을 수 있게 된 것은 R2025a부터다.
- 둘 다 "**figure 창의 자식 요소**"라는 점은 같다.

### 2-2. 최소 예제 (일반 figure 창, PTB 아님)

```matlab
function basic_slider_demo
% 일반 figure 창에서 내장 슬라이더로 값 하나를 바꾸는 최소 예제 (PTB와 무관)
fig = figure('Name', '내장 슬라이더', 'NumberTitle', 'off');
ax  = axes(fig, 'Position', [0.15 0.45 0.70 0.45]);
x   = linspace(0, 2*pi, 200);
hLine = plot(ax, x, sin(x), 'LineWidth', 2);

% [left bottom width height] — normalized 단위(창 크기 대비 0~1)
uicontrol(fig, 'Style', 'slider', ...
    'Units', 'normalized', 'Position', [0.15 0.20 0.70 0.05], ...
    'Min', 0, 'Max', 2, 'Value', 1, ...
    'Callback', @(src, ~) set(hLine, 'YData', src.Value * sin(x)));
end
```

- `uislider`로 같은 것을 만들면 `s = uislider(fig, 'Limits', [0 2], 'Value', 1, 'ValueChangedFcn', @(src, ~) ...)` 꼴이다(전통 `figure`에서는 R2025a 이후).

### 2-3. ⚠️ 한계 — PTB 전체화면 위에는 못 올린다

- `uicontrol`/`uislider`는 **MATLAB figure 창의 자식**이다. `Screen('OpenWindow')`로 만든 PTB 창은 MATLAB figure가 아니라 Psychtoolbox가 직접 띄우는 별도의 OpenGL 창이라서, 이 부품들의 부모로 삼을 수 없다. `Screen('OpenWindow')`가 돌려주는 `window`는 figure 핸들이 아니라 숫자(포인터)일 뿐이다.
- PTB 전체화면 실행 중에 figure 창을 따로 띄워 놓으면:
  - figure 창이 자극 화면 위를 가리거나, 마우스로 슬라이더를 만지려는 순간 **포커스가 figure로 넘어가** 자극 키 입력·화면 갱신이 끊긴다.
  - PTB 루프(`while` + `Flip`)와 MATLAB GUI 이벤트 루프가 번갈아 돌아 프레임 타이밍이 무너진다.
  - 전체화면 창과의 창 전환이 반복되어 깜빡임이 생긴다.
- 그래서 방법 A는 **PTB 없이 일반 figure/plot에서 먼저 값의 감을 잡아 보거나, PTB 코드 밖의 별도 도구로 파라미터를 정할 때**만 쓰는 것이 맞다. 착시 과제처럼 PTB 전체화면에서 돌리는 실험 안에는 넣지 않는다.

---

## 3. 방법 B — PTB 화면 안에 마우스 슬라이더 직접 그리기 (추천)

Psychtoolbox에는 위젯이 없으니, **매 프레임 직접 그리는 것**이 전부다. 구성 요소는 3개뿐이다.

### 3-1. 구성 요소 3개

| # | 요소 | 그리는 함수 | 크기 감 |
|---|---|---|---|
| ① | 트랙 막대 | `Screen('FillRect', window, colTrack, [xLeft, yTop, xRight, yBottom])` | 가로 400~600 px, 두께 6~10 px의 얇은 막대 |
| ② | 손잡이 | `Screen('FillOval', window, colHandle, [hx-r, yMid-r, hx+r, yMid+r])` (직사각형이면 `FillRect`) | 트랙보다 크게: 높이 24~32 px, 폭 16~20 px. 중심 `hx = xLeft + t * (xRight - xLeft)` |
| ③ | 값 라벨(선택) | `DrawFormattedText(window, sprintf('%.2f', val), 'center', yBottom + 40, colText)` | 숫자가 없으면 지금 값이 얼마인지 알 수 없으니 발표에는 넣는 편이 좋다 |

- PTB 좌표는 **왼쪽 위가 원점, y가 아래로 증가**한다. 즉 `yTop < yBottom`이다.
- 색은 `PsychDefaultSetup(1)`의 0~255 체계(보일러플레이트와 동일)로 `[70 70 70]` 같은 값을 쓴다.

### 3-2. 드래그 수식 (핵심)

```
[mx, my, buttons] = GetMouse(window);          % 마우스 x, y, 버튼 상태 (왼쪽 버튼 = buttons(1))
inHitbox = mx >= xLeft - 10 && mx <= xRight + 10 && ...
           my >= yTop  - 18 && my <= yBottom + 18;   % 트랙 위아래 여유 ±18 px

if buttons(1) == 1 && (isDragging || inHitbox)  % 누른 순간이 히트박스 안이면 드래그 시작
    isDragging = true;
    t   = min(max((mx - xLeft) / (xRight - xLeft), 0), 1);   % 0~1 클램핑
    val = minVal + t * (maxVal - minVal);
else
    isDragging = false;                          % 버튼을 떼면 드래그 종료
end
```

- `t`는 손잡이의 상대 위치(0 = 왼쪽 끝, 1 = 오른쪽 끝), `val`은 그걸 실제 값 범위로 옮긴 값이다.
- 히트박스는 트랙 위아래로 ±15~20 px 정도 여유를 준다. 두께 8 px짜리 막대를 정확히 클릭하라고 하면 너무 어렵다.
- PTB의 `IsInRect(mx, my, [xLeft-10, yTop-18, xRight+10, yBottom+18])`를 써도 같은 뜻이다.
- 트랙을 클릭하면 누른 지점으로 손잡이가 바로 점프한다(원하는 동작).

### 3-3. 꼭 챙길 주의점

1. **매 프레임 새로 그리기**: PTB는 화면을 자동으로 지워 주지 않는다. `while` 루프 한 바퀴의 맨 처음에 `Screen('FillRect', window, bgGray)`로 배경을 깔고, 자극 → 트랙 → 손잡이 → 라벨 순서로 매번 다시 그린 뒤 마지막에 `Screen('Flip', window)`. `Flip`이 다음 수직 동기까지 기다려 주므로 루프 속도는 모니터 주사율에 맞춰지고, `WaitSecs`는 필요 없다.
2. **`isDragging` 플래그(드래그 잠금)**: 버튼이 눌린 동안만 드래그로 인정하되, **처음 누른 순간이 히트박스 안이었으면** 그 뒤에는 마우스가 트랙 밖으로 살짝 벗어나도 계속 따라오게 만든다. 이 플래그가 없으면 손잡이를 잡고 빠르게 움직일 때 트랙 위아래로 마우스가 1 px만 벗어나도 드래그가 끊겨 값이 멈추거나 손가락이 미끄러지는 느낌이 난다. 버튼을 떼면(`buttons(1) == 0`) 플래그를 내린다.
3. **0~1 클램핑**: `min(max(..., 0), 1)`이 없으면 마우스가 양 끝을 벗어났을 때 `t`가 0 아래나 1 위로 가서 `val`이 `minVal`·`maxVal`을 넘는다. (`GetMouse` 좌표는 창 밖으로 나가도 계속 읽히므로 실제로 일어난다.)
4. **커서 보이기**: PTB 전체화면에서는 커서가 숨겨지는 경우가 있다. 슬라이더를 조절하는 구간에서는 `ShowCursor('Arrow', window)`로 보이게 하고, 조절이 끝나 실험이 진행되는 동안에는 보일러플레이트처럼 숨기면 된다.
5. **정수·짝수로 스냅**: 값이 정수여야 하면 `val = round(val / step) * step`으로 반올림. 예를 들어 Stepping feet의 `barsPerFoot`은 짝수일 때만 착시(번갈아 내딛기)가 나오고 홀수면 벌레처럼 보이므로(참고자료 ① 3절), 슬라이더 값을 `2 * round(val / 2)`로 2의 배수에 맞춘다. 각도도 1° 단위로 `round`하면 깔끔하다.
6. **키보드는 그대로 동작**: 슬라이더 조절 중에도 `KbCheck` + `KbName('ESCAPE')` 종료는 보일러플레이트와 똑같이 읽으면 된다.

### 3-4. 최소 스니펫 — 범용 값 조절 슬라이더

> 값 `val` 하나를 슬라이더로 바꿔 숫자로 보여 주는 개념 예제다. 착시 자극 코드는 없다.
> 전제: `PsychDefaultSetup(1)` 뒤 `[window, windowRect] = Screen('OpenWindow', ...)`가 열려 있는 상태(보일러플레이트의 `try` 블록 안에 끼워 넣는 자리).

```matlab
%% [최소 예제] PTB 창 안에서 마우스 슬라이더로 값 하나 조절하기

screenW = windowRect(3);
screenH = windowRect(4);
white   = WhiteIndex(window);
bgGray  = white / 2;

% ── 1) 값의 범위와 현재 값 ───────────────────────────────────────────
minVal = 0;   maxVal = 1;
val    = 0.5;
t      = (val - minVal) / (maxVal - minVal);   % 손잡이 위치 0~1

% ── 2) 슬라이더 기하 (화면 아래쪽 가운데, 폭 500 px) ────────────────
trackW  = 500;
trackH  = 8;
xLeft   = (screenW - trackW) / 2;
xRight  = xLeft + trackW;
yTop    = round(screenH * 0.80);
yBottom = yTop + trackH;
yMid    = (yTop + yBottom) / 2;
handleW = 18;                                  % 손잡이 가로 폭
handleH = 30;                                  % 손잡이 세로 폭

% ── 3) 색 (0~255 체계) ──────────────────────────────────────────────
colTrack  = [ 70  70  70];
colHandle = [235 235 235];
colText   = white;

% ── 4) 상태 변수와 입력 설정 ────────────────────────────────────────
isDragging = false;                            % 드래그 중인지 기억하는 플래그
escKey     = KbName('ESCAPE');
RestrictKeysForKbCheck(escKey);
ShowCursor('Arrow', window);                   % 전체화면에서 숨은 커서를 보이게

keepGoing = true;
while keepGoing
    % ── 입력: 마우스 위치·버튼 상태 ──
    [mx, my, buttons] = GetMouse(window);

    % 트랙 좌우 ±10 px, 위아래 ±18 px를 히트박스로 인정
    inHitbox = mx >= xLeft - 10 && mx <= xRight + 10 && ...
               my >= yTop  - 18 && my <= yBottom + 18;

    % 처음 누른 곳이 히트박스 안이면 드래그 시작.
    % 이미 드래그 중이면 트랙 밖으로 살짝 벗어나도 계속 따라오게 둔다.
    if buttons(1) == 1 && (isDragging || inHitbox)
        isDragging = true;
        t   = min(max((mx - xLeft) / (xRight - xLeft), 0), 1);   % 0~1 클램핑
        val = minVal + t * (maxVal - minVal);
    else
        isDragging = false;                                      % 버튼을 떼면 종료
    end

    % ── 그리기: 매 프레임 처음부터 다시 ──
    Screen('FillRect', window, bgGray);                          % 배경 지우기

    % (이 자리에 착시 자극 등 원래 그리던 내용이 들어간다. 예: val을 쓰는 도형)

    % ① 트랙
    Screen('FillRect', window, colTrack, [xLeft, yTop, xRight, yBottom]);

    % ② 손잡이 (중심 hx = xLeft + t × 트랙 폭)
    hx = xLeft + t * (xRight - xLeft);
    Screen('FillOval', window, colHandle, ...
        [hx - handleW/2, yMid - handleH/2, hx + handleW/2, yMid + handleH/2]);

    % ③ 값 라벨 (선택)
    DrawFormattedText(window, sprintf('%.2f', val), 'center', yBottom + 40, colText);

    Screen('Flip', window);                                      % 한 프레임 송출

    [~, ~, keyCode] = KbCheck;
    keepGoing = ~keyCode(escKey);
end

RestrictKeysForKbCheck([]);
% 보일러플레이트처럼 실험 중 커서를 숨기고 있었다면 여기서 HideCursor를 다시 호출
```

- 슬라이더를 여러 개 두고 싶으면 (트랙·손잡이·범위·현재 값·`isDragging`)을 변수 하나씩 늘리거나 구조체 배열로 묶어 같은 루프 안에서 반복하면 된다.
- 값이 바뀌는 순간 따로 처리하고 싶으면(예: 값이 변했을 때만 자극 다시 계산) `oldVal`을 저장해 `val ~= oldVal`일 때만 반응하게 하면 된다.

---

## 4. 방법 C — 더 쉬운 대안: 키보드 `↑`/`↓`·`←`/`→` 조절 + 화면 숫자 표시

마우스 슬라이더가 꼭 필요하지 않고 **발표 중에 값을 만지며 시연**하는 것이 목적이라면 키보드가 낫다.

- 구현·디버깅이 마우스 슬라이더보다 3배 가까이 빠르다: 히트박스·드래그 상태·커서 보이기·좌표 변환을 다룰 일이 없다. 키를 누른 만큼 값만 더하고 빼면 끝이다.
- 키 감각도 발표에 잘 맞는다: `→`/`↑` = 증가, `←`/`↓` = 감소. 어느 키를 눌러도 똑같이 보이도록 화면 한쪽에 `val`을 숫자로 크게 띄운다.
- 주의점은 하나: `KbCheck`는 키를 **누르고 있는 동안 매 프레임 true**이므로(참고자료 ① 9-5절, ② 9-7절), 직전 프레임의 키 상태(`prevPressed`)와 비교해 **눌린 순간(false→true)에만 한 칸씩** 움직인다.

```matlab
% 상태: val(조절할 값), prevPressed(직전 프레임에 화살표가 눌려 있었나)
step    = (maxVal - minVal) / 20;        % 한 번 누를 때 범위의 5%씩
escKey  = KbName('ESCAPE');
upKey   = KbName('UpArrow');    downKey  = KbName('DownArrow');
leftKey = KbName('LeftArrow');  rightKey = KbName('RightArrow');
RestrictKeysForKbCheck([escKey, upKey, downKey, leftKey, rightKey]);
prevPressed = false;

while true
    [keyIsDown, ~, keyCode] = KbCheck;
    if keyCode(escKey), break; end

    pressed = keyIsDown && any(keyCode([upKey, downKey, leftKey, rightKey]));
    if pressed && ~prevPressed                 % "방금 눌린 순간"에만 한 칸 이동
        if keyCode(upKey) || keyCode(rightKey)
            val = val + step;
        else
            val = val - step;
        end
        val = min(max(val, minVal), maxVal);   % 범위 클램핑
    end
    prevPressed = pressed;

    % ... (자극 그리기) ...
    DrawFormattedText(window, sprintf('%.2f', val), 'center', yLabel, white);
    Screen('Flip', window);
end
```

- 꾹 누르면 조금씩 계속 움직이게 하고 싶으면 `prevPressed` 게이트를 빼되, 프레임마다 60칸씩 뛰므로 `GetSecs`로 0.15초 간격을 두고 한 칸씩만 움직이게 속도를 제한한다.
- 여러 파라미터를 조절하려면 "지금 조절 중인 항목"을 `Tab`이나 숫자키 `1`~`4`로 바꾸면서 같은 화살표 키로 조절하면 슬라이더 여러 개 없이도 13주차 과제의 모든 파라미터를 만질 수 있다.

---

## 5. 13주차 착시 과제 적용 아이디어

> 아래는 각 과제에서 슬라이더(또는 화살표 키)로 조절하면 좋을 파라미터와 값 범위 제안이다. 기본값은 참고자료 ①·②의 OTView.j 원본 기준.

| 과제 | 변수 | 의미 | 기본값 | 제안 범위 | 적용 메모 |
|---|---|---|---|---|---|
| **Stepping feet** | `gratingContrast` | 격자(밝은/어두운 막대) 대비, 0~1 | `0.9` (빨강–초록은 `0.65`) | `0` ~ `0.95` | `0.1` 근처로 낮추면 등휘도가 깨져 착시가 사라진다(① 8절). "대비를 줄이면 왜 안 보이는지" 시연용 |
| | `lightnessFootLight` / `lightnessFootDark` | 밝은 발·어두운 발의 명도, 0~100 | `97` / `65` (파랑–노랑), `95` / `30` (빨강–초록) | `0` ~ `100` | 밝은 발을 격자의 밝은 막대보다 밝게 하면 더 이상 뒤처져 보이지 않는다(① 8절) |
| | `speed` | 이동 속도 계수. 실제 속도 = `speed × 10` px/s | `2` (Step) / `1.5` (Wiggle) | `0.5` ~ `5` | `0`으로 두면 정지 — 두 발이 같은 `feetPos`로 완전히 같이 움직인다는 걸 천천히 확인하는 용도 |
| | `barsPerFoot` | 발 하나당 막대 수 | `8` (Step) / `4` (Wiggle) | `2` ~ `12` (**짝수만**) | 홀수면 발이 번갈아 내딛는 대신 벌레처럼 보인다(① 3절). 슬라이더 값을 `2*round(val/2)`로 2의 배수 스냅 |
| **Mainz-Linez** | `amplitude` | 사인파 선의 진폭 (px) | `20` | `0` ~ `60` | `0`이면 `d = amplitude·sin(...)`가 0이라 선이 곧은 직선이 된다. 선의 물결과 공 궤적의 관계를 보여 주기 좋다 |
| | `speed` | 공 운동의 각속도 계수. `ballPos = size·sin((speed/60)·t)` | `60` | `20` ~ `120` | `60`이면 한 왕복 약 6.28초(② 9-5절). 공을 눈으로 쫓을 때와 아닐 때의 차이를 여유 있게 볼 수 있게 |
| | `offset` | 공 중심을 자기 선의 기준선에서 옮기는 거리 (px) | `0` | `-40` ~ `40` | `0`이 아니면 공 궤적이 선의 물결에서 벗어나 착시가 사라진다(② 2-3절·8절). 가장 인상적인 슬라이더 |
| | `angle` | 무늬 전체의 회전 각도 (도) | `90` | `0` ~ `180` | `90`이면 세로선 6개·검은 X 3개가 세로로 배열된다. 돌리면 선·공·X가 함께 회전(② 2-1절) |

- 범위는 "이 정도면 만져 볼 만하다"는 제안이고, 기본값·공식은 OTView.j 원본에서 확인한 값이다. 슬라이더의 `t`(0~1)를 `minVal + t * (maxVal - minVal)`로 옮기고, `barsPerFoot`·`angle`처럼 정수·짝수가 필요한 값만 스냅하면 된다.
- `offset`(Mainz-Linez)과 `gratingContrast`·`barsPerFoot`(Stepping feet)은 값을 바꾸면 착시가 **사라지는** 쪽으로도 움직이므로, 발표에서 "무엇이 착시를 만드는가"를 한눈에 보여 주는 슬라이더로 쓰기 좋다.
