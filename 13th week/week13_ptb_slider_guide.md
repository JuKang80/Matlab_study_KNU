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

---

## 6. 모든 파라미터를 한 번에 조절하는 다중 슬라이더 패널 + 토글 버튼

> 3-4절의 슬라이더 하나짜리 예제를 "여러 파라미터를 한 화면에서 조절하는 패널"로 확장한 **범용 패턴**이다. 슬라이더 UI 요소(트랙·손잡이·박스·텍스트)만 그리고, 착시 자극의 완성 코드는 이 절에도 넣지 않는다.

### 6-1. 구조체 배열 `sliders(k)` — 1개든 8개든 같은 루프 하나

슬라이더마다 변수를 따로 만들면(`xLeft1`, `xLeft2`, …, `val8`) 개수가 늘 때마다 코드가 그대로 복제된다. 슬라이더 하나를 **필드 6개짜리 구조체 하나**로 보고 구조체 배열에 넣으면, 정의는 슬라이더당 한 줄, 그리기·갱신은 `for k = 1:numel(sliders)` 루프 하나로 끝난다.

| 필드 | 뜻 | 예 |
|---|---|---|
| `name` | 화면에 띄울 이름표 | `'speed'`, `'bars/foot'` |
| `val` | 현재 값 | `2` |
| `minVal` / `maxVal` | 값 범위 | `0.5` / `5` |
| `step` | 스냅 단위. `0` = 연속(실수 자유), `1` = 정수, `2` = 짝수 … | `0`, `1`, `2` |
| `rect` | 트랙 영역 `[xLeft, yTop, xRight, yBottom]` (PTB 좌표라 `yTop < yBottom`) | `[80, 690, 400, 698]` |

```matlab
%% [슬라이더 정의] 슬라이더당 struct 한 줄 = 구조체 배열 sliders(k)
% 이번 예: 화면 아래 패널에 2개. 8개면 줄을 8개 쓰면 된다.
sliders(1) = struct('name', 'speed',     'val', 2, 'minVal', 0.5, 'maxVal', 5, ...
                    'step', 0, 'rect', [ 80, 690, 400, 698]);
sliders(2) = struct('name', 'bars/foot', 'val', 8, 'minVal', 2,   'maxVal', 12, ...
                    'step', 2, 'rect', [440, 690, 760, 698]);
% numel(sliders)가 곧 슬라이더 개수다. 추가·삭제는 이 줄 하나만 고치면 된다.
```

- `struct(...)`에 `[80, 690, 400, 698]` 같은 숫자 배열을 넘기면 구조체 배열로 쪼개지지 않고 `rect` 필드에 1×4 행렬로 그대로 들어간다. 그래서 슬라이더마다 struct를 한 줄씩 쓰면 자동으로 1×N 구조체 배열이 된다.
- `rect`는 트랙 막대를 그리는 좌표와 같다. 손잡이 세로 중심은 `(rect(2)+rect(4))/2`, 히트박스는 `rect`를 좌우 ±10 px, 위아래 ±18 px로 넓힌 것이라고 보면 된다.
- 그리는 쪽은 다음과 같이 루프 하나다. `step` 필드를 안 보고 `val`만 `t`로 환산해서 그리므로 1개짜리 예제와 같은 식이다.

```matlab
%% [그리기] 슬라이더가 1개든 8개든 이 루프 하나
handleW = 18;  handleH = 30;
for k = 1:numel(sliders)
    s    = sliders(k);
    xL   = s.rect(1);   xR = s.rect(3);
    yMid = (s.rect(2) + s.rect(4)) / 2;

    % ① 트랙
    Screen('FillRect', window, colTrack, s.rect);

    % ② 손잡이: val을 0~1 상대 위치 t로 옮겨 x 위치를 정한다
    t  = (s.val - s.minVal) / (s.maxVal - s.minVal);
    hx = xL + t * (xR - xL);
    Screen('FillOval', window, colHandle, ...
        [hx - handleW/2, yMid - handleH/2, hx + handleW/2, yMid + handleH/2]);

    % ③ 이름 + 현재 값 라벨 (트랙 위쪽에)
    DrawFormattedText(window, sprintf('%s: %.2f', s.name, s.val), ...
        xL, s.rect(2) - 34, colText);
end
```

