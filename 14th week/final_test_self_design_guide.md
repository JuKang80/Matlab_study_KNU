# 기말 과제(Final Test) 자가 설계 가이드 (No-Spoiler)

이 문서는 정답 코드나 복사·붙여넣기용 구현을 제공하지 않습니다. **이미 본인 레포(`Matlab_study_KNU`)에 만들어 둔 코드 조각과 공식 Psychtoolbox-3(PTB-3) 도움말/데모 위치**, 그리고 **직접 결정하고 검산해야 할 실험 설계 포인트**만 정리한 자가 구현 지도입니다.

- **작업 파일 구성 (`14th week/`):**
  - `14th week/final_1_mooney_face.m` — 문제 1 원문 주석 파일 (실행 코드 0줄)
  - `14th week/final_2_weather_prediction.m` — 문제 2 원문 주석 파일 (실행 코드 0줄)
  - `14th week/final_3_visual_search.m` — 문제 3 원문 주석 파일 (실행 코드 0줄)
  - `14th week/final_test_self_design_guide.md` — 본 자가 설계 가이드

> **환경 검증 범위 안내:** 본 가이드는 MATLAB / PTB-3 GUI 런타임이 없는 헤드리스 환경에서 작성되었습니다. 아래 표의 **로컬 레포 경로와 줄 번호는 실제 파일에서 직접 확인한 검증 완료 참조**이며, **공식 PTB-3 데모 및 도움말 명령**은 로컬 MATLAB 명령창에서 직접 실행해 확인하는 표준 명령입니다.

---

## 0. 공통 참고 지도 (어디를 보고 조립할 것인가)

### 0-1. 내 레포(`Matlab_study_KNU`) 검증 완료 참조 맵

| 필요한 기능 | 검증된 로컬 파일 경로 | 확인할 줄 번호 | 가져다 쓸 핵심 개념 |
|---|---|---|---|
| **OS 분기 & PTB 창 초기화** | `boilerplate/Boilerplate_CrossOS.m` | L28–77 | `ismac`/`ispc` 자동 분기, `PsychDefaultSetup(1)`, 모니터·색상, `OpenWindow`, `BlendFunction`, `Priority`, `RectCenter`, `ifi` |
| **Windows 제출용 기본 뼈대** | `boilerplate/Boilerplate_Windows.m` | L12–62, L180–216 | Windows 전체화면 기본값, 정상 저장 및 `catch info` 중단 시 `_aborted.csv` 안전 복구 |
| **Intel Mac 테스트용 4종 세팅** | `boilerplate/Boilerplate_IntelMac.m` | L34–41, L56 | `SkipSyncTests=2`, `TextRenderer=0`, `VisualDebugLevel=1`, `ConserveVRAM=64`, 창 모드 `openWindowRect` |
| **시행 루프·응시점·키 대기·휴식** | `boilerplate/Boilerplate_CrossOS.m` | L92–186 | `KbName`, `fixCoords` + `DrawLines`, 시작/휴식 `RestrictKeysForKbCheck` + `KbCheck` + `ESC` 탈출, `KbReleaseWait` |
| **조건표 사전 생성 아이디어** | `boilerplate/Boilerplate_CrossOS.m` | L83–89 | 루프 안에서 즉석 난수 생성 대신 시작 전 조건표를 미리 만들고 섞는 개념 |
| **데이터 안전 저장 설계 이유** | `boilerplate/DataSaving_Guide.m` | L11–101 | `struct` 필드명=CSV 열 이름, 정답 `1`/`0` 기록, `struct2table(..., 'AsArray', true)`, `writetable` UTF-8, `catch` 복구 순서 |
| **각도별 선분 좌표 & `DrawLines`** | `4th week/Line_1.m` | L24–40, L121–122 | 중심 `(cx, cy)`와 각도(`sind`/`cosd`)·길이로 선분 양 끝점 계산 후 `DrawLines` 일괄 그리기, 랜덤 jitter 추가 |
| **화면 캡처 & 이미지 저장** | `4th week/Line_1.m`<br>`11th week/jukang_11.m` | L44–45<br>L143–152 | `Screen('Flip', window, [], 1)` 직후(안내 문구 그리기 전) `Screen('GetImage')` → `imwrite`로 순수 자극만 저장 |
| **격자 좌표 & 비복원 추출** | `5th week/Shape_1_grid_style.m` | L25–28, L35, L51–55 | `linspace` + `meshgrid`로 격자 중심표(`allRooms`) 생성, `randperm` 비복원 추출, 칸 내 jitter 가산 |
| **제한 시간 대기 + `ESC` 감시** | `6th week/Week_6th_Timer.m` | L91–98, L143–204 | `GetSecs - startTime`으로 제한 시간 루프를 돌며 동시에 키 입력·`ESC` 탈출을 감시하는 구조 |
| **프레임 기준 예약 Flip & 피드백** | `9th week/week_9th.m` | L96, L104–133, L170–188 | `ifi = Screen('GetFlipInterval', window)`, `Screen('Flip', window, t + dur - 0.5*ifi)`로 구간 시간 정확히 연결, 피드백 출력 후 빈 화면 전환 |
| **외부 이미지 로드·텍스처·로컬 함수** | `10th week/week10_Jukang.m` | L13–14, L53–62, L83–86, L148–176 | `rng('shuffle')` + 시드 기록, `imread` → `MakeTexture` → `DrawTexture`, 대기/CSV 저장 로컬 함수 분리, 영문 열 이름 |
| **텍스처 회전 개념** | `12th week/jukang_12.m` | L8–11 | `MakeTexture` 후 `DrawTexture`의 6번째 인자(`rotationAngle`)로 회전하는 원리 |
| **이진 흑백 행렬 & 사각형 이동** | `13th week/jukang_13.m` | L44–47, L50–54, L78–80 | 조건식으로 0/255 이진 행렬 생성 후 `MakeTexture`, `SetRect`/`CenterRectOnPointd`/`OffsetRect` 활용 |
| **2지선다 키 매핑 & RT 측정** | `demo/Color_discrimination.m` | L42–44, L67–86 | 두 응답 키(`f`/`j`) + `ESC` 분기 처리와 `secs - startTime` RT 계산 *(주의: 이 데모는 `PsychDefaultSetup(2)` 0~1 색 체계를 쓰므로, 본인 과제에서는 기존 `PsychDefaultSetup(1)` 0~255 체계를 유지할 것)* |

