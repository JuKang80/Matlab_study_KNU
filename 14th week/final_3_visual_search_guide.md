# 기말 과제 3: Visual search Task 자가 설계 가이드 (No-Spoiler)

이 문서는 정답 코드나 복사·붙여넣기용 구현을 제공하지 않습니다. **이미 본인 레포(`Matlab_study_KNU`)에 만들어 둔 코드 조각과 공식 Psychtoolbox-3(PTB-3) 도움말/데모 위치**, 그리고 **직접 결정하고 검산해야 할 실험 설계 포인트**만 정리한 문제 3 단독 자가 구현 지도입니다.

- **짝이 되는 문제 파일:** `14th week/final_3_visual_search.m` (원문 주석 전용, 실행 코드 0줄)

> **환경 검증 범위 안내:** 본 가이드는 MATLAB / PTB-3 GUI 런타임이 없는 헤드리스 환경에서 작성되었습니다. 아래 표의 **로컬 레포 경로와 줄 번호는 실제 파일에서 직접 확인한 검증 완료 참조**이며, **공식 PTB-3 데모 및 도움말 명령**은 로컬 MATLAB 명령창에서 직접 실행해 확인하는 표준 명령입니다.

---

## 1. 요구사항 체크리스트 & 공간·수치 검산

- [ ] **3.1 자극:**
  - 방해 자극 **L** 15개 (`0°`, `90°`, `180°`, `270°` 회전)
  - 목표 자극 **T** 1개 (`90°` 기울어진 채로 바닥이 **왼쪽** 또는 **오른쪽**을 향한 자극 — 좌/우 두 방향 판별 과제)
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
- [ ] **3.4 기타 & 공통 추가 정보:**
  - 모든 시행에서 **각 사분면마다 자극 4개씩** (`4 × 4 = 16개` = T 1개 + L 15개)
  - 모든 시행에서 자극 위치는 랜덤이되 **위치 반복이 거의 없어야 함**
  - pseudorandom & counterbalance 확인, 데이터 파일 저장, 전체 동작 확인 후 발표용 축소

**모호하거나 스스로 설계해야 할 지점:**
1. **탐색 영역(`600×600` 회색) 주변 배경:** 전체 창을 동일한 회색 `RGB(128,128,128)`으로 채우고 중앙 `600×600` 영역에만 자극을 놓을지, 바깥 배경을 다른 색으로 두고 중앙 `600×600` 회색 사각형을 구분할지 `Final Test.pdf` p.3의 `Fig. 1`을 보고 맞추세요.
2. **L / T 자극 그리기 방식 선택:**
   - **방식 A (`Screen('DrawLines')` 직접 그리기):** `30×30` 기준 L/T의 두 선분(가로·세로) 상대 좌표를 4가지 회전 각도별로 계산해 한 번에 그리기. 선 굵기와 색상(흰색/검정) 제어가 직관적이고 별도 텍스처가 필요 없음.
   - **방식 B (`MakeTexture` + `DrawTexture(..., rotationAngle)`):** `30×30` 행렬로 기본 L·T 텍스처(흰색/검정)를 미리 만들어 두고, 6번째 인자 `rotationAngle`(`0`/`90`/`180`/`270`)으로 회전해 그리기. 12주차 방식과 동일해 코드가 단순함. *(배경 회색 128로 빈 픽셀을 채우거나 알파 채널을 0으로 설정해야 함.)*
3. **방해자극 L 15개의 4방향 회전 분배:** 15는 4로 나누어떨어지지 않으므로, 매 시행 `0°/90°/180°/270°`를 `(4, 4, 4, 3)`개 조합(어느 방향이 3개인지 매 시행 랜덤)으로 섞어 배정하면 특정 방향 편향을 없앨 수 있습니다.
4. **"위치 반복이 거의 없어야 한다" 구현 전략:**
   - **목표 T 위치:** 직전 시행과 같은 셀 금지 + 각 사분면의 25칸을 비복원 순열 풀(pool)로 관리해 25칸을 한 바퀴 돌기 전까지 같은 목표 칸 반복 최소화.
   - **전체 16개 자극 위치:** 각 사분면 25칸 중 **직전 시행에 사용된 4칸을 제외한 나머지 21칸에서 이번 시행의 4칸을 추출**하면, 연속 시행 간 위치 겹침을 **0개**로 만들면서도 구현이 매우 단순합니다.
