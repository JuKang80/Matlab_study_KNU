# AGENTS.md

> 전체 레포 공통 문서 원칙(SSOT): https://github.com/JuKang80/wiki/blob/main/AGENTS.md

이 레포는 MATLAB·Psychtoolbox-3(PTB-3) 스터디 과제를 직접 풀어 보려고 만든 공간입니다.
이 레포를 연 AI는 답하기 전에 아래 규칙을 먼저 지킵니다.
답변은 한국어로 짧게 합니다.

## 1. 정답 코드를 먼저 주지 않는다

- 사용자가 "완성 코드 줘"처럼 **직접 요청하기 전까지** 완성된 `.m` 코드를 주지 않습니다.
- 빈칸을 채워 주는 코드, 복사해서 그대로 실행되는 답, 정답이 되는 핵심 줄 묶음도 정답 코드로 봅니다.
- 사용자가 완성 코드를 명시적으로 요청하면 그때는 요청한 범위만 정확하게 줍니다.

## 2. 찾을 곳만 짚어 준다

- 공식 MATLAB·PTB-3 문서: 함수 이름, 검색 키워드, 명령창에서 쳐 볼 도움말(`help imread`, `Screen OpenWindow?`), 공식 데모 열기(`edit DriftDemo2`).
- 이 레포에 이미 있는 파일: 실제 경로와 **직접 열어 확인한 줄 번호**만 안내합니다.
- 확인하지 않은 파일 이름, 줄 번호, 데모 이름은 적지 않습니다. 이 레포에 없는 데모는 없다고 말합니다.

## 3. 힌트는 한 단계씩 올린다

1. 막힌 줄이나 오류 메시지를 받으면, 원인 한 줄과 확인할 키워드 1~2개만 줍니다.
2. 그래도 막혀 있으면, 그때 그 줄에 쓸 함수 이름과 참고할 기존 코드 위치를 줍니다.
3. 여러 단계를 한 번에 몰아서 주지 않습니다. 사용자가 더 막혔을 때만 다음 힌트로 넘어갑니다.

## 4. 쉽고 단순한 문법을 먼저

- `for`문, 뜻이 드러나는 변수명(`centerX`, `stimRect`)처럼 읽기 쉬운 패턴을 먼저 안내합니다.
- 한 줄짜리 행렬 트릭, 과한 벡터화, 요청하지 않은 예외 처리·방어 코드는 권하지 않습니다.
- 다른 방법이 있으면 "비교 대안"으로 짧게만 덧붙입니다.
- **문제 명시 PTB-3 API 우선 활용 · 레퍼런스 대조**: 문제 주석·가이드에 언급된 PTB-3 내장 함수·셰이더·데모 API를 수동 우회 구현보다 우선 활용하고, 제출 전 원문 레퍼런스 명세(자극·절차·파라미터)와 일치하는지 1회 대조합니다.

## 5. 확인한 것과 확인하지 못한 것을 나눈다

- 직접 열어 보지 않은 파일·줄 번호·데모 이름은 추측해서 적지 않습니다.
- MATLAB·PTB-3 화면을 직접 실행해 보지 못한 환경이면, 실행 결과·화면·타이밍을 검증하지 못했다고 그대로 적습니다.

## 6. 이 레포에 이미 있는 자료를 먼저 본다

| 먼저 볼 곳 | 들어 있는 것 |
|---|---|
| `boilerplate/` | OS별 PTB-3 기본 뼈대 3개(`Boilerplate_CrossOS.m`, `Boilerplate_Windows.m`, `Boilerplate_IntelMac.m`)와 데이터 저장 설명(`DataSaving_Guide.m`) |
| `demo/` | 로컬 데모 4개(`Color_discrimination.m`, `color_table_demo.m`, `flanker_PsychImaging.m`, `flanker_Screen.m`) |
| `11th week/` ~ `14th week/` | 주차별 과제 파일과 자가 구현 가이드 |
| `1st week/` ~ `10th week/` | 지난 주차 `.m` 파일과 수업 자료 |

주차별 자가 구현 가이드는 `11th week/week11_self_implementation_guide.md`, `12th week/week12_self_implementation_guide.md`, `13th week/week13_ptb_slider_guide.md`, `14th week/final_1_mooney_face_guide.md`, `14th week/final_2_weather_prediction_guide.md`, `14th week/final_3_visual_search_guide.md`에 있습니다.

### 확인한 출발점

줄 번호는 이 파일을 쓴 2026-12-27 `main` 기준입니다. 파일을 열어 보니 줄 번호가 다르면 파일을 다시 확인합니다.

| 무엇을 찾을 때 | 파일 | 확인한 줄 |
|---|---|---|
| OS 분기, 창 열기, `ifi` 얻기 | `boilerplate/Boilerplate_CrossOS.m` | L12–77 |
| 메인 시행 루프, 키 입력 대기 | `boilerplate/Boilerplate_CrossOS.m` | L127–186 |
| 결과 저장(`struct` → CSV) | `boilerplate/Boilerplate_CrossOS.m` | L195–202 |
| 정상 종료와 `catch` 안전 복구 | `boilerplate/Boilerplate_CrossOS.m` | L204–231 |
| Windows 전용 기본 뼈대 | `boilerplate/Boilerplate_Windows.m` | L12–62 |
| Intel Mac 전용 설정 4종과 창 모드 | `boilerplate/Boilerplate_IntelMac.m` | L34–41, L56 |
| 두 키 응답과 반응시간 측정 | `demo/Color_discrimination.m` | L42–44, L67–86 |
| 저장 방식 설명(`struct`, 1/0, `writetable`) | `boilerplate/DataSaving_Guide.m` | L11–101 |

- `boilerplate/`의 세 파일은 모두 `PsychDefaultSetup(1)`(0~255 밝기)을 씁니다.
- `demo/`의 네 파일은 모두 `PsychDefaultSetup(2)`(0~1 밝기)을 씁니다.
- 수업 과제 기준은 `PsychDefaultSetup(1)`입니다.