> **로컬 `demo/` 폴더 확인 결과:** `demo/`에는 `Color_discrimination.m`, `color_table_demo.m`, `flanker_PsychImaging.m`, `flanker_Screen.m` 4개만 있으며, Mooney face·확률 학습·시각 탐색 전용 로컬 데모는 없습니다.

### 0-2. 표준 공식 PTB-3 / MATLAB 명령창 확인 목록

로컬 MATLAB 명령창에서 아래 명령으로 정확한 인자 순서와 옵션을 바로 확인할 수 있습니다.

- **PTB 화면·자극·캡처 도움말:** `Screen OpenWindow?`, `Screen MakeTexture?`, `Screen DrawTexture?`, `Screen DrawLines?`, `Screen FillRect?`, `Screen GetImage?`, `help DrawFormattedText`
- **PTB 입력·타이밍·셔플 도움말:** `help KbCheck`, `help KbName`, `help KbReleaseWait`, `help RestrictKeysForKbCheck`, `help GetSecs`, `help Shuffle`, `help randperm`
- **MATLAB 이미지·데이터 저장 도움말:** `help imread`, `help imwrite`, `help rgb2gray`, `help imgaussfilt`, `help writetable`, `help struct2table`, `help save`
- **표준 공식 PsychDemos / PsychTutorials (`edit`로 열기):**
  - `edit DriftDemo2` / `edit GratingDemo` — 행렬 생성 → `MakeTexture` → `DrawTexture(..., rotationAngle)` 흐름
  - `edit AlphaImageTutorial` — 알파 채널과 `BlendFunction` 원리 (투명 배경 텍스처가 필요할 때만)
  - `edit FastMaskedNoiseDemo` — `ifi` 기반 예약 `Flip` 타이밍 기준 (`9th week/week_9th.m` L116에서도 참고)
  - `edit KbDemo` / `edit DrawFormattedTextDemo` — 키보드 입력 검사 및 화면 텍스트 정렬 옵션

---

## 1. 문제 1: Making Mooney Face 설계 로드맵

### 1-1. 요구사항 체크리스트 & 모호한 지점

- [ ] **1.1** 컬러 얼굴 사진 1장 준비 (정면, 조명 대비가 뚜렷하고 배경이 단순할수록 Mooney 효과가 선명함)
- [ ] **1.2** MATLAB에서 얼굴 사진을 흑백(grayscale)으로 불러오기/변환하기
- [ ] **1.3** Psychtoolbox 함수를 활용해 Mooney face(고대비 순수 흑/백 이진 얼굴 이미지)로 변환하기
- [ ] **1.4** 변환 결과를 `.jpg` 파일로 저장하기