5. **참가자별 Counterbalance:**
   - `(흰색 Rich, 검은색 Rich)` 쌍은 총 4가지: `(1, 3)`, `(3, 1)`, `(2, 4)`, `(4, 2)`. 참가자 번호에 따라 4가지 조합을 순환 배정하세요.
   - 응답 키(예: T의 바닥이 왼쪽=`LeftArrow` 또는 `F`, 오른쪽=`RightArrow` 또는 `J`)를 명확히 안내하고, 오반응/무응답 시 피드백(`Correct` / `Incorrect` / `No Response` 또는 `O`/`X`)을 일관되게 정하세요.
6. **연습 단계(32시행)의 목표 위치 분포:** 본 실험 훈련 전에 위치 편향을 미리 학습하지 않도록 연습 단계는 **네 사분면 균등(25%)**으로 두는 것이 일반적입니다.

---

## 2. 어디서 무엇을 참고할까? (검증된 내 레포 + 공식 PTB-3/MATLAB)

### 2-1. 내 레포(`Matlab_study_KNU`) 검증 완료 참조 맵

| 필요한 기능 | 검증된 로컬 파일 경로 | 확인할 줄 번호 | 가져다 쓸 핵심 개념 |
|---|---|---|---|
| **OS 분기 & PTB 창 초기화** | `boilerplate/Boilerplate_CrossOS.m` | L28–77 | `ismac`/`ispc` 자동 분기, `PsychDefaultSetup(1)`, 모니터·색상, `OpenWindow`, `BlendFunction`, `Priority`, `RectCenter`, `ifi` |
| **Windows 제출용 기본 뼈대** | `boilerplate/Boilerplate_Windows.m` | L12–62, L180–216 | Windows 전체화면 기본값, 정상 저장 및 `catch info` 중단 시 `_aborted.csv` 안전 복구 |
| **Intel Mac 테스트용 4종 세팅** | `boilerplate/Boilerplate_IntelMac.m` | L34–41, L56 | `SkipSyncTests=2`, `TextRenderer=0`, `VisualDebugLevel=1`, `ConserveVRAM=64`, 창 모드 `openWindowRect` |
| **조건표 사전 생성 & 시행/휴식 루프** | `boilerplate/Boilerplate_CrossOS.m` | L83–89, L92–186, L195–231 | 시작 전 블록/조건표 생성 아이디어, `fixCoords` + `DrawLines`, 시작/휴식 키 대기, `ESC` 탈출, 안전 저장 |
| **격자 좌표표·비복원 추출·jitter** | `5th week/Shape_1_grid_style.m` | L25–28, L35, L51–55 | `linspace` + `meshgrid`로 격자 중심표(`allRooms`) 생성, `randperm` 비복원 추출, 칸 내 jitter 가산 |
| **L/T 선분 일괄 그리기 & jitter** | `4th week/Line_1.m` | L24–40, L121–122 | 각도·길이 기반 `Screen('DrawLines')` 일괄 그리기 및 구역 내 jitter 추가 |
| **L/T 텍스처 회전 개념 (대안 B)** | `12th week/jukang_12.m` | L8–11 | `MakeTexture` 후 `DrawTexture`의 6번째 인자(`rotationAngle`)로 0/90/180/270° 회전하는 원리 |
| **사각형 배치·이동 함수** | `13th week/jukang_13.m` | L50–54, L78–80 | `SetRect`, `CenterRectOnPointd`, `OffsetRect`로 사각형 영역 계산·이동 |
| **프레임 기준 예약 Flip & 피드백** | `9th week/week_9th.m` | L96, L104–133, L170–188 | `ifi` 기반 예약 `Flip`으로 500/2,000/250/500ms 구간 연결, 피드백 및 빈 화면 전환 |
| **제한 시간 내 키·`ESC` 감시 루프** | `6th week/Week_6th_Timer.m` | L91–98, L143–204 | `GetSecs - startTime` 기준 제한 시간 루프 + `ESC` 탈출 구조 |
| **시드 기록·순열·로컬 함수 분리** | `10th week/week10_Jukang.m` | L13–14, L62, L148–176 | `rng('shuffle')` + 시드 기록, `randperm`, 키 대기·CSV 저장 로컬 함수 분리, 영문 열 이름 |
| **2지선다 키 매핑 & RT 측정** | `demo/Color_discrimination.m` | L42–44, L67–86 | 두 응답 키(`f`/`j`) + `ESC` 분기 처리와 `secs - startTime` RT 계산 *(주의: 이 데모는 `PsychDefaultSetup(2)` 0~1 색 체계를 쓰므로, 본인 과제에서는 기존 `PsychDefaultSetup(1)` 0~255 체계를 유지할 것)* |
| **데이터 안전 저장 설계 이유** | `boilerplate/DataSaving_Guide.m` | L11–101 | `struct` 필드명=CSV 열 이름, 정답 `1`/`0` 기록, `struct2table(..., 'AsArray', true)`, `writetable` UTF-8, `catch` 복구 순서 |