- 정수·짝수 슬라이더는 `%.2f` 대신 `%d`로 찍으면 깔끔하다(`sprintf('%s: %d', s.name, round(s.val))`).
- 슬라이더별 색·크기를 따로 바꾸고 싶지 않으면 `colTrack`·`colHandle`·`handleW`·`handleH`는 공용 변수 하나로 충분하다.

### 6-2. 드래그 충돌 방지 핵심 — `activeIdx` 하나로 "잡은 슬라이더"만 갱신

슬라이더가 여러 개가 되면 3-4절의 `isDragging` 불리언 하나로는 부족하다. 슬라이더 A를 잡고 끌다가 마우스가 B의 트랙 위를 지나가는 순간, `isDragging`이 참이라서 B까지 "드래그 중"으로 착각해 값이 같이 끌려가는 충돌이 생긴다.

해결은 간단하다. **"지금 잡고 있는 슬라이더 번호" `activeIdx` 하나에 잠금**을 걸고, 매 프레임 세 경우로 나눈다.

| 버튼 상태 | 할 일 |
|---|---|
| `buttons(1) == 0` | 버튼을 뗐다 → `activeIdx = 0` (잠금 해제) |
| `buttons(1) == 1 && activeIdx == 0` | 버튼은 눌렸는데 잠긴 슬라이더가 아직 없다 → 모든 `sliders(k)`의 히트박스를 훑어 **처음 닿은 `k` 하나만** `activeIdx`에 잠근다 (`break`) |
| `activeIdx > 0` | 이미 잡은 슬라이더가 있다 → **`sliders(activeIdx)`만** 갱신. 마우스가 다른 슬라이더 위를 스쳐도 아무 일도 일어나지 않는다 |

```matlab
%% [다중 슬라이더] activeIdx로 잡은 슬라이더 하나만 갱신 (핵심 20~30줄)
activeIdx = 0;                       % 0 = 아무 슬라이더도 잡지 않음
padX = 10;  padY = 18;               % 히트박스 여유 (좌우 ±10, 위아래 ±18 px)

% ── 매 프레임, GetMouse 뒤에 ──
[mx, my, buttons] = GetMouse(window);

if buttons(1) == 0
    activeIdx = 0;                   % 버튼을 떼면 잠금 해제
elseif buttons(1) == 1 && activeIdx == 0   % 버튼이 눌렸는데 잡은 슬라이더가 아직 없다
    for k = 1:numel(sliders)
        r = sliders(k).rect;
        inHit = mx >= r(1) - padX && mx <= r(3) + padX && ...
                my >= r(2) - padY && my <= r(4) + padY;
        if inHit
            activeIdx = k;           % 처음 클릭된 k를 잠근다
            break;                   % 다른 슬라이더는 보지 않는다
        end
    end
end

if activeIdx > 0                     % 잡은 슬라이더 하나만 갱신
    s = sliders(activeIdx);
    t = min(max((mx - s.rect(1)) / (s.rect(3) - s.rect(1)), 0), 1);  % 0~1 클램핑
    v = s.minVal + t * (s.maxVal - s.minVal);
    if s.step > 0                    % step 0 = 연속, 1 = 정수, 2 = 짝수 …
        v = round(v / s.step) * s.step;
    end
    sliders(activeIdx).val = min(max(v, s.minVal), s.maxVal);        % 범위 보정
end
```

