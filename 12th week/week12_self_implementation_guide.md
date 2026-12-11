# 12주차 사인파 격자(Sine-wave Grating) 자극: 스스로 구현하기

- **과제 마감:** 2026-12-15 (화)
- **작업용 파일 구성 (`12th week/`):**
  - `12th week/week12_windows.m` — Windows 전용 스타터 (`Boilerplate_Windows.m` 기반)
  - `12th week/week12_intelmac.m` — Intel Mac 전용 스타터 (`Boilerplate_IntelMac.m` 기반)
  - `12th week/week12_crossos.m` — Intel Mac·Windows 겸용 스타터 (`Boilerplate_CrossOS.m` 기반)
  - `12th week/week12_pseudocode_hint.m` — 실행 코드 없이 주석(`%`)으로만 정리한 단계별 수도코드·참고 위치 힌트
  - `12th week/week_12_jukang.m` — 처음부터 직접 작성할 때 쓰는 빈 파일(0 bytes)
  - `12th week/jukang_12.m` — 기존 Cross-OS 스타터 메모 파일

이 문서는 완성 코드를 그대로 옮겨 적는 답안이 아니라, **과제 요구사항과 구현 선택을 구분**하고 공식 Psychtoolbox 데모와 기존 본인 코드에서 필요한 조각만 찾아 **가장 짧고 직관적으로 구현**하도록 돕는 가이드입니다. 수업 자료나 담당자 안내가 아래 추론과 다르면 수업 안내를 우선하세요.