> **로컬 `demo/` 폴더 확인 결과:** `demo/`에는 `Color_discrimination.m`, `color_table_demo.m`, `flanker_PsychImaging.m`, `flanker_Screen.m` 4개만 있으며, Visual Search 전용 로컬 데모는 없습니다.

### 2-2. 표준 공식 PTB-3 / MATLAB 명령창 확인 목록

- **PTB 화면·자극·텍스트 도움말:** `Screen OpenWindow?`, `Screen DrawLines?`, `Screen MakeTexture?`, `Screen DrawTexture?`, `Screen FillRect?`, `help DrawFormattedText`
- **PTB 입력·타이밍·셔플 도움말:** `help KbCheck`, `help KbName`, `help KbReleaseWait`, `help RestrictKeysForKbCheck`, `help GetSecs`, `help Shuffle`, `help randperm`
- **MATLAB 데이터 저장 도움말:** `help writetable`, `help struct2table`, `help save`
- **표준 공식 PsychDemos / PsychTutorials (`edit`로 열기):**
  - `edit DriftDemo2` — `MakeTexture` → `DrawTexture(..., rotationAngle)` 회전 흐름 (방식 B 선택 시)
  - `edit AlphaImageTutorial` — 알파 채널과 `BlendFunction` 원리 (투명 배경 텍스처 사용 시)
  - `edit FastMaskedNoiseDemo` — `ifi` 기반 예약 `Flip` 타이밍 기준 (`9th week/week_9th.m` L116에서도 참고)
  - `edit KbDemo` / `edit DrawFormattedTextDemo` — 키보드 입력 검사 및 화면 텍스트 정렬 옵션

---

## 3. 논리 흐름 (직접 설계할 6단계)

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
6. **데이터 저장 & 안전 복구:** `struct` 기록 → `struct2table(..., 'AsArray', true)` → `writetable` CSV 저장(`catch` 중단 저장 포함) → `RestrictKeysForKbCheck([])`, `Priority(0)`, `fclose('all')`, `sca`, `ShowCursor`.

---

## 4. 스스로 결정할 설계 질문

1. **2,000ms 탐색 화면에서 키를 누르면 즉시 피드백(250ms)으로 넘어갈지, 2,000ms를 다 채울지?** (일반적인 행동 Visual Search 과제에서는 응답 즉시 피드백으로 넘어가며, 2,000ms 초과 시 타임아웃 처리하는 경우가 많습니다.)
2. **목표 T의 "바닥이 왼쪽/오른쪽" 방향과 응답 키 매핑을 피험자가 헷갈리지 않게 어떻게 안내할 것인가?** (T의 세로 기둥 끝=바닥 방향을 직관적인 그림 예시나 짧은 설명으로 시작 화면에 제시하면 오반응을 줄일 수 있습니다.)
3. **색상 대비와 선 굵기 확인:** `RGB(128, 128, 128)` 배경 위에서 흰색(`255`)과 검은색(`0`) 자극이 `30×30 px` 크기로 잘 식별되는지(예: 선 굵기 2~4 px) 로컬 화면에서 꼭 눈으로 확인하세요.