- `buttons(1) == 0`을 **가장 먼저** 검사하는 게 중요하다. 순서가 바뀌면 버튼을 뗀 프레임에 다른 슬라이더를 잡아 버릴 수 있다.
- `activeIdx > 0`일 때 `t`는 `sliders(activeIdx)`의 `rect`로만 계산한다. 마우스가 트랙 밖으로 나가도 0~1 클램핑 덕분에 값은 양 끝에 머물고, 다른 슬라이더의 `rect`는 아예 보지 않으므로 값이 섞이지 않는다.
- `step` 스냅 뒤에도 `min(max(v, minVal), maxVal)`로 한 번 더 감싼다. `round(v/step)*step`은 `minVal`·`maxVal`이 `step`의 배수가 아니면 범위 밖 값을 만들 수 있기 때문이다. 예를 들어 `barsPerFoot`은 `minVal=2`, `maxVal=12`, `step=2`처럼 **범위 끝도 `step`의 배수로 맞춰 두면** 스냅과 클램핑이 서로 싸우지 않는다.
- 누르지 않은 채 마우스가 슬라이더 위를 지나갈 때는 `buttons(1) == 0`이라 `activeIdx`가 0으로 남는다. 그래서 호버만으로는 값이 바뀌지 않는다.
- (선택) "슬라이더 밖에서 누른 채 끌고 들어와서 잡히는 것"까지 막고 싶으면 `elseif` 줄에 클릭 엣지 조건을 하나 더 붙인다: `elseif buttons(1) == 1 && activeIdx == 0 && prevBtn == 0`. `prevBtn`은 6-3절의 직전 프레임 버튼 상태다. 그러면 **버튼이 눌린 바로 그 프레임에 히트박스 안이었던 슬라이더만** 잡힌다.
- 값이 바뀐 순간에만 따로 처리하고 싶으면(예: `barsPerFoot`이 바뀌면 발 폭 다시 계산) `if activeIdx > 0` 블록 안에서 갱신 전 값 `oldVal`과 비교하거나, 매 프레임 `val` 변화를 확인하면 된다.

### 6-3. 토글 버튼 `toggles(j)` — 클릭 엣지로 한 번에 1회만 뒤집기

토글 버튼도 슬라이더와 같은 방식으로 구조체 배열로 묶는다.

| 필드 | 뜻 | 예 |
|---|---|---|
| `name` | 버튼에 쓸 이름표 | `'Hi contrast'`, `'Step/Wiggle'` |
| `state` | 현재 상태. `0` = OFF(또는 첫 번째 값), `1` = ON, 3단이면 `0`·`1`·`2` | `1` |
| `nStates` | 상태 개수. 2단 토글은 `2`, 3단 순환(`Color`)은 `3` | `2` |
| `rect` | 버튼 박스 `[xLeft, yTop, xRight, yBottom]` | `[80, 760, 220, 804]` |

- **왜 클릭 엣지인가**: 슬라이더와 달리 토글에서 `buttons(1) == 1`만 보면, 버튼을 누르고 있는 동안 매 프레임(초당 60번) 상태가 뒤집혀 `ON→OFF→ON→OFF…`로 떨린다. 그래서 직전 프레임 버튼 상태 `prevBtn`을 저장해 두고 **`prevBtn == 0 && buttons(1) == 1`인 딱 한 프레임(0→1로 바뀐 클릭 엣지)** 에만 상태를 뒤집는다. 4절의 키보드 `prevPressed`와 똑같은 원리다.
- 3단 토글(`Color: B-Y / R-G / Gray`)은 상태가 꺼짐/켜짐이 아니라 선택지가 3개다. 같은 클릭 엣지에서 `state = mod(state + 1, 3)`로 돌리고 이름표와 색을 `state`에 맞춰 바꾼다.

```matlab
%% [토글 상태 갱신] 클릭 엣지 0→1에서만 state를 한 칸 옮긴다
prevBtn = 0;                        % 직전 프레임의 왼쪽 버튼 상태

% ── 루프 안, GetMouse 뒤에 (같은 buttons로 슬라이더 갱신과 이어서) ──
clicked = (prevBtn == 0) && (buttons(1) == 1);    % 0 → 1이 된 '그 한 프레임'

if clicked
    for j = 1:numel(toggles)
        r = toggles(j).rect;
        inBox = mx >= r(1) && mx <= r(3) && my >= r(2) && my <= r(4);
        if inBox
            toggles(j).state = mod(toggles(j).state + 1, toggles(j).nStates);
            % 2단 토글(nStates=2): 0↔1. 3단 토글(nStates=3): 0→1→2→0
        end
    end
end
prevBtn = buttons(1);               % 다음 프레임 비교용으로 저장
```

