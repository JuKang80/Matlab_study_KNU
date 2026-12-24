# 기말 과제 2: A weather prediction Task 자가 설계 가이드 (No-Spoiler)

이 문서는 정답 코드나 복사·붙여넣기용 구현을 제공하지 않습니다. **이미 본인 레포(`Matlab_study_KNU`)에 만들어 둔 코드 조각과 공식 Psychtoolbox-3(PTB-3) 도움말/데모 위치**, 그리고 **직접 결정하고 검산해야 할 실험 설계 포인트**만 정리한 문제 2 단독 자가 구현 지도입니다.

- **짝이 되는 문제 파일:** `14th week/final_2_weather_prediction.m` (원문 주석 전용, 실행 코드 0줄)

> **환경 검증 범위 안내:** 본 가이드는 MATLAB / PTB-3 GUI 런타임이 없는 헤드리스 환경에서 작성되었습니다. 아래 표의 **로컬 레포 경로와 줄 번호는 실제 파일에서 직접 확인한 검증 완료 참조**이며, **공식 PTB-3 데모 및 도움말 명령**은 로컬 MATLAB 명령창에서 직접 실행해 확인하는 표준 명령입니다.

---

## 1. 요구사항 체크리스트 & 수치 검산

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
- [ ] **2.3 기타 & 공통 추가 정보:** 시행 유형이 최대한 연속되지 않도록 배열, 자동 진행(휴식/스페이스 진행은 자유), Sun/Rain 키 자유 설정, 데이터 파일 저장, 전체 동작 확인 후 발표용 축소

**모호하거나 스스로 설계해야 할 지점:**
1. **5개 선분 패턴 8개 좌표 설계:** `Final Test.pdf` p.2의 자극 예시를 보고, 8개 패턴 각각의 선분 5개 중심 좌표 `(dx, dy)`와 각도(수직 2개, 105° 2개, 45° 1개)를 미리 정의된 테이블/배열로 구성해야 합니다. 수직 기준 `+105°`와 `-105°` 방향을 확인하고, 8개 패턴이 서로 확실히 구분되면서도 특정 그룹끼리만 닮아 있지 않은지 눈으로 점검하세요.
2. **참가자별 Counterbalance 방식:** 단순 `randperm(8)`은 참가자 수가 적을 때 특정 자극이 확정 조건에 몰릴 수 있습니다. 참가자 번호(`subjectNum`)에 따라 8×8 Latin square(또는 순환 이동) 기반으로 8개 자극을 8개 조건에 균형 매핑하면, 참가자 8명이 모였을 때 모든 자극이 모든 조건에 정확히 1회씩 배정됩니다.
3. **2,000ms 응답 구간의 종료 방식:**
   - **방식 A (고정 2,000ms 유지 — 기저선 3,000ms와 총 길이 일치):** 키를 일찍 눌러도 반응과 RT만 기록해 두고, 2,000ms가 끝날 때까지 자극을 유지한 뒤 250ms 빈 화면으로 전환. *(기저선 시행이 굳이 3,000ms로 맞춰진 이유와 가장 잘 부합합니다.)*
   - **방식 B (응답 즉시 전환):** 키를 누르자마자 250ms 빈 화면 → 500ms 피드백으로 이동.
   - 어느 쪽이든 **2,000ms 안에 응답하지 않았을 때(무응답)** 피드백 문구(`Incorrect` vs `Too Slow` / `No Response`)와 데이터 기록값(`NaN` 등)을 명확히 정해 두어야 합니다.
4. **"유형이 최대한 연속으로 나오지 않도록" 제약 조건:**
   - 4가지 시행 유형 빈도: 확률(240, 37.5%), 기저선(160, 25%), 확정(120, 18.75%), 랜덤(120, 18.75%).
   - 가장 많은 유형(확률)이 전체의 50% 미만(37.5%)이므로, **인접한 두 시행의 유형이 절대 같지 않도록(연속 0회)** 배치하는 것이 수학적으로 가능합니다.
   - 640시행 전체를 단순 셔플 재시도로 통과시키기는 어려우므로, **① 전체를 작은 단위(예: 16시행/32시행)로 나누어 제약 셔플**하거나 **② 매 위치마다 직전 유형을 제외한 후보 중 남은 개수가 많은 유형에 가중치를 두고 뽑는(constrained sampling) 방식**을 설계해 보세요. 추가로 동일 자극 ID(1~8)의 연속 제시도 함께 막을지 결정하세요.