**확인이 필요하거나 스스로 정해야 할 지점:**
1. **"흑백으로 불러온다"의 구현:** `imread`는 컬러 사진(`H×W×3`)을 그대로 읽어 오므로, 불러온 직후 `rgb2gray`를 쓸지(Image Processing Toolbox 필요), 툴박스 의존 없이 RGB 가중 평균(`0.299R + 0.587G + 0.114B`) 또는 채널 평균으로 2D 행렬을 만들지 결정해야 합니다.
2. **"PTB 함수를 이용해 변환한다"의 해석:** Mooney face의 핵심 원리는 **① 공간 저역통과 필터링(부드럽게 흐리기, smoothing/blur)** 으로 잔주름·노이즈를 없앤 뒤 **② 임계값 이진화(thresholding)** 로 밝은 영역은 순수 흰색(`255`), 어두운 영역은 순수 검정(`0`)으로 2치화하는 것입니다. 여기서 PTB 함수를 어느 단계에 활용할지 미리 설계해야 합니다.
   - **해석 A (PTB 텍스처·렌더링·캡처 파이프라인):** 흑백 전처리 및 스무딩/이진화 결과를 `Screen('MakeTexture')` → `Screen('DrawTexture')`로 PTB 창에 렌더링해 시각적으로 확인하고, `Screen('GetImage', window, targetRect)`로 얼굴 영역만 캡처해 `.jpg`로 저장.
   - **해석 B (PTB GPU 컨볼루션/이미지 처리 함수 직접 사용):** PTB의 GLSL/오퍼레이터 함수(`CreateGLOperator`, `Add2DConvolutionToGLOperator`, `Screen('TransformTexture')` 등)로 블러·대비 변환 자체를 PTB 파이프라인 안에서 수행. *(단, 구형 Intel Mac OpenGL 드라이버에서는 셰이더 오류가 날 수 있으므로 로컬 실행 확인 필수)*
   - **해석 C (이진화 전/후 비교 및 인터랙티브 튜닝):** PTB 창에서 임계값(threshold)이나 블러 강도를 키보드로 조금씩 조절하며 얼굴이 가장 잘 인식되는 지점을 눈으로 확인한 뒤 저장 (구술 시 "왜 이 임계값을 골랐는가"를 설명하기 매우 유리함).
3. **저장 범위와 JPG 화질:** 화면 전체를 캡처하면 주변 배경 여백까지 저장됩니다. 얼굴 사각형(`destRect`)만 지정해 캡처할지, 원본 해상도 비율을 유지할지, `imwrite`의 `'Quality'` 옵션을 높여 JPG 압축 번짐(artifact)을 줄일지 결정하세요.

### 1-2. 논리 흐름 (직접 설계할 4단계)

1. **준비 단계:** 얼굴 컬러 사진 파일 경로 확인, OS별 PTB 창 설정 준비(`Boilerplate_CrossOS.m` 참고).
2. **로드 및 흑백 전처리 단계:** `imread`로 컬러 이미지 로드 → 2차원 흑백 행렬(0~255 범위 확인)로 변환 → 얼굴 크기가 너무 크면 화면 안에 들어오도록 비율 유지 리사이즈 여부 결정.
3. **Mooney 변환 단계 (스무딩 → 이진화 → PTB 처리):**
   - 먼저 적절한 강도의 블러(가우시안 필터 등)를 적용해 자잘한 픽셀 노이즈를 뭉개 덩어리(음영 블록)로 만듭니다. *(블러 없이 바로 이진화하면 지저분한 점묘화처럼 보여 Mooney face 느낌이 살지 않습니다.)*
   - 임계값(예: 중앙값, 평균 밝기, 또는 직접 조절한 기준값)을 경계로 `0`(검정)과 `255`(흰색) 두 값만 남깁니다.
   - PTB 창에 `MakeTexture` + `DrawTexture` + `Flip`으로 띄워 실제 눈으로 얼굴이 자연스럽게 지각되는지 점검합니다. (안내 문구를 띄울 경우 캡처 **이후**에 그립니다.)
4. **JPG 저장 및 종료 단계:** `Screen('GetImage', window, captureRect)`(또는 변환된 이미지 행렬)을 `imwrite(..., '*.jpg')`로 저장 → 키 입력 확인 후 안전 종료(`sca`, `ShowCursor`).

### 1-3. 참고 위치 요약

- `10th week/week10_Jukang.m` (L53–60: `imread`, 크기 계산, `CenterRectOnPoint`, `MakeTexture`)
- `11th week/jukang_11.m` (L143–152: `Flip(..., 1)` 직후 안내 문구 전에 `GetImage` → `imwrite`로 순수 자극만 저장)
- `13th week/jukang_13.m` (L44–47: 조건식으로 `0`/`255` 이진 행렬 생성 후 `MakeTexture`)
- MATLAB 명령창: `help imread`, `help rgb2gray`, `help imgaussfilt`, `help imwrite`, `Screen GetImage?`, `help CreateGLOperator`

### 1-4. 스스로 결정할 설계 질문

1. **블러(smoothing)와 임계값(threshold)을 어떻게 정할 것인가?** 고정값(예: 평균/중앙값)으로 할지, 키보드로 실시간 조절하며 눈으로 최적값을 찾을지?
2. **"PTB 함수를 이용한 변환"을 구술로 질문받으면 어떻게 설명할 것인가?** 어느 단계에 어떤 PTB 함수를 썼고, 왜 그 방식을 택했는지 한 문장으로 정리해 두세요.
3. **저장할 JPG의 크기와 비율은 어떻게 맞출 것인가?** 원본 사진의 가로·세로 비율이 찌그러지지 않게 `destRect`를 계산했는지 확인하세요.

---

## 2. 문제 2: A weather prediction Task 설계 로드맵

### 2-1. 요구사항 체크리스트 & 수치 검산