```matlab
%% [토글 그리기] 박스 + 상태 색 + 이름표
colToggleOn   = [ 60 170  90];      % ON(또는 state >= 1) 색
colToggleOff  = [105 105 105];      % OFF 색
colToggleEdge = [210 210 210];      % (선택) 테두리 색

for j = 1:numel(toggles)
    t = toggles(j);
    r = t.rect;
    if t.state ~= 0
        boxCol = colToggleOn;
    else
        boxCol = colToggleOff;
    end

    Screen('FillRect', window, boxCol, r);                 % ① 상태 색 박스
    Screen('FrameRect', window, colToggleEdge, r, 2);       % ② (선택) 테두리

    % ③ 이름표: TextBounds로 글자 폭·높이를 재서 박스 한가운데에 놓는다
    [bb, ~] = Screen('TextBounds', window, t.name);
    tx = (r(1) + r(3)) / 2 - bb(3) / 2;
    ty = (r(2) + r(4)) / 2 - bb(4) / 2;
    Screen('DrawText', window, t.name, tx, ty, white);
end
```

- 상태 색·이름표는 클릭된 다음 프레임부터 새 `state`로 그려진다(입력 → 갱신 → 그리기 → `Flip` 순서).
- `Color` 3단 토글은 `state`를 색 인덱스로 써서 이름표를 `{'Color: B-Y', 'Color: R-G', 'Color: Gray'}` 중에서 고르고, `state == 0`일 때도 켜짐 색으로 칠할지 회색으로 칠할지는 취향대로 정하면 된다.
- **Reset 버튼**은 상태를 기억하지 않는 일반(모멘터리) 버튼이라 `state`가 없다. 같은 `clicked` 변수로 `resetRect` 안을 검사해, 시작할 때 복사해 둔 기본값을 되돌려 넣으면 된다.

```matlab
% 시작할 때 한 번: slidersDefault = sliders; togglesDefault = toggles;
% Reset 버튼이 눌린 그 한 프레임에만 (prevBtn = buttons(1); 갱신 직전에):
if clicked && mx >= resetRect(1) && mx <= resetRect(3) && ...
             my >= resetRect(2) && my <= resetRect(4)
    sliders = slidersDefault;      % 모든 슬라이더 값을 기본값으로
    toggles = togglesDefault;      % 모든 토글 상태를 기본값으로
    % (옵션) 자극의 위치·방향 등도 OTView.j 원본 reset에 해당하는 값으로 되돌린다
end
```

- `slidersDefault = sliders;` 식으로 복사해 두면 구조체 배열이 값 타입이라 이후 `sliders`를 고쳐도 복사본은 그대로 남는다(백업용 별도 코드 필요 없음).
- Reset 직후에는 `prevBtn = buttons(1)`이 그대로 유지되므로 버튼을 떼기 전까지 다시 눌린 것으로 처리되지 않는다.
- 한 프레임 안의 순서는 `GetMouse` → 슬라이더 갱신(6-2) → 토글·Reset 처리(6-3) → `prevBtn = buttons(1)` → 그리기 → `Screen('Flip')`으로 잡으면 된다.

### 6-4. 전체 파라미터 설계표 (Michael Bach `OTView.j` 원본 기준)

> 아래 표는 각 과제의 슬라이더·토글·Reset을 빠짐없이 한 패널에 담을 때의 설계표다. **기본값은 OTView.j 원본 `reset`·`selectorDidChange`·`selectorShapeDidChange`에서 확인한 값**이고, **제안 범위와 `step`은 이 문서의 제안**이다. `step`은 6-1절 필드와 같은 뜻(0 연속 / 1 정수 / 2 짝수)이다.

#### Stepping feet 전체 — 슬라이더 5개