5. **확률 결과(Sun/Rain) 배정 시점:**
   - 매 시행마다 `rand < 0.9`로 즉석 추첨하면 60시행 중 실제로 54/6이 아니라 51/9처럼 어긋날 수 있습니다.
   - 시작 전에 각 자극의 60시행에 대해 **정확한 개수의 Sun/Rain 라벨(예: 54개 Sun + 6개 Rain)을 미리 만들어 섞어 두는 것(pseudorandom)**이 실험 조건 검산에 훨씬 유리합니다.

---

## 2. 어디서 무엇을 참고할까? (검증된 내 레포 + 공식 PTB-3/MATLAB)

### 2-1. 내 레포(`Matlab_study_KNU`) 검증 완료 참조 맵

| 필요한 기능 | 검증된 로컬 파일 경로 | 확인할 줄 번호 | 가져다 쓸 핵심 개념 |
|---|---|---|---|
| **OS 분기 & PTB 창 초기화** | `boilerplate/Boilerplate_CrossOS.m` | L28–77 | `ismac`/`ispc` 자동 분기, `PsychDefaultSetup(1)`, 모니터·색상, `OpenWindow`, `BlendFunction`, `Priority`, `RectCenter`, `ifi` |
| **Windows 제출용 기본 뼈대** | `boilerplate/Boilerplate_Windows.m` | L12–62, L180–216 | Windows 전체화면 기본값, 정상 저장 및 `catch info` 중단 시 `_aborted.csv` 안전 복구 |
| **Intel Mac 테스트용 4종 세팅** | `boilerplate/Boilerplate_IntelMac.m` | L34–41, L56 | `SkipSyncTests=2`, `TextRenderer=0`, `VisualDebugLevel=1`, `ConserveVRAM=64`, 창 모드 `openWindowRect` |
| **조건표 사전 생성 & 시행/휴식 루프** | `boilerplate/Boilerplate_CrossOS.m` | L83–89, L92–186, L195–231 | 시작 전 조건표 생성 아이디어, `fixCoords` + `DrawLines`, 시작/휴식 키 대기, `ESC` 탈출, 안전 저장 |
| **각도별 5개 선분 일괄 그리기** | `4th week/Line_1.m` | L24–40 | 중심 `(cx, cy)`와 각도(`sind`/`cosd`)·길이로 선분 양 끝점 계산 후 `Screen('DrawLines')`로 일괄 그리기 |
| **제한 시간 대기 + `ESC` 감시** | `6th week/Week_6th_Timer.m` | L91–98, L143–204 | `GetSecs - startTime`으로 제한 시간 루프를 돌며 동시에 키 입력·`ESC` 탈출을 감시하는 구조 |
| **프레임 기준 예약 Flip & 피드백** | `9th week/week_9th.m` | L96, L104–133, L170–188 | `ifi = Screen('GetFlipInterval', window)`, `Screen('Flip', window, t + dur - 0.5*ifi)`로 2,000/250/500/250ms 연결 및 피드백 전환 |
| **시드 기록·랜덤 순열·로컬 함수** | `10th week/week10_Jukang.m` | L13–14, L62, L148–176 | `rng('shuffle')` + 시드 기록, `randperm`, 키 대기·CSV 저장을 로컬 함수로 분리, 영문 열 이름 |
| **2지선다 키 매핑 & RT 측정** | `demo/Color_discrimination.m` | L42–44, L67–86 | 두 응답 키(`f`/`j`) + `ESC` 분기 처리와 `secs - startTime` RT 계산 *(주의: 이 데모는 `PsychDefaultSetup(2)` 0~1 색 체계를 쓰므로, 본인 과제에서는 기존 `PsychDefaultSetup(1)` 0~255 체계를 유지할 것)* |
| **데이터 안전 저장 설계 이유** | `boilerplate/DataSaving_Guide.m` | L11–101 | `struct` 필드명=CSV 열 이름, 정답 `1`/`0` 기록, `struct2table(..., 'AsArray', true)`, `writetable` UTF-8, `catch` 복구 순서 |

> **로컬 `demo/` 폴더 확인 결과:** `demo/`에는 `Color_discrimination.m`, `color_table_demo.m`, `flanker_PsychImaging.m`, `flanker_Screen.m` 4개만 있으며, Weather Prediction 전용 로컬 데모는 없습니다.

### 2-2. 표준 공식 PTB-3 / MATLAB 명령창 확인 목록