- [ ] **2.1 자극:** 길이가 같은 5개 선분으로 이루어진 패턴 8개 (수직 2개, 수직에서 105° 2개, 45° 1개) — `Final Test.pdf` p.2 그림 예시 참고
- [ ] **2.1 배치·매칭:** 범주 간 공통 특징이 없도록 구성하고, 8개 자극 ↔ 8개 조건 매칭은 참가자마다 랜덤이되 **counterbalance** 보장
- [ ] **2.2 확률 조건:**
  - 확정 자극 2개: `100/0` (항상 Sun), `0/100` (항상 Rain)
  - 확률 자극 4개: `90/10`, `80/20`, `20/80`, `10/90` (Sun/Rain 비율)
  - 랜덤 자극 2개: `50/50` × 2개
  - 기저선(Baseline): 고정점(`+`)만 제시, 무응답·무피드백
- [ ] **2.3 시행 내 타임라인:**
  - 일반 시행: **자극+응답 2,000ms → 빈 화면 250ms → 피드백(`Correct!`/`Incorrect`) 500ms → 빈 화면 250ms** (합계 **3,000ms**)
  - 기저선 시행: **고정점(`+`) 3,000ms** (일반 시행 총 길이와 정확히 동일!)
- [ ] **2.3 전체 640시행 수치 검산:**
  - 확정 120시행 ÷ 2자극 = **자극당 60시행** → `(60 Sun, 0 Rain)`, `(0 Sun, 60 Rain)`
  - 확률 240시행 ÷ 4자극 = **자극당 60시행** → `90/10 = (54, 6)`, `80/20 = (48, 12)`, `20/80 = (12, 48)`, `10/90 = (6, 54)` *(모두 정확히 정수로 떨어집니다!)*
  - 랜덤 120시행 ÷ 2자극 = **자극당 60시행** → 각각 `(30 Sun, 30 Rain)`
  - 일반 시행 합계: `8자극 × 60시행 = 480시행` (전체 Sun 240회 / Rain 240회로 완벽한 50:50 대칭)
  - 기저선 `160시행` 합산 → **총 640시행** (640 × 3초 = 약 32분, 휴식 제외)
- [ ] **2.3 기타:** 시행 유형이 최대한 연속되지 않도록 배열, 자동 진행(휴식/스페이스 진행은 자유), Sun/Rain 키 자유 설정

**모호하거나 스스로 설계해야 할 지점:**
1. **5개 선분 패턴 8개 좌표 설계:** `Final Test.pdf` p.2의 자극 예시를 보고, 8개 패턴 각각의 선분 5개 중심 좌표 `(dx, dy)`와 각도(수직 2개, 105° 2개, 45° 1개)를 미리 정의된 테이블/배열로 구성해야 합니다. 이때 수직 기준 `+105°`와 `-105°` 중 어느 방향인지, 8개 패턴이 서로 확실히 구분되면서도 특정 그룹끼리만 닮아 있지 않은지 눈으로 확인하세요.
2. **참가자별 Counterbalance 방식:** 단순 `randperm(8)`은 참가자 수가 적을 때 특정 자극이 확정 조건에 몰릴 수 있습니다. 참가자 번호(`subjectNum`)에 따라 8×8 Latin square(또는 순환 이동) 기반으로 8개 자극을 8개 조건에 균형 매핑하면, 참가자 8명이 모였을 때 모든 자극이 모든 조건에 정확히 1회씩 배정됩니다.
3. **2,000ms 응답 구간의 종료 방식:**
   - **방식 A (고정 2,000ms 유지 — 기저선 3,000ms와 총 길이 일치):** 키를 일찍 눌러도 반응과 RT만 기록해 두고, 2,000ms가 끝날 때까지 자극을 유지한 뒤 250ms 빈 화면으로 전환. *(기저선 시행이 굳이 3,000ms로 맞춰진 이유와 가장 잘 부합합니다.)*
   - **방식 B (응답 즉시 전환):** 키를 누르자마자 250ms 빈 화면 → 500ms 피드백으로 이동.
   - 어느 쪽이든 **2,000ms 안에 응답하지 않았을 때(무응답)** 피드백 문구(`Incorrect` vs `Too Slow` / `No Response`)와 데이터 기록값(`NaN` 등)을 명확히 정해 두어야 합니다.
4. **"유형이 최대한 연속으로 나오지 않도록" 제약 조건:**
   - 4가지 시행 유형 빈도: 확률(240, 37.5%), 기저선(160, 25%), 확정(120, 18.75%), 랜덤(120, 18.75%).
   - 가장 많은 유형(확률)이 전체의 50% 미만(37.5%)이므로, **인접한 두 시행의 유형이 절대 같지 않도록(연속 0회)** 배치하는 것이 수학적으로 가능합니다!
   - 단순 셔플 재시도(rejection sampling)는 640시행 전체에서 한 번에 성공할 확률이 매우 낮으므로, **① 전체를 작은 단위(예: 16시행/32시행)로 나누어 제약 셔플**하거나 **② 매 위치마다 직전 유형을 제외한 후보 중 남은 개수가 많은 유형에 가중치를 두고 뽑는(constrained sampling) 방식**을 고민해 보세요.
   - 추가로 같은 자극 ID(1~8)의 연속 제시도 함께 금지할지 결정하세요.