| 슬라이더 | 변수(`name`) | 기본값 | 제안 범위 | `step` | 메모 |
|---|---|---|---|---|---|
| 격자 대비 | `gratingContrast` | `0.9` (B-Y·Gray 고대비) / `0.65` (R-G) / `0.1` (저대비) | `0` ~ `0.95` | `0` | 원본은 값 입력이 아니라 `contrastHi ? contrastHiValue : 0.1`로 계산한다(아래 메모 참고) |
| 밝은 발 명도 | `lightnessFootLight` | `97` (B-Y·Gray) / `95` (R-G) | `0` ~ `100` | `1` | 색 조합을 바꾸면 원본 `selectorDidChange`가 그 조합의 기본값으로 되돌린다 |
| 어두운 발 명도 | `lightnessFootDark` | `65` (B-Y·Gray) / `30` (R-G) | `0` ~ `100` | `1` | 〃 |
| 속도 | `speed` | `2` (Step) / `1.5` (Wiggle) | `0.5` ~ `5` | `0` | 실제 속도 = `speed × 10` px/s. Step↔Wiggle 전환 때 원본은 2↔1.5로 재설정 |
| 발당 막대 수 | `barsPerFoot` | `8` (Step) / `4` (Wiggle) | `2` ~ `12` | `2` | **짝수만**(홀수면 벌레처럼 보임). `minVal`·`maxVal`을 둘 다 짝수로 맞추면 스냅이 깔끔하다 |

| 토글 | 상태 | 기본값 | 켜짐 / 꺼짐 (또는 3단) | 메모 |
|---|---|---|---|---|
| `Hi contrast` | `contrastHi` | ON | ON: `gratingContrast = contrastHiValue` (0.9 또는 0.65) / OFF: `0.1` | 원본의 체크박스. 끄면 등휘도가 깨져 착시가 사라지는 시연 |
| `Step/Wiggle` | `selectorShape` | Step(0) | Step(0): 직사각형, `feetWidth = 60` / Wiggle(1): 평행사변형, `feetWidth = 30` | 바꿀 때 원본은 `barsPerFoot` 8↔4, `speed` 2↔1.5로 재설정. 원본에 있는 5초 자동 전환(`autoShapeSwitch`)은 패널로 직접 만질 때는 빼거나 첫 클릭에 끈다 |
| `Color: B-Y` → `R-G` → `Gray` | `selector` (3단) | B-Y(0) | 0 파랑–노랑 / 1 빨강–초록 / 2 흑백 | 바꾸면 위 명도 기본값과 `contrastHiValue`가 그 조합 값으로 바뀐다. Gray(2)는 발 색도 격자 막대 색(`colorBarLight`/`colorBarDark`)을 그대로 쓴다 |
| `Reset` 버튼 | — | — | — | `contrastHi=ON`, `selector=0`(B-Y), `selectorShape=0`(Step), `feetPos=0`, `polarity=1`, `move=YES` 등 원본 `reset` 상태로 되돌린다(결과적으로 명도 97/65, `contrastHiValue=0.9`, `barsPerFoot=8`, `speed=2`) |

- **`gratingContrast` 슬라이더와 `Hi contrast` 토글의 관계**: 원본에는 `gratingContrast`를 직접 만지는 슬라이더가 없다. 원본은 토글 상태에 따라 `0.9`/`0.65` ↔ `0.1`을 오간다. 슬라이더를 추가할 거면 두 가지 중 하나로 역할을 나누는 게 자연스럽다 — ① 슬라이더 값을 `contrastHiValue` 자리에 연결한다(대비를 0~0.95 안에서 자유롭게, `Hi contrast`는 `0.1` ↔ "슬라이더 값"을 오가는 스위치), ② `gratingContrast` 슬라이더를 최종 격자 대비의 단일 진실원으로 두고 `Hi contrast` 토글은 그 값을 바꿀 때만 쓰는 단축키처럼 둔다. 이때도 "대비를 0.1 근처로 낮추면 착시가 사라진다"는 5절 관찰은 그대로 유효하다.
- **색 조합을 바꿀 때의 기본값 재설정**: 원본 `selectorDidChange`가 B-Y·Gray면 밝은 발 97·어두운 발 65·`contrastHiValue` 0.9, R-G면 95·30·0.65로 되돌린다. 슬라이더로 명도를 따로 만져 둔 뒤 색을 바꾸면 그 값이 덮어써진다는 점을 발표 중에 기억해 둔다.