---

## 5. 데이터 저장·검산·발표 전 체크리스트

### 5-1. 핵심 CSV 컬럼 설계 아이디어 (영문 필드명 권장 — Windows Excel 호환)

> 모든 열은 **"왜 이 값을 저장했는가?"**를 구술로 바로 답할 수 있는 열만 넣으세요 (`boilerplate/DataSaving_Guide.m` 참고).

- `SubjectID`, `WhiteRichQuad`, `BlackRichQuad`, `Phase` (`Practice`/`Training`/`Test`), `Block`, `Trial`, `ContextColor` (`White`/`Black`), `TargetQuad` (1~4), `QuadType` (`Rich`/`Sparse`/`Uniform`), `TargetDir` (`Left`/`Right`), `TargetCell` (1~100), `RespDir`, `Correct` (`1`/`0`), `RT_sec`

### 5-2. Pseudorandom · Counterbalance · 실행 점검

- [ ] **시행 수 & 확률 검산:** 저장된 CSV에서 `groupsummary` 또는 `tabulate`로 연습 32 / 훈련 384(블록당 흰24+검24, Rich 50%=12, Sparse 각 16.67%=4) / 검사 96(사분면당 25%=6)이 정확히 일치하는지 확인했다.
- [ ] **배치 제약 & 위치 반복 검산:** 모든 시행에서 각 사분면 자극 수가 정확히 4개인지, 인접 시행 간 `TargetCell` 반복 및 16개 셀 겹침 수가 의도한 대로 거의 0인지 확인했다.
- [ ] **참가자 간 Counterbalance 확인:** 참가자 번호를 `1, 2, 3, 4`로 바꿔 실행했을 때 `(WhiteRichQuad, BlackRichQuad)`가 `(1,3)`, `(3,1)`, `(2,4)`, `(4,2)`로 순환 배정되는지 확인했다.
- [ ] **ESC 중단 안전 저장 확인:** 도중에 `ESC`를 눌렀을 때 화면·커서·키 잠금이 정상 복구되고 `_aborted.csv`가 유실 없이 저장되는지 확인했다.
- [ ] **발표용 축소 스위치 분리:** 본 실험 전체(연습 32 + 훈련 8블록 + 검사 2블록)가 정상 동작함을 먼저 검증한 뒤, 상단 블록 수·시행 수 변수만 바꿔 발표용으로 축소 실행할 수 있게 분리했다.
- [ ] **OS 분기 & 로컬 MATLAB/PTB GUI 실행 검증:** 600×600 회색 영역, 30×30 px L/T 모양·회전·대비, ±10px jitter 겹침 없음, 500/2,000/250/500ms 타이밍을 로컬 MATLAB에서 직접 실행해 확인한다.

---

## 6. 참고할 수 있는 온라인 공개 코드·데모

> **확인 범위 (2026-12-28):** 아래 링크를 전부 열어 HTTP 200 응답을 확인했고, 각 저장소의 파일 목록과 본문(`runVisualSearch.m`, `generateVisualSearchTrials.m`, `drawVisualSearchArray.m`, `docs/TASK_DESIGNS.md`, `ConjunctionSearch.m`, `visualSearch.m`, `VSearch.m` 등)을 직접 읽었습니다. LICENSE 파일이 없는 저장소는 **"라이선스 표시 없음"**으로 적었습니다. 헤드리스 환경이라 MATLAB/PTB-3 실행 검증은 하지 못했습니다.

### 6-1. 한눈에 보기 (강한 순)