- **PTB 화면·선분·텍스트 도움말:** `Screen OpenWindow?`, `Screen DrawLines?`, `Screen FillRect?`, `help DrawFormattedText`
- **PTB 입력·타이밍·셔플 도움말:** `help KbCheck`, `help KbName`, `help KbReleaseWait`, `help RestrictKeysForKbCheck`, `help GetSecs`, `help Shuffle`, `help randperm`
- **MATLAB 데이터 저장 도움말:** `help writetable`, `help struct2table`, `help save`
- **표준 공식 PsychDemos (`edit`로 열기):**
  - `edit FastMaskedNoiseDemo` — `ifi` 기반 예약 `Flip` 타이밍 기준 (`9th week/week_9th.m` L116에서도 참고)
  - `edit KbDemo` / `edit DrawFormattedTextDemo` — 키보드 입력 검사 및 화면 텍스트 정렬 옵션

---

## 3. 논리 흐름 (직접 설계할 6단계)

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
6. **자원 해제:** `RestrictKeysForKbCheck([])`, `Priority(0)`, `fclose('all')`, `sca`, `ShowCursor`.

---

## 4. 스스로 결정할 설계 질문

1. **2,000ms 안에 일찍 응답했을 때 남은 시간을 유지할지, 바로 250ms 빈 화면으로 넘어갈지?** (고정 3,000ms SOA vs 자기속도 전환 — 기저선 3,000ms와의 관계를 고려해 선택하고 이유를 설명할 수 있게 정리하세요.)
2. **확률 자극(예: 80/20)에서 피드백 `Correct!`/`Incorrect`의 기준은 무엇인가?** 매 시행에 배정된 실제 결과(Sun/Rain)와 참가자 응답이 일치할 때 `Correct!`를 주는 것이 표준 Weather Prediction Task(확률적 피드백)입니다. 실제 배정 결과 열과 다수 범주(확률 우세 범주) 열을 둘 다 기록해 두면 분석이 깔끔합니다.
3. **발표용 축소 버전은 몇 시행으로 줄일 것인가?** 예: `1/10` 축소(64시행)는 90/10 비율이 6시행에서 정수로 안 떨어지지만, `1/6` 축소(자극당 10시행 → 90/10=9/1, 80/20=8/2, 50/50=5/5, 기저선 20~26시행)를 쓰면 모든 확률 비율이 정확히 정수로 유지됩니다.

---

## 5. 데이터 저장·검산·발표 전 체크리스트

### 5-1. 핵심 CSV 컬럼 설계 아이디어 (영문 필드명 권장 — Windows Excel 호환)

> 모든 열은 **"왜 이 값을 저장했는가?"**를 구술로 바로 답할 수 있는 열만 넣으세요 (`boilerplate/DataSaving_Guide.m` 참고).

- `SubjectID`, `CounterbalanceGroup`, `Trial`, `TrialType` (`Baseline`/`Deterministic`/`Probabilistic`/`Random`), `StimID` (1~8 또는 0), `Contingency` (`100_0`, `90_10`, ..., `Baseline`), `TrueOutcome` (`Sun`/`Rain`/`None`), `RespKey`, `RespCategory`, `Correct` (`1`/`0`/`NaN`), `RT_sec`

### 5-2. Pseudorandom · Counterbalance · 실행 점검

- [ ] **빈도 & 확률 검산:** 저장된 CSV에서 `groupsummary` 또는 `tabulate`로 기저선 160 / 확정 120 / 확률 240 / 랜덤 120 및 자극별 Sun/Rain 비율(100/0, 90/10, 80/20, 50/50)이 정확히 일치하는지 확인했다.
- [ ] **연속성(Pseudorandom) 검산:** 인접 시행의 `TrialType`이 같은 횟수가 0(또는 최소)인지 숫자로 확인했다.
- [ ] **참가자 간 Counterbalance 확인:** 참가자 번호를 `1, 2, 3, ...`으로 바꿔 실행했을 때 8개 자극과 8개 조건의 매핑이 순환·균형 배정되고 결과 파일에 기록되는지 확인했다.
- [ ] **ESC 중단 안전 저장 확인:** 도중에 `ESC`를 눌렀을 때 화면·커서·키 잠금이 정상 복구되고 `_aborted.csv`가 유실 없이 저장되는지 확인했다.
- [ ] **발표용 축소 스위치 분리:** 본 실험 640시행 전체가 정상 동작함을 먼저 검증한 뒤, 상단 파라미터 1~2개만 바꿔 발표용으로 축소 실행할 수 있게 분리했다.
- [ ] **OS 분기 & 로컬 MATLAB/PTB GUI 실행 검증:** 8개 선분 패턴 모양(PDF p.2 대비), 2,000/250/500/250ms 및 기저선 3,000ms 타이밍, 응답 타임아웃 처리를 로컬 MATLAB에서 직접 실행해 확인한다.