5. **확률 결과(Sun/Rain) 배정 시점:**
   - 매 시행마다 `rand < 0.9`로 즉석 추첨하면 60시행 중 실제로 54/6이 아니라 51/9처럼 어긋날 수 있습니다.
   - 시작 전에 각 자극의 60시행에 대해 **정확한 개수의 Sun/Rain 라벨(예: 54개 Sun + 6개 Rain)을 미리 만들어 섞어 두는 것(pseudorandom)**이 실험 조건 검산에 훨씬 유리합니다.

### 2-2. 논리 흐름 (직접 설계할 6단계)

1. **참가자 정보 & 실험 파라미터 설정:** 참가자 ID/번호 입력, 본 실험(640시행) vs 발표용 축소 파라미터 변수 분리, Sun/Rain 응답 키(예: `F`/`J` 또는 좌/우 화살표) 및 `ESC` 정의.
2. **자극 8개 정의 & Counterbalance 매핑:** 8개 패턴 각각의 5개 선분 상대 좌표·각도 정의 → 참가자 번호 기준 8개 패턴 ↔ 8개 조건(확정2·확률4·랜덤2) 매핑 생성 및 기록 준비.
3. **640시행 설계표(Design Table) 사전 생성 & 검산:**
   - 각 자극당 60시행(정확한 Sun/Rain 개수 포함) + 기저선 160시행 생성.
   - 시행 유형(및 가능하면 동일 자극) 연속 금지 규칙으로 순서 배열.
   - 루프 진입 전에 조건별 시행 수, Sun/Rain 비율, 최대 연속 횟수가 의도와 일치하는지 검산.
4. **안내 화면 & 메인 시행 루프 (적절한 간격의 휴식 화면 포함):**
   - **기저선 시행:** 중앙 고정점(`+`) `Flip` → 3,000ms 동안 `ESC`만 감시하며 대기 → 결과 행 기록(응답·정답 `NaN`).
   - **일반 시행:** 5개 선분 패턴 `DrawLines` + `Flip`(`stimOnset`) → 최대 2,000ms `KbCheck` 루프(최초 1회 응답 및 `rt = secs - stimOnset` 기록, `ESC` 즉시 중단) → 250ms 빈 화면 → 500ms 피드백(`Correct!`/`Incorrect`, 무응답 처리) → 250ms 빈 화면 → 결과 행 기록.
   - 중간 휴식(예: 80시행 또는 160시행마다) 화면 제시 후 `SPACE`로 재개.
5. **정상·중단 안전 데이터 저장:** `struct` → `struct2table(..., 'AsArray', true)` → `writetable` CSV 저장 + 자극-조건 매핑 정보도 함께 저장(열로 포함하거나 별도 메타 파일).
6. **자원 해제:** `RestrictKeysForKbCheck([])`, `Priority(0)`, `sca`, `ShowCursor`.

### 2-3. 참고 위치 요약

- `4th week/Line_1.m` (L24–40: 각도 `sind`/`cosd`와 길이로 선분 끝점 행렬을 만들어 `Screen('DrawLines')`로 일괄 그리기)
- `boilerplate/Boilerplate_CrossOS.m` (L83–89 조건표 사전 생성, L95–96 `fixCoords`, L127–186 시행 루프·휴식, L195–231 안전 저장)
- `6th week/Week_6th_Timer.m` (L91–98: `GetSecs` 기반 제한 시간 루프 + `ESC` 감시)
- `9th week/week_9th.m` (L104–133, L170–188: `ifi` 예약 Flip, 정답/오답 판정 및 피드백 화면 유지)
- `demo/Color_discrimination.m` (L42–44, L67–86: 두 키 응답 분기 및 RT 계산)
- `boilerplate/DataSaving_Guide.m` (L11–101: `struct` 기반 CSV 저장 및 `catch` 복구 순서)

### 2-4. 스스로 결정할 설계 질문

1. **2,000ms 안에 일찍 응답했을 때 남은 시간을 유지할지, 바로 250ms 빈 화면으로 넘어갈지?** (고정 3,000ms SOA vs 자기속도 전환 — 발표 때 이유를 설명할 수 있게 선택하세요.)
2. **확률 자극(예: 80/20)에서 피드백 `Correct!`/`Incorrect`의 기준은 무엇인가?** 매 시행에 배정된 실제 결과(Sun/Rain)와 참가자 응답이 일치할 때 `Correct!`를 주는 것이 표준 Weather Prediction Task(확률적 피드백)입니다. (실제 배정 결과 열과 다수 범주 열을 둘 다 기록해 두면 분석 시 매우 명확합니다.)
3. **발표용 축소 버전은 몇 시행으로 줄일 것인가?** 예: `1/10` 축소(64시행)는 90/10 비율이 6시행에서 정수로 안 떨어지지만, `1/6` 축소(자극당 10시행 → 90/10=9/1, 80/20=8/2, 50/50=5/5, 기저선 20~26시행)를 쓰면 모든 확률 비율이 정확히 정수로 유지됩니다.

---

## 3. 문제 3: Visual search Task 설계 로드맵

### 3-1. 요구사항 체크리스트 & 공간·수치 검산