| 순 | 구분 | 저장소 · 파일 | 라이선스 | 마지막 커밋 | 이 과제와 맞는 점 / 다른 점 |
|---|---|---|---|---|---|
| ① | PTB-3 완전한 과제 스위트 | [vinayrshankar/Flanker-Visual-Search-MATLAB — `runVisualSearch.m`](https://github.com/vinayrshankar/Flanker-Visual-Search-MATLAB/blob/main/runVisualSearch.m), [`drawVisualSearchArray.m`](https://github.com/vinayrshankar/Flanker-Visual-Search-MATLAB/blob/main/drawVisualSearchArray.m), [`docs/TASK_DESIGNS.md`](https://github.com/vinayrshankar/Flanker-Visual-Search-MATLAB/blob/main/docs/TASK_DESIGNS.md) | MIT | 2026-09-07 | **T 목표 vs 회전된 L 방해** (0/90/180/270), `Screen('DrawLine')`로 직접 그리기, 세트 크기 5/10/15/20, 목표 있음/없음 응답, 고정점 500ms, 연습·블록 포함, CSV/매트 출력, `layoutSeed`로 위치 재현. 사분면 Rich/Sparse 맥락 없음, 세트 크기 16 아님, T의 좌/우 방향 판단 아님 |
| ② | PTB-3 결합 탐색 코드 | [KermaniMojtaba/Visual-search-Matlab-Psychtoolbox — `ConjunctionSearch.m`](https://github.com/KermaniMojtaba/Visual-search-Matlab-Psychtoolbox/blob/master/ConjunctionSearch.m) | 표시 없음 | 2020-05-20 | PTB-3 창·jitter 격자 배치(`makeSearchDisplayLeft/Right.m`)·50% 목표 제시·텍스트 결과 저장. 자극 이미지 파일(`images/T.png` 등)과 `results/` 폴더가 레포에 없음. 기본 시행 10회·세트 크기 [7]·제시 150ms 고정 |
| ③ | PTB-3 결합 탐색(도형) 코드 | [AnthonyKontos/Visual-Search-Task-Simulation — `visualSearch.m`](https://github.com/AnthonyKontos/Visual-Search-Task-Simulation/blob/main/visualSearch.m) | 표시 없음 | 2023-02-11 | PTB-3, 미리 만든 present/absent PNG(회색/검정 직사각형), Y/N 응답, SDT·ROC/AUC 계산 코드 포함. 문자 T/L이 아님 |
| ④ | 비-PTB (figure 기반) | [W-orko/VSearch — `VSearch.m`](https://github.com/W-orko/VSearch/blob/master/VSearch.m) | MIT | 2019-06-03 | 단일 파일, MATLAB figure/`scatter`, pop-out vs conjunction, 세트 크기 4/8/12/16, RT 기울기 그래프. PTB 창이 아님 |
| ⑤ | 비-PTB (figure 기반) | [XinyuLiu86/Visual-Search-Paradigm — `VisualSearchParadigm.m`](https://github.com/XinyuLiu86/Visual-Search-Paradigm/blob/master/VisualSearchParadigm.m) | 표시 없음 | 2018-11-26 | Wallisch 교재 기반 feature vs conjunction, X/O 자극. PTB가 아님 |

### 6-2. 무엇이 들어 있나 (어느 부분을 볼 것인가)

**① vinayrshankar/Flanker-Visual-Search-MATLAB (MIT, 2026-09-07)**
- 진입점 `BehavioralTaskSuite.m`(GUI) 또는 `runVisualSearch.m`. `defaultConfig.m`·`configs/default_config.json`, `generateVisualSearchTrials.m`(연습 16, 세트 크기 5/10/15/20, 세트 크기×목표 유무 칸당 20시행, 본시행 160, 블록 4), `drawVisualSearchArray.m`(세로 T를 `angleDeg=0`, L을 0/90/180/270°로 회전해 `Screen('DrawLine')`로 그림), `openDisplay.m`, `saveSession.m`, `collectQueuedResponse.m`, `docs/TASK_DESIGNS.md`.
- `docs/TASK_DESIGNS.md` 기본값: 고정점 0.5초, 응답 제한 5초, ITI 0.5~0.75초, 항목 크기 0.8°, 탐색 반지름 8°. 시행마다 `layoutSeed`를 저장해 같은 배치를 재현합니다. 응답은 LeftArrow=present / RightArrow=absent. NI-DAQ/Delsys 동기화는 선택 기능이고 기본은 꺼짐(제어판에서 끈 채로 실행).
- 이 과제와 맞는 점: **목표 T + 회전된 L 방해**라는 자극 종류, PTB-3 `Screen('DrawLine')` 그리기, 고정점 500ms가 과제 3.1/3.3과 같습니다. "시행 루프·블록·연습·피드백·CSV 저장"의 뼈대로 가장 완성도가 높습니다.
- 다른 점: 세트 크기 5/10/15/20(과제는 항상 16개), 목표 유무 판단(과제는 T 바닥 좌/우 판단), 사분면별 4개씩·±10px jitter·Rich/Sparse 맥락·2,000/250/500ms 타임라인은 없습니다.

**② KermaniMojtaba/Visual-search-Matlab-Psychtoolbox (표시 없음, 2020-05-20)**
- `ConjunctionSearch(subID)` 진입. `settingsConjunctionSearch.m`에 `imageTarget='T.png'`, `imageDistractor='DC.png'`, `imageDistractor2='T2.png'`, `rotateDistractor=1`, `DisplayTime=0.150`, `setSize=[7]`, `nTrials=10`, `responseKeys={'p','q'}`, `trialTimeout=5`, `timeBetweenTrials=1` 등이 들어 있습니다. `makeSearchDisplayLeft.m`/`makeSearchDisplayRight.m`가 jitter 격자 배치와 방해 자극 회전을 맡고, `Screen('Openwindow')`로 창을 엽니다.
- 주의: 레포에 `.m` 5개만 있고 `images/`(T.png, DC.png, T2.png)와 `results/` 폴더가 없어 이미지를 직접 준비하고 폴더를 만들어야 실행됩니다. 라이선스 표시 없음.

**③ AnthonyKontos/Visual-Search-Task-Simulation (표시 없음, 2023-02-11)**
- `visualSearch(participant_number)`와 `searchSettings.m`. `images/present`·`images/absent`의 PNG를 읽어 `Screen`으로 제시하고, Y(있음)/N(없음) 응답과 RT를 텍스트 파일로 저장하며, README에 SDT·ROC/AUC 계산 설명이 있습니다.
- 다른 점: 자극은 회색/검정 직사각형(색×방향 결합), 창 번호 `1`을 그대로 씀, 사분면 맥락 없음. 라이선스 표시 없음.

**④⑤ 비-PTB 대체 (figure 기반 — PTB 코드가 아니라 발상·분석 참고용)**
- `W-orko/VSearch` (MIT): `VSearch.m` 단일 파일. `VisualSearch()` 함수가 `figure`/`scatter`로 X/O 자극을 띄우고 `waitforbuttonpress`로 반응을 받아 pop-out vs conjunction의 세트 크기별 RT 기울기를 그립니다. PTB 창이 아니므로 이 과제에 바로 옮기려면 2-1의 `Screen('DrawLines')` 그리기로 바꿔야 합니다.
- `XinyuLiu86/Visual-Search-Paradigm` (표시 없음): `VisualSearchParadigm.m` 단일 파일, Wallisch *MATLAB for Neuroscientists* 기반 feature vs conjunction(X/O), 세트 크기 4/8/12/16. 역시 PTB가 아닙니다.

**찾은 범위에서 확인한 한계:** T 목표·L 방해를 PTB-3로 그리는 **완성된 과제 코드**는 ①이 가장 밀접하고, ②③은 PTB-3 결합 탐색의 다른 예시입니다. 과제 3.2의 사분면 Rich/Sparse 맥락·참가자별 counterbalance·위치 반복 최소화·"T 바닥 좌/우" 응답은 어느 저장소에도 없어 본인이 설계해야 합니다.