#### Mainz-Linez 전체 — 슬라이더 7개

| 슬라이더 | 변수(`name`) | 기본값 | 제안 범위 | `step` | 메모 |
|---|---|---|---|---|---|
| 속도 | `speed` | `60` | `20` ~ `120` | `0` | `ballPos = size · sin((speed/60)·t)`. `60`이면 한 왕복 약 6.28초 |
| 각도 | `angle` | `90` | `0` ~ `180` | `1` | `90`이면 세로선 6개·검은 X 3개가 세로로 배열된다 |
| 진폭 | `amplitude` | `20` | `0` ~ `60` | `0` | `0`이면 `d = amplitude · sin(...)`가 0이라 선이 곧은 직선이 된다 |
| 주기 | `period` | `2 · round(xm/5)` (예: `xm = 400` → `160`) | `40` ~ `320` | `2` | 기본값이 짝수(`2 × 정수`)라 짝수 스냅이 자연스럽다. 화면 폭에 따라 기본값이 달라진다 |
| 공 반지름 | `radius` | `15` | `4` ~ `40` | `1` | 검은 X 표시 크기 기준(`radius * 0.5 / √2`)으로도 쓰인다 |
| 선 굵기 | `lineWidth` | `5` | `1` ~ `20` | `1` | `Screen('DrawLines', window, xy, lineWidth, color)`에 그대로 전달 |
| 공 오프셋 | `offset` | `0` | `-40` ~ `40` | `1` | `0`이 아니면 공 궤적이 선의 물결에서 어긋나 착시가 사라진다(5절에서 가장 인상적인 슬라이더) |

| 토글 | 상태 | 기본값 | ON / OFF | 메모 |
|---|---|---|---|---|
| `Lines` | `isLineVisible` | ON | ON: 흰 사인파 선 6개 표시 / OFF: 선을 숨김 → 빨간 공 6개만 남아 모두 직선 왕복하는 게 그대로 보인다 | 원본에서는 Space·화살표 키가 이 토글을 한다 |
| `Balls front` | `isBallsFront` | ON | ON: 선 먼저 → 공 나중(공이 선 앞) / OFF: 공 먼저 → 선 나중(선이 공 앞) | 원본에서는 `B` 키. 그리기 호출 순서만 바꾼다(나중에 그린 게 위) |
| `Reset` 버튼 | — | — | — | `speed=60`, `angle=90`, `amplitude=20`, `period=2·round(xm/5)`, `radius=15`, `lineWidth=5`, `offset=0`, `isLineVisible=YES`, `isBallsFront=YES`, `colorLines=흰색`, `colorBall=빨강`, `size=xm·0.8` 등 원본 `reset` 상태로 되돌린다 |

- Mainz-Linez는 원본에 슬라이더·토글 GUI가 따로 없고 키보드(Space: 선 보이기, B: 공/선 앞뒤)와 후대에 추가된 `offset` 컨트롤이 전부다. 그래서 `Lines`·`Balls front`를 토글로 올리는 것은 키보드 동작을 마우스 패널로 옮기는 것과 같다(참고자료 ② 6절·9-7절).
- `period`와 `size`는 `xm`(무대 가로 절반)에서 나오는 파생값이다. 6-5절처럼 자극 영역을 줄여 배치하면 `xm`도 자극 영역 기준으로 다시 잡고, Reset 기본값 `period`도 그 `xm`으로 계산되게 둔다.

### 6-5. 화면 레이아웃 팁 — 슬라이더·버튼이 자극을 가리지 않게