- [ ] **3.1 자극:**
  - 방해 자극 **L** 15개 (`0°`, `90°`, `180°`, `270°` 회전)
  - 목표 자극 **T** 1개 (`90°` 기울어진 채로 바닥이 **왼쪽** 또는 **오른쪽**을 향한 자극 — 즉 좌/우 두 방향 중 하나를 판별하는 과제!)
  - 각 자극 크기: **30×30 px**
- [ ] **3.1 공간 기하 검산 (겹침 여부 확인):**
  - 탐색 화면: **600×600 px**, 회색 `RGB(128, 128, 128)`
  - 내부 매트릭스: **10×10** 보이지 않는 격자 → 한 칸 크기 = **60×60 px**
  - 자극 반폭(`15 px`) + 최대 jitter(`±10 px`) = 중심에서 최대 **`25 px`** < 칸 반폭 **`30 px`** → **모든 자극이 자기 칸 안에 들어가며 인접 칸과 절대 겹치지 않음 (최소 5 px 여백)!**
  - 4개 사분면 분할: 각 사분면 = `5×5 = 25칸`. 사분면 번호 약속(예: 1=우상, 2=좌상, 3=좌하, 4=우하)을 코드 상단에 명시하면 `1 ↔ 3`, `2 ↔ 4`가 정확히 대각선 반대 위치가 됨.
- [ ] **3.2 조건 & 시행 수·확률 검산:**
  - 자극 색 맥락: 시행 내 16개 자극 모두 **흰색** 또는 모두 **검은색** (블록 내 동수, 랜덤 순서)
  - **연습 단계 (32시행):** 본 실험 480시행 제외. 흰색 16 + 검은색 16 (네 사분면 균등 25%로 두면 각 맥락 사분면당 4시행, 좌/우 T 각 2시행).
  - **훈련(학습) 단계 (48시행 × 8블록 = 384시행):**
    - 1블록 48시행 = **흰색 맥락 24시행 + 검은색 맥락 24시행**
    - 각 맥락 24시행 중: **Rich 사분면 50% = 12시행**, **Sparse 3개 사분면 각 16.67% = 4시행 × 3 = 12시행** (`4 / 24 = 1/6 = 16.67%`로 정확히 떨어집니다!)
    - 목표 T 방향(좌/우)도 각 사분면 안에서 반반(Rich 6/6, Sparse 각 2/2)으로 균형 배정 가능!
    - 두 맥락의 Rich 사분면은 **반대 사분면** (예: 흰색=1사분면이면 검은색=3사분면).
  - **검사 단계 (48시행 × 2블록 = 96시행):**
    - 1블록 48시행 = 흰색 24 + 검은색 24
    - 각 맥락 24시행 중: **네 사분면 동일 25% = 각 사분면 6시행** (좌 3 / 우 3).
  - 총 본 실험 = `384 + 96 = 480시행` (+ 연습 32시행 = 전체 512시행).
- [ ] **3.3 시행 내 타임라인:**
  - 고정점 **500ms** → 탐색 과제 제시+응답 **2,000ms** → 피드백 **250ms** → 빈 화면 **500ms**
- [ ] **3.4 배치 제약:**
  - 모든 시행에서 **각 사분면마다 자극 4개씩** (`4 × 4 = 16개` = T 1개 + L 15개)
  - 모든 시행에서 자극 위치는 랜덤이되 **위치 반복이 거의 없어야 함**

**모호하거나 스스로 설계해야 할 지점:**
1. **탐색 영역(`600×600` 회색) 주변 배경:** 전체 창을 동일한 회색 `RGB(128,128,128)`으로 채우고 중앙 `600×600` 영역에만 자극을 놓을지, 바깥 배경을 다른 색으로 두고 중앙 `600×600` 회색 사각형을 구분할지 `Final Test.pdf` p.3의 `Fig. 1`을 보고 맞추세요.
2. **L / T 자극 그리기 방식 선택:**
   - **방식 A (`Screen('DrawLines')` 직접 그리기):** `30×30` 기준 L/T의 두 선분(가로·세로) 상대 좌표를 4가지 회전 각도별로 계산해 한 번에 그리기. 선 굵기와 색상(흰색/검정) 제어가 직관적이고 별도 텍스처가 필요 없음.
   - **방식 B (`MakeTexture` + `DrawTexture(..., rotationAngle)`):** `30×30` 행렬로 기본 L·T 텍스처(흰색/검정)를 미리 만들어 두고, 6번째 인자 `rotationAngle`(`0`/`90`/`180`/`270`)으로 회전해 그리기. 12주차 방식과 동일해 코드가 단순함. *(배경 회색 128로 빈 픽셀을 채우거나 알파 채널을 0으로 설정해야 함.)*