> **주석 작성 원칙:** MATLAB 코드 주석에는 각 줄의 역할과 선택 이유만 짧게 적습니다. 발표 대본이나 암기용 구술 문장은 넣지 않고, 아래 [4-2. “내 말로 설명할 수 있나?”](#4-2-내-말로-설명할-수-있나-구술-자가-점검)를 보며 본인 말로 설명할 수 있게 정리합니다.

---

## 오늘 우선할 구현 기준

12주차 과제는 이미 `12th week/jukang_12.m`에 OS 분기·창 열기·키보드 대기·안전 종료가 들어 있으므로, **과잉 방어나 복잡한 셰이더 없이 가장 짧은 3단계 흐름**으로 푸는 것을 기본으로 합니다.

1. `12th week/jukang_12.m`의 기존 뼈대(`gray = white / 2`, `BlendFunction`, `SPACE`/`ESC` 종료, `try/catch`)를 그대로 유지합니다.
2. **1번(사각형 격자):** `meshgrid` + `cos` 한 줄로 흑백 줄무늬 행렬을 만들고 → `Screen('MakeTexture')`로 올린 뒤 → `Screen('DrawTexture')`의 **6번째 인자(`rotationAngle`)**로 약 20도 기울여 그립니다.
3. **2번(원형 격자):** 1번 행렬을 복사한 뒤 **원 바깥 픽셀만 `gray`로 덮는 1줄**(`gratingCircle(x.^2 + y.^2 > r^2) = gray;`)을 추가하고, 1번과 똑같이 `MakeTexture` + `DrawTexture(..., angle)`로 회전 제시합니다.
4. 알파 마스크(`cat(3, ...)`)나 가우시안 Gabor는 배경이 단색 회색이 아니거나 경계가 부드럽게 번지는 자극이 필요할 때 선택하는 **비교 대안**으로 남겨 둡니다.

---

## 1. 과제 요구사항과 모호한 지점(해석·선택지)

`12th week/jukang_12.m` 상단에 정리된 12주차 과제 요구사항은 두 가지입니다.

1. **기울어진 사각형 사인파 격자(Sine-wave Grating):** 약 20도 기울어진 정사각형 사인파 격자 구현
2. **기울어진 원형 사인파 격자:** 약 20도 기울어진 원형 사인파 격자(하드 엣지 원형) 구현

### 1-1. 확인된 조건 vs 아직 정해지지 않은 구현 선택

| 구분 | 내용 |
|---|---|
| **확인된 요구사항** | ① 정사각형 사인파 격자(약 20도 회전), ② 원형 사인파 격자(약 20도 회전, 하드 엣지 원형 기준) |
| **아직 정해지지 않은 항목 (구현 선택)** | 자극 크기(px), 공간 주파수(줄무늬 굵기·개수), 대비(contrast), 위상(phase), 기울기 방향(`+20` 시계 vs `-20` 반시계), 두 자극을 한 화면에 나란히 띄울지 키 입력으로 순서대로 띄울지, 이미지 파일(`PNG`) 저장 여부 |

### 1-2. 모호한 지점별 해석과 선택지

| 모호한 지점 | 선택지 A (기본 추천) | 선택지 B (대안) | 선택 기준 |
|---|---|---|---|
| **원형 경계 모양** | **하드 엣지 원형:** 원 안은 격자, 원 밖은 배경 회색으로 경계가 칼같이 잘림 | **가우시안 Gabor:** 가우시안 함수(`exp(...)`)를 곱해 가장자리가 회색으로 부드럽게 녹아듦 | 과제 메모에 하드 엣지 원형으로 정리되어 있으므로 기본은 **하드 엣지**. 참고 그림의 테두리가 흐릿하게 사라지는 모양이면 Gabor로 전환 |
| **1번·2번 제시 방식** | **한 화면 좌우 비교:** 왼쪽에 사각형, 오른쪽에 원형을 동시에 띄워 한눈에 비교 | **키 입력 순차 제시:** 1번 사각형을 중앙에 표시 → `SPACE` → 2번 원형을 중앙에 표시 → `SPACE`/`ESC` 종료 | 한 번에 차이를 보여 주기 좋으면 **좌우 비교**, 각각 정중앙에서 크게 보고 싶으면 **순차 제시** |
| **사각형의 “기울어짐” 의미** | **사각형 틀째 20도 회전:** `DrawTexture`의 6번째 인자 `angle` 사용 → 외곽선과 줄무늬가 함께 기울어짐 | **틀은 수평, 내부 줄무늬만 20도 회전:** 좌표 수식 `x*cosd(a) + y*sind(a)`로 행렬 자체를 기울임 | 과제 문구가 “기울어진 사각형 격자”이므로 **틀째 회전(`DrawTexture`)**이 직관적. 외곽선이 수평이어야 한다면 수식 회전 선택 |
| **20도의 방향(부호)** | **`+20`도:** PTB `DrawTexture` 기준 시계 방향 회전 (세로 줄무늬 상단이 오른쪽으로 기울어짐) | **`-20`도:** 반시계 방향 회전 (세로 줄무늬 상단이 왼쪽으로 기울어짐) | 참고 그림과 기울기 방향이 반대면 숫자 부호(`+20` ↔ `-20`)만 바꾸면 즉시 일치 |
| **정지 vs 움직임(Drifting) & 저장** | **정지 자극 화면 표시만:** `Flip` 한 번으로 표시하고 `SPACE`/`ESC`로 종료 | **움직이는 격자(`while` 루프)** 또는 **PNG 저장(`GetImage`+`imwrite`)** | 별도 요구가 없으면 정지 자극이 최소 구현. 캡처 제출이 필요하면 11주차 저장 블록만 뒤에 붙임 |

---

## 2. 어디서 무엇을 찾을 수 있나? (공식 PTB 데모 + 내 레포 맵)

새 문법을 처음부터 검색하지 않도록 **공식 Psychtoolbox 데모**와 **이미 본인 레포에 있는 코드** 중 딱 필요한 위치만 정리했습니다.

### 2-1. 공식 Psychtoolbox `PsychDemos` / `PsychTutorials` 맵

MATLAB 명령창에서 아래 `edit` 명령을 치면 공식 데모 파일이 바로 열립니다. **전체를 베끼지 말고 “어디를 볼지” 칸만 골라 읽으세요.**

| 공식 파일 | MATLAB에서 바로 열기 | 딱 어디를 보면 되는가 (핵심 포인트) | 이번 과제에서 건너뛸 부분 |
|---|---|---|---|
| `PsychDemos/DriftDemo2.m` | `edit DriftDemo2` | ① `meshgrid` + `cos(f*x)`로 사인파 행렬 생성<br>② `gray + inc * cos(...)`로 0~255 밝기 변환<br>③ `Screen('MakeTexture')`로 텍스처 등록<br>④ `Screen('DrawTexture', ..., angle)` 회전 인자 | 움직이는(drifting) `while` 애니메이션 루프, 2층 텍스처(`masktex`) 중첩 구조 |
| `PsychDemos/GratingDemo.m` | `edit GratingDemo` | 사인파 격자 수식(`cos`)과 `white`/`black`/`gray`/`inc`를 이용해 명암을 맞추는 가장 단순한 계산식 | 여러 프레임을 배열에 미리 만들어 돌리는 구식 애니메이션 루프 |
| `PsychTutorials/AlphaImageTutorial.m` | `edit AlphaImageTutorial` | **2번 대안(알파 마스크)이 필요할 때만 참고:** `BlendFunction`과 알파 채널(0=투명, 255=불투명)로 도형 바깥을 투명하게 만드는 원리 | 외부 이미지 파일 투명도 합성 예제 전체 |
| `PsychDemos/ProceduralGaborDemo.m` *(선택 구경용)* | `edit ProceduralGaborDemo` | GPU 셰이더로 Gabor를 빠르게 그리는 방식이 있다는 개념만 구경 | `CreateProceduralGabor` 및 셰이더 파이프라인 (12주차 기본 구현에는 과함) |

- **공식 함수 도움말 확인:** MATLAB 명령창에서 `Screen MakeTexture?`, `Screen DrawTexture?`를 입력하면 인자 순서를 바로 확인할 수 있습니다. 특히 `DrawTexture`는 **`Screen('DrawTexture', window, tex, sourceRect, destinationRect, rotationAngle)`** 순서이므로 4번째 `sourceRect`를 비울 때 반드시 `[]`를 넣어야 6번째가 회전 각도가 됩니다.

### 2-2. 내 레포(`Matlab_study_KNU`)에서 그대로 가져다 쓸 부분

| 로컬 파일 경로 | 확인한 위치 / 역할 | 12주차에서 가져다 쓸 내용 |
|---|---|---|
| `12th week/week12_windows.m`<br>`12th week/week12_intelmac.m`<br>`12th week/week12_crossos.m` | OS별 스타터 (`Boilerplate_Windows` / `IntelMac` / `CrossOS` 기반, `PsychDefaultSetup(1)` + `TODO` + 안전 종료) | 환경에 맞는 스타터를 골라 `TODO` 영역만 채워 바로 실행. 처음부터 직접 쳐 보고 싶으면 빈 파일 `12th week/week_12_jukang.m` 사용 |
| `12th week/week12_pseudocode_hint.m` | 실행 코드가 전혀 없는 순수 주석(`%`) 수도코드 + 단계별 `[참고 위치]`(본인 기존 코드 줄 번호·공식 PsychDemos) 힌트 | 답안을 보지 않고 단계별 흐름과 참고 파일 위치만 보며 직접 구현할 때 옆에 띄워 두고 사용 |
| `12th week/jukang_12.m` | L1–68(환경·창·색상·키 설정), L69–74(`TODO`), L76–98(종료 대기·`try/catch`) | 기존 Cross-OS 스타터·과제 메모 파일. 앞뒤 뼈대는 그대로 두고 L69–74 `TODO` 영역에 격자 코드를 채워도 됨 |
| `10th week/week10_Jukang.m` | L58–59(`CenterRectOnPoint`, `MakeTexture`), L84–85·L106(`DrawTexture`) | 본인이 이미 써 본 **텍스처 생성 + 위치 사각형 배치** 패턴 그대로 재사용 (12주차는 여기에 6번째 인자 `angle`만 추가) |
| `11th week/jukang_11.m` | L90(`meshgrid`), L101(`(x).^2 + (y).^2 <= radius^2`), L143–152(`Flip(...,1)`→`GetImage`→`imwrite`) | **원형 거리 제곱 판정 공식**을 그대로 재사용. 추후 PNG 저장이 필요해지면 L143–152 저장 흐름도 재사용 가능 |
| `boilerplate/Boilerplate_CrossOS.m` | Cross-OS 기본 템플릿 (`jukang_12.m`의 원본 뼈대) | 시행 루프·CSV 기록이 필요한 실험 과제용 템플릿. 12주차 정지 자극 과제에서는 시행 루프나 CSV를 넣지 않음 |
| `demo/` 폴더 | `Color_discrimination.m`, `color_table_demo.m`, `flanker_PsychImaging.m`, `flanker_Screen.m` | 모두 `PsychImaging`/색상 LUT/플랭커 예제이며 **격자(Grating) 로컬 데모는 없음.** 격자는 위 `edit DriftDemo2` / `edit GratingDemo`로 바로 확인 |

---

## 3. 가장 짧고 직관적인 MATLAB 구현 흐름과 대안 비교

`12th week/jukang_12.m` 및 OS별 스타터(`week12_*.m`)에는 이미 `window`, `white`, `black`, `gray = white / 2`, `centerX`, `centerY`, `BlendFunction`이 준비되어 있습니다. 아래 조각들은 모두 `TODO` 자리에 바로 이어지는 흐름입니다.

#### 변수명 의미 & 쉬운 대체 이름 고르기

MATLAB 변수명은 아래 이름에 고정할 필요가 없습니다. 같은 역할만 일관되게 맞추면 동작은 100% 같으므로, **본인이 가장 기억하기 쉬운 이름**으로 바꿔 써도 됩니다.

| 가이드 기본 이름 | 무슨 뜻인가 (역할) | 쉬운 대체 이름 예시 (자유 선택) |
|---|---|---|
| `stimSize` | 정사각형 격자 한 변의 길이(px) | `boxSize`, `gratingSize`, `patchSize` |
| `halfSize` | 중심에서 끝까지의 반지름 (`stimSize / 2`, px) | `radius`, `halfLen`, `r` |
| `pixelsPerCycle` | 흰줄 1개 + 검은줄 1개(= 1주기)의 폭(px) | `cyclePx`, `stripeWidth`, `wavePx` |
| `angle` | 자극을 회전시킬 각도(도, 양수=시계 방향) | `tiltDeg`, `rotAngle`, `deg` |
| `inc` | 회색 중심에서 흰색/검정으로 변하는 최대 밝기 진폭 (`white - gray`) | `amp`, `halfRange`, `contrastAmp` |
| `x`, `y` | 중심 `(0, 0)` 기준 각 픽셀의 가로(`x`)·세로(`y`) 좌표 행렬 | `gridX` / `gridY`, `coordX` / `coordY`, `dx` / `dy` |
| `gratingSquare` | 1번 정사각형 사인파 밝기 행렬 (0~255 숫자표) | `sqImg`, `squareMat`, `sqGrating` |
| `gratingCircle` | 2번 원형 사인파 밝기 행렬 (원 바깥을 `gray`로 덮은 숫자표) | `cirImg`, `circleMat`, `cirGrating` |
| `texSquare` / `texCircle` | 밝기 행렬을 GPU에 올려 `DrawTexture`에 넘기는 텍스처 번호 | `sqTex` / `cirTex`, `squareTex` / `circleTex` |
| `rectSquare` / `rectCircle` | 각 자극을 화면에 배치할 위치 사각형 `[좌, 상, 우, 하]` | `sqRect` / `cirRect`, `squarePos` / `circlePos` |

### 3-1. 1번: 기울어진 사각형 사인파 격자 (핵심 4단계)

```matlab
% 1) 자극 파라미터 설정 (모두 직관적으로 조절 가능한 구현 선택값)
stimSize       = 300;          % 정사각형 격자 한 변의 크기 (px)
halfSize       = stimSize / 2; % 중심에서 끝까지의 반지름 (150 px)
pixelsPerCycle = 40;           % 흰줄+검은줄 1주기(1세트)가 차지하는 폭 (px)
angle          = 20;           % 회전 각도 (도, 시계 방향; 반대 방향이면 -20)
inc            = white - gray; % 회색 중심에서 밝아지고 어두워지는 최대 밝기 진폭

% 2) 중심이 (0, 0)인 2차원 좌표 행렬 생성
[x, y] = meshgrid(-halfSize:halfSize, -halfSize:halfSize); % 각 픽셀의 가로(x)·세로(y) 좌표 행렬

% 3) 사인파(코사인) 밝기 행렬 생성: -1~+1 값을 black(0)~white(255)로 변환
gratingSquare = gray + inc * cos(2 * pi * x / pixelsPerCycle); % 사각형 격자 밝기 행렬 (0~255)

% 4) GPU 텍스처 등록 및 위치 지정 후 6번째 인자(angle)로 회전해서 그리기
texSquare  = Screen('MakeTexture', window, gratingSquare);                     % 사각형 GPU 텍스처 번호
rectSquare = CenterRectOnPoint([0, 0, stimSize, stimSize], centerX, centerY);  % 화면에 그릴 위치 사각형 [좌, 상, 우, 하]
Screen('DrawTexture', window, texSquare, [], rectSquare, angle);               % 6번째 인자(angle)로 회전해 그리기
```

- **왜 `cos`와 `2 * pi * x / pixelsPerCycle`인가?**
  - `x`가 `pixelsPerCycle`(예: 40 px)만큼 움직일 때 각도가 정확히 `2*pi`(한 바퀴) 돌므로, **“한 주기가 몇 픽셀인가”**를 숫자로 바로 조절할 수 있습니다.
  - `cos(0) = 1`이라 정중앙(`x = 0`)을 기준으로 좌우 대칭인 밝은 줄무늬가 깔끔하게 놓입니다. (`sin`을 쓰면 중앙이 회색 경계가 됩니다.)
  - `cos(...)`는 항상 `-1`에서 `+1` 사이이므로, `gray + inc * cos(...)`를 계산하면 자동으로 `black(0)` ~ `white(255)` 범위의 흑백 줄무늬가 됩니다.
- **왜 `-halfSize:halfSize`인가?**
  - `0`을 정중앙에 두어 좌우·상하 대칭을 맞추기 위함입니다. (실제 행렬 크기는 `2*halfSize + 1`, 즉 `301×301`이지만 `DrawTexture`가 `rectSquare`에 깔끔하게 맞춰 그리며, `2*halfSize + 1`이 거슬리면 `stimSize = size(gratingSquare, 1)`로 맞춰도 됩니다.)
- **`DrawTexture` 인자 번호 확인:**
  - `1`: `'DrawTexture'`, `2`: `window`, `3`: `texSquare`, `4`: `sourceRect`(`[]` = 전체 사용), `5`: `destinationRect`(`rectSquare`), `6`: `rotationAngle`(`angle`)

---

### 3-2. 2번: 기울어진 원형 사인파 격자 — 1줄 방식 vs 알파 마스크 방식

1번에서 만든 `gratingSquare`, `x`, `y`, `halfSize`를 그대로 이어받습니다.

#### 방법 A (기본 추천): 원 바깥만 `gray`로 덮는 1줄 방식

```matlab
gratingCircle = gratingSquare;                                                 % 원형 격자 밝기 행렬 (사각형 행렬 복사)
gratingCircle(x.^2 + y.^2 > halfSize^2) = gray;                                % 반지름 바깥 픽셀을 배경 회색으로 덮기

texCircle  = Screen('MakeTexture', window, gratingCircle);                     % 원형 GPU 텍스처 번호
rectCircle = CenterRectOnPoint([0, 0, stimSize, stimSize], centerX, centerY);  % 화면에 그릴 원형 위치 사각형
Screen('DrawTexture', window, texCircle, [], rectCircle, angle);               % 1번과 동일하게 angle만큼 회전해 그리기
```

- **원리:** 11주차 `jukang_11.m`의 원형 거리 제곱 공식(`x.^2 + y.^2`)과 똑같습니다. 중심 `(0, 0)`에서 반지름 `halfSize`보다 먼 픽셀(`> halfSize^2`)을 화면 배경색과 같은 `gray`로 덮어 버립니다.
- **장점:** 단 **1줄**로 끝나며, 알파 채널이나 3차원 행렬(`cat`)을 설명할 필요가 없습니다. 원 바깥이 이미 배경색(`gray`)이므로 `DrawTexture(..., angle)`로 회전해도 모서리가 눈에 띄지 않습니다.
- **주의할 한계:** 화면 배경이 단색 `gray`가 아니거나, 원형 격자 두 개를 서로 가깝게 겹쳐 그리면 원 바깥의 회색 모서리가 뒤쪽 자극을 가릴 수 있습니다. (현재 과제처럼 단색 회색 배경에 단독/나란히 배치할 때는 전혀 문제없습니다.)

#### 방법 B (비교 대안): 2채널 알파 마스크 방식 (`MakeTexture` + `BlendFunction`)

배경색이 바뀌거나 자극이 겹쳐도 원 바깥을 **완전 투명**하게 만들고 싶을 때 쓰는 방식입니다. (`jukang_12.m` L55에 `Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA')`가 이미 켜져 있어 추가 설정 없이 동작합니다.)

```matlab
% 알파 채널 생성: 원 안은 불투명(white=255), 원 밖은 투명(0)
alphaMask = zeros(size(x));                                                    % 픽셀별 투명도 행렬 (0=완전 투명)
alphaMask(x.^2 + y.^2 <= halfSize^2) = white;                                  % 원 안쪽 픽셀만 불투명(255)으로 설정

% 3번째 차원으로 [밝기, 투명도] 2장 합치기 (H x W x 2 행렬)
gratingCircleAlpha = cat(3, gratingSquare, alphaMask);                         % 밝기+투명도 2채널 원형 행렬

texCircle  = Screen('MakeTexture', window, gratingCircleAlpha);                % 알파 포함 원형 GPU 텍스처 번호
rectCircle = CenterRectOnPoint([0, 0, stimSize, stimSize], centerX, centerY);  % 화면에 그릴 원형 위치 사각형
Screen('DrawTexture', window, texCircle, [], rectCircle, angle);               % angle만큼 회전해 그리기
```

- **참고 — 만약 가우시안 Gabor가 필요하다면?**
  - 방법 A 기준으로는 `envelope = exp(-(x.^2 + y.^2) / (2 * sigma^2));`를 만든 뒤 `gratingGabor = gray + inc * cos(...) .* envelope;` 한 줄이면 가장자리가 회색으로 부드럽게 사라지는 Gabor가 됩니다.
  - 방법 B 기준으로는 `alphaMask = white * envelope;`로 바꾸면 투명도로 부드럽게 사라집니다.

---

### 3-3. 두 자극을 화면에 보여 주는 2가지 배치 흐름

| 배치 방식 | 코드 구조 요약 | 장점 |
|---|---|---|
| **① 한 화면 좌우 비교 제시** | `offset = stimSize * 0.75;`<br>`rectSquare = CenterRectOnPoint([0,0,stimSize,stimSize], centerX - offset, centerY);`<br>`rectCircle = CenterRectOnPoint([0,0,stimSize,stimSize], centerX + offset, centerY);`<br>두 `DrawTexture` 호출 → `Screen('Flip', window);` 한 번 → `SPACE`/`ESC` 종료 | 1번(사각형)과 2번(원형)의 차이를 한눈에 비교 가능. 대기 루프가 1번뿐이라 코드가 가장 짧음 |
| **② 키 입력(`SPACE`) 순차 제시** | 1번 `DrawTexture`(정중앙) → `Flip` → `SPACE`/`ESC` 대기 (`ESC`면 `error`로 즉시 중단, `SPACE`면 다음으로) → 2번 `DrawTexture`(정중앙) → `Flip` → `SPACE`/`ESC` 종료 | 각 자극을 화면 정중앙에서 크게 단독으로 확인 가능 |

- **종료 전 텍스처 정리:** `sca`가 창과 텍스처를 함께 닫아 주지만, 정상 종료 직전에 `Screen('Close', [texSquare, texCircle]);`를 한 줄 넣으면 GPU 메모리를 명시적으로 정리하는 좋은 습관이 됩니다.

---

### 3-4. 구현 방법 한눈에 비교표

| 방법 | 코드 길이·난이도 | 장점 | 주의점 / 한계 | 언제 선택하나 |
|---|---|---|---|---|
| **원 바깥 `gray` 덮기 + `DrawTexture` 회전** *(기본 추천)* | 가장 짧음 (핵심 1줄 추가) | 11주차 원형 공식을 그대로 재사용. 2차원 행렬만 다뤄 구술 설명이 가장 쉬움 | 배경색이 `gray`가 아니거나 자극이 서로 겹치면 원 바깥 회색 사각형이 보임 | **12주차 기본 구현** (단색 회색 배경 + 하드 엣지 원형) |
| **2채널 알파 마스크 (`cat(3, ...)`) + `DrawTexture` 회전** | 중간 (행렬 2장 결합) | 원 바깥이 진짜 투명(alpha=0)이라 배경색이 바뀌거나 자극이 겹쳐도 깔끔함 | 3차원 행렬(`H×W×2`)과 `BlendFunction` 원리를 함께 설명해야 함 | 배경이 단색이 아니거나 알파 마스킹을 직접 연습하고 싶을 때 |
| **가우시안 Gabor (`exp(...)` 곱셈)** | 중간 (표준편차 `sigma` 추가) | 인지신경과학 실험에서 표준적으로 쓰는 부드러운 경계 자극 | 경계가 흐려져 “하드 엣지 원형”과는 외관이 다름 | 수업/참고 그림이 경계가 흐릿하게 사라지는 Gabor일 때 |
| **수식 회전 (`x*cosd(a) + y*sind(a)`)** | 짧음 (좌표 1줄 추가) | 사각형 틀은 수평 유지, 내부 줄무늬만 회전 | **사각형 외곽선이 기울어지지 않음** → 1번 “기울어진 사각형”과 다를 수 있음 | 사각형 테두리는 반듯하고 안의 줄무늬만 기울어야 할 때 |

---

## 4. `jukang_12.m` TODO 채우기 단계 & 구술 자가 점검

### 4-1. `12th week/jukang_12.m` TODO 채우기 5단계

1. **파라미터 정하기:** `stimSize`, `halfSize`, `pixelsPerCycle`, `angle`, `inc` 5개 변수만 먼저 선언합니다.
2. **1번 사각형 행렬·텍스처 만들기:** `meshgrid(-halfSize:halfSize, -halfSize:halfSize)` → `gratingSquare = gray + inc * cos(...)` → `texSquare = Screen('MakeTexture', ...)`.
3. **2번 원형 행렬·텍스처 만들기:** `gratingCircle = gratingSquare;` → `gratingCircle(x.^2 + y.^2 > halfSize^2) = gray;` → `texCircle = Screen('MakeTexture', ...)`.
4. **배치 방식 정해 그리기 & `Flip`:** 좌우 비교 또는 순차 제시 중 하나를 선택해 `Screen('DrawTexture', window, tex, [], rect, angle)`로 그리고 `Screen('Flip', window)`로 표시합니다. (필요 시 화면 하단에 짧은 안내 문구 추가)
5. **기존 종료 대기 연결 및 텍스처 닫기:** 이미 있는 `SPACE`/`ESC` `while` 루프와 `try/catch`를 그대로 유지하고, 종료 전 `Screen('Close', [texSquare, texCircle]);`를 추가합니다.

### 4-2. “내 말로 설명할 수 있나?” 구술 자가 점검

발표 문장을 외우지 말고, 아래 질문에 **각 1문장으로 이유(Why)**를 바로 말할 수 있는지 점검해 보세요.

| 코드 선택 | 다르게 하면 생기는 변화 | 스스로 확인할 질문 |
|---|---|---|
| `cos(2 * pi * x / pixelsPerCycle)` | `2 * pi`가 빠지거나 분모가 없으면 줄무늬 주기가 픽셀 단위로 직관적이지 않음 | `pixelsPerCycle`을 40에서 20으로 줄이면 줄무늬가 어떻게 변하는가? |
| `gray + inc * cos(...)` | `cos` 결과(`-1~+1`)를 그대로 넣으면 0~255 체계에서 거의 검은 화면이 됨 | 왜 `gray`를 더하고 `inc(= white - gray)`를 곱하는가? |
| `DrawTexture`의 6번째 인자 `angle` | 4번째 `sourceRect` 자리에 `[]`를 빼먹으면 인자가 밀려 오류나 이상한 출력이 생김 | 수식 회전 대신 `DrawTexture(..., angle)`을 선택한 이유는 무엇인가? |
| `gratingCircle(x.^2 + y.^2 > halfSize^2) = gray;` | 점(`.`)을 빼면 행렬 곱셈이 되어 의도와 다르게 계산되거나 에러가 남 | 원 안/밖을 왜 이 식으로 판정하며, 배경이 회색이 아닐 때는 어떤 한계가 있는가? |
| `angle = 20` vs `-20` | 줄무늬와 사각형이 반대 방향으로 기울어짐 | PTB에서 양수 각도(`+20`)는 어느 방향 회전인가? |
| `try/catch`와 `Priority(0)`, `RestrictKeysForKbCheck([])`, `sca` | 에러나 ESC 중단 뒤 창·커서·키 잠금이 풀리지 않을 수 있음 | 정상 종료와 오류 종료에서 어떤 자원을 원복하는가? |

---

## 5. 직접 확인할 체크리스트 & 확인이 필요한 항목

### 5-1. 직접 확인할 체크리스트

- [ ] `12th week/jukang_12.m`의 기존 OS 분기, `PsychDefaultSetup(1)`, `try/catch` 안전 복구 구조를 유지했다.
- [ ] 1번 자극이 **외곽선까지 약 20도 기울어진 정사각형 사인파 격자**로 보이는지 확인했다.
- [ ] 2번 자극이 **약 20도 기울어진 원형 사인파 격자(하드 엣지)**로 보이고, 원 바깥 모서리가 배경 회색과 이질감 없이 섞이는지 확인했다.
- [ ] 줄무늬의 대비(가장 밝은 부분=흰색, 가장 어두운 부분=검정, 평균=회색)와 줄무늬 굵기(`pixelsPerCycle`)가 의도한 대로 보이는지 확인했다.
- [ ] 순차 제시를 선택했다면 1번 화면에서도 `ESC`로 즉시 안전 종료되는지 확인했다.
- [ ] 정상 종료(`SPACE`)와 중단(`ESC`) 후 커서·키 입력·창이 정상 복구되는지 확인했다.
- [ ] **MATLAB GUI/PTB 실제 화면 실행 테스트:** 이 안내서는 헤드리스 환경에서 작성되어 MATLAB GUI 렌더링을 직접 실행하지 않았다. 반드시 로컬 Intel Mac 또는 제출용 Windows MATLAB에서 직접 실행해 두 자극의 모양·각도·대비를 눈으로 확인한다.

### 5-2. 수업 자료 / 담당자에게 확인하면 좋은 항목

1. **원형 경계:** 하드 엣지 원형으로 충분한지, 아니면 가장자리가 흐려지는 가우시안 Gabor를 기대하는지?
2. **사각형 회전 방식:** 정사각형 테두리까지 통째로 20도 기울어진 모양인지, 테두리는 수평이고 안쪽 줄무늬만 20도 기울어진 모양인지?
3. **20도 기울기 방향:** 시계 방향(`+20`)인지 반시계 방향(`-20`)인지?
4. **제시 및 제출 형태:** 한 화면 좌우 비교와 키 입력 순차 제시 중 선호하는 방식이 있는지, 11주차처럼 스크린샷 PNG 저장까지 필요한지?