컨트롤을 자극 위에 그냥 얹으면 격자 막대·선·공 위에 슬라이더가 걸려 착시 자체가 깨진다. 가장 깔끔한 방법은 화면을 **자극 영역**과 **컨트롤 패널 영역**으로 미리 나눠 두고, 두 영역이 서로의 좌표를 침범하지 않게 처음부터 계산해 두는 것이다.

```
┌───────────────────────────────────────────────────────┐
│                                                       │
│                   자극 영역 (stimRect)                 │  ← 착시 자극은 이 안에서만
│                                                       │
├───────────────────────────────────────────────────────┤
│  speed: 2.0     bars/foot: 8      amplitude: 20       │  ← 하단 패널 (panelTop ~ screenH)
│  ━━━━━━●━━━━━   ━━━━●━━━━━━━━━   ━━━●━━━━━━━━━━━     │
│  [Hi contrast] [Step/Wiggle] [Color: B-Y]   [Reset]   │
└───────────────────────────────────────────────────────┘
```

- **하단 패널(두 과제 모두 무난, 특히 Stepping feet)**: `panelTop = round(screenH * 0.72)` 정도로 자극 영역을 `[0, 0, screenW, panelTop]`으로 자르고, 컨트롤은 `panelTop ~ screenH`(화면 아래 28% 안팎, 예: 1080 px 기준 약 300 px)에 몰아넣는다. Stepping feet는 격자가 원래 화면 전체 높이를 채우는 그림이므로, 막대를 그리는 `FillRect`의 아래쪽 y를 `panelTop`으로 잘라 주고(발의 이동 범위도 자극 영역 폭 기준으로), 패널 위에는 배경과 구분되는 살짝 어두운(또는 밝은) 판을 한 장 깔아 주면 시각적으로도 분리된다.
- **우측 패널(Mainz-Linez에 잘 맞음)**: 무대가 가운데 정사각형에 가깝게 배치되는 Mainz-Linez는 `panelLeft = round(screenW * 0.70)`으로 오른쪽 30%를 패널로 쓰고 자극 무대의 중심을 왼쪽 영역의 중앙으로 옮기는 편이 자연스럽다. 이때 `xm`은 전체 화면 폭 절반이 아니라 자극 영역 폭의 절반을 쓰고, `size = xm * 0.8`도 그 `xm`으로 계산한다.
- **줄 간격·크기 기준**: 슬라이더 트랙은 폭 300~400 px, 두께 8 px, 세로 간격 64~72 px(라벨을 트랙 위 34 px에 두므로). 토글 박스는 120~150 × 44 px, 박스 사이 간격 12~16 px. 슬라이더 히트박스(위아래 ±18 px)가 서로 겹치지 않게 줄 간격을 50 px 이상 둔다.
- **그리기 순서**: 매 프레임 `배경(FillRect)` → 자극(자극 영역 안) → 패널(판·슬라이더·토글·Reset) → `Screen('Flip')`. 패널을 나중에 그리니 자극 위에 덮여 보이지 않고, 각 영역은 겹치지 않아 서로 가리지 않는다.
- **입력·커서**: 패널이 떠 있는 동안 `ShowCursor('Arrow', window)`로 커서를 보이게 하면 되고, `RestrictKeysForKbCheck(escKey)` + `KbCheck`의 ESC 종료는 슬라이더를 만지는 중에도 그대로 동작한다(마우스와 키보드는 서로 독립). 패널을 끄고 순수 자극만 보여 주고 싶으면 패널 그리기·입력 갱신만 `if showPanel, ... end`로 감싸면 된다.
- **자극 색과 UI 색을 구분**: 배경 회색(`white/2`) 위에서 `colTrack=[70 70 70]`, `colHandle=[235 235 235]`, `colToggleOff=[105 105 105]`, `colToggleOn=[60 170 90]` 정도면 자극(격자 흑백·노랑/파랑·빨강/초록 등)과 헷갈리지 않는다. Stepping feet의 흑백 모드(Gray)에서는 자극과 같은 흰/검을 UI 색으로 쓰지 않는다.