3. **방해자극 L 15개의 4방향 회전 분배:** 15는 4로 나누어떨어지지 않으므로, 매 시행 `0°/90°/180°/270°`를 `(4, 4, 4, 3)`개 조합(어느 방향이 3개인지 매 시행 랜덤)으로 섞어 배정하면 특정 방향 편향을 없앨 수 있습니다.
4. **"위치 반복이 거의 없어야 한다" 구현 전략:**
   - **목표 T 위치:** 직전 시행과 같은 셀 금지 + 각 사분면의 25칸을 비복원 순열 풀(pool)로 관리해 25칸을 한 바퀴 돌기 전까지 같은 목표 칸 반복 최소화.
   - **전체 16개 자극 위치:** 각 사분면 25칸 중 **직전 시행에 사용된 4칸을 제외한 나머지 21칸에서 이번 시행의 4칸을 추출**하면, 연속 시행 간 위치 겹침을 **0개**로 만들면서도 구현이 매우 단순합니다!
5. **참가자별 Counterbalance:**
   - `(흰색 Rich, 검은색 Rich)` 쌍은 총 4가지: `(1, 3)`, `(3, 1)`, `(2, 4)`, `(4, 2)`. 참가자 번호에 따라 4가지 조합을 순환 배정하세요.
   - 응답 키(예: T의 바닥이 왼쪽=`LeftArrow` 또는 `F`, 오른쪽=`RightArrow` 또는 `J`)를 명확히 안내하고, 오반응/무응답 시 피드백(`Correct` / `Incorrect` / `No Response` 또는 `O`/`X`)을 일관되게 정하세요.
6. **연습 단계(32시행)의 목표 위치 분포:** 본 실험 훈련 전에 위치 편향을 미리 학습하지 않도록 연습 단계는 **네 사분면 균등(25%)**으로 두는 것이 일반적입니다.

### 3-2. 논리 흐름 (직접 설계할 6단계)

1. **참가자 정보 & Counterbalance 설정:** 참가자 번호 기반 `(흰색 Rich, 검은색 Rich)` 사분면 쌍 결정, 본 실험(연습32 / 훈련8×48 / 검사2×48) vs 발표용 축소 파라미터 변수 분리.
2. **10×10 보이지 않는 그리드 & 사분면 인덱스표 구성:**
   - 화면 중앙 기준 `600×600` 탐색 영역 좌상단 계산 → `10×10` 각 칸의 중심 `(x, y)` 좌표 계산.
   - 1~4사분면 각각에 속하는 25개 칸의 인덱스 목록을 미리 정리.
3. **단계별·블록별 시행표(Design Table) 사전 생성:**
   - 연습 1블록(32시행) + 훈련 8블록(각 48시행: 맥락별 Rich 12 / Sparse 각 4) + 검사 2블록(각 48시행: 맥락별 각 사분면 6).
   - 각 블록 내에서 흰색/검은색 맥락, 목표 사분면, 목표 T 방향(좌/우)이 정확히 균형 잡히도록 생성 후 셔플.
4. **자극 좌표(각 사분면 4칸 + ±10px jitter) & L/T 방향 배정:**
   - 직전 시행에 쓴 칸을 피해 각 사분면에서 4칸씩 비복원 추출 (목표 사분면의 1칸은 목표 T, 나머지 15칸은 방해 L).
   - 각 칸 중심에 `[-10, 10]` px 범위의 독립적 가로·세로 jitter 추가.
5. **시행 내 타이밍 루프 (500 → 2,000 → 250 → 500ms) & 블록 간 휴식:**
   - 고정점(`+`) 500ms → 탐색 화면 제시(`stimOnset`) + 최대 2,000ms 응답 대기(`KbCheck`, `rt = secs - stimOnset`, `ESC` 즉시 중단) → 피드백 250ms → 빈 화면 500ms.
   - 블록 종료 시 짧은 휴식 및 진행 상황 안내, 단계 전환(연습→훈련→검사) 안내.
6. **데이터 저장 & 안전 복구:** 연습/훈련/검사 구분(`Phase`), 블록, 시행, 맥락 색, Rich 사분면, 목표 사분면, 목표 조건(`Rich`/`Sparse`/`Neutral`), 목표 T 방향, 목표 셀 좌표, 응답, 정답(`1`/`0`), RT를 `struct`로 기록 후 CSV 저장(`catch` 중단 저장 포함).

### 3-3. 참고 위치 요약

- `5th week/Shape_1_grid_style.m` (L25–28, L35, L51–55: `linspace`/`meshgrid` 격자 좌표표 생성, `randperm` 비복원 추출, jitter 가산)
- `4th week/Line_1.m` (L24–40: `DrawLines` 선분 일괄 그리기)
- `12th week/jukang_12.m` (L8–11: `MakeTexture` + `DrawTexture` 회전 개념)
- `9th week/week_9th.m` (L96, L104–133, L170–188: `ifi` 예약 Flip 타이밍, 피드백, 빈 화면)
- `6th week/Week_6th_Timer.m` (L91–98: 제한 시간 내 키 감시 루프 구조)
- `boilerplate/Boilerplate_CrossOS.m` (L28–77 OS 분기·초기화, L195–231 정상/중단 CSV 저장)

### 3-4. 스스로 결정할 설계 질문

1. **2,000ms 탐색 화면에서 키를 누르면 즉시 피드백(250ms)으로 넘어갈지, 2,000ms를 다 채울지?** (일반적인 행동 Visual Search 과제에서는 응답 즉시 피드백으로 넘어가며, 2,000ms 초과 시 타임아웃 처리하는 경우가 많습니다.)
2. **목표 T의 "바닥이 왼쪽/오른쪽" 방향과 응답 키 매핑을 피험자가 헷갈리지 않게 어떻게 안내할 것인가?** (T의 세로 기둥 끝=바닥 방향을 직관적인 그림 예시나 짧은 설명으로 시작 화면에 제시하면 오반응을 줄일 수 있습니다.)
3. **색상 대비 확인:** `RGB(128, 128, 128)` 배경 위에서 흰색(`255`)과 검은색(`0`) 자극의 선 굵기가 `30×30 px` 크기에서 잘 식별되는지(예: 2~4 px) 로컬 화면에서 꼭 눈으로 확인하세요.

---

## 4. 공통 체크리스트 (제출·발표 전 필수 점검)

### 4-1. 데이터 파일 컬럼 설계 아이디어 (영문 필드명 권장 — Windows Excel 호환)

> 모든 열은 **"왜 이 값을 저장했는가?"**를 구술로 바로 답할 수 있는 열만 넣으세요 (`AGENTS.md` 및 `boilerplate/DataSaving_Guide.m` 참고).

- **문제 2 (Weather Prediction) 핵심 컬럼 예시:**
  - `SubjectID`, `CounterbalanceGroup`, `Trial`, `TrialType` (`Baseline`/`Deterministic`/`Probabilistic`/`Random`), `StimID` (1~8 또는 0), `Contingency` (`100_0`, `90_10`, ..., `Baseline`), `TrueOutcome` (`Sun`/`Rain`/`None`), `RespKey`, `RespCategory`, `Correct` (`1`/`0`/`NaN`), `RT_sec`
- **문제 3 (Visual Search) 핵심 컬럼 예시:**
  - `SubjectID`, `WhiteRichQuad`, `BlackRichQuad`, `Phase` (`Practice`/`Training`/`Test`), `Block`, `Trial`, `ContextColor` (`White`/`Black`), `TargetQuad` (1~4), `QuadType` (`Rich`/`Sparse`/`Uniform`), `TargetDir` (`Left`/`Right`), `TargetCell` (1~100), `RespDir`, `Correct` (`1`/`0`), `RT_sec`

### 4-2. Pseudorandom & Counterbalance 검산 방법

실험을 직접 돌리기 전(또는 종료 후 저장된 CSV로) 아래 4가지를 MATLAB 명령창에서 숫자로 확인하세요.

1. **총 시행 수 및 조건별 빈도 일치:** `groupsummary` 또는 `tabulate`로 각 조건·사분면·맥락·정답 비율이 설계값(예: 문제 2의 160/120/240/120 및 90/10·80/20·50/50, 문제 3의 Rich 50% / Sparse 16.67% / Test 25%)과 **정확히 일치**하는지 확인.
2. **연속성(Pseudorandom) 확인:** 문제 2는 인접 시행의 `TrialType`이 같은 횟수(`sum(type(1:end-1) == type(2:end))`)가 0(또는 최소)인지, 문제 3은 인접 시행의 `TargetCell` 또는 16개 셀 집합의 겹침 수가 의도한 대로 거의 0인지 확인.
3. **참가자 간 Counterbalance 확인:** 참가자 번호를 `1, 2, 3, 4`...로 바꿔 실행했을 때 문제 2의 자극-조건 매핑과 문제 3의 `(WhiteRichQuad, BlackRichQuad)` 쌍이 순환하며 균등 배정되는지 확인.
4. **ESC 중단 안전 저장 확인:** 실험 도중 `ESC`를 눌렀을 때 화면·커서·키 잠금이 정상 해제되고 그때까지 진행된 시행이 `_aborted.csv`로 유실 없이 저장되는지 확인.

### 4-3. 발표용 축소 파라미터 & OS 호환 체크

- [ ] **발표용 축소 스위치 분리:** 코드 최상단에 본 실험/발표용 파라미터(블록 수, 시행 수, 휴식 간격)를 변수로 모아 두어, **전체 본 실험(640시행 / 32+480시행)이 정상 동작함을 먼저 검증**한 뒤 발표 때는 상단 변수만 바꿔 깔끔하게 축소 실행할 수 있게 설계한다.
- [ ] **OS 분기 & `SkipSyncTests` 점검:** 로컬 테스트(Intel Mac 창 모드 `SkipSyncTests=2`)와 제출/발표 환경(Windows 전체 화면 `SkipSyncTests=1` 또는 `0`)이 충돌하지 않도록 `Boilerplate_CrossOS.m` 분기를 유지한다.
- [ ] **실제 MATLAB/PTB GUI 실행 검증:** 모든 자극 크기(특히 30×30 px L/T, 5개 선분 패턴, Mooney face 명암), 2,000ms 응답 타임아웃, 피드백 타이밍, CSV/JPG 저장 결과를 로컬 MATLAB에서 직접 실행해 눈으로 확인한다.
