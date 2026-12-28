# 기말 과제 1: Making Mooney Face 자가 설계 가이드 (No-Spoiler)

이 문서는 정답 코드나 복사·붙여넣기용 구현을 제공하지 않습니다. **이미 본인 레포(`Matlab_study_KNU`)에 만들어 둔 코드 조각과 공식 Psychtoolbox-3(PTB-3) 도움말/데모 위치**, 그리고 **직접 결정해야 할 설계 포인트**만 정리한 문제 1 단독 자가 구현 지도입니다.

- **짝이 되는 문제 파일:** `14th week/final_1_mooney_face.m` (원문 주석 전용, 실행 코드 0줄)

> **환경 검증 범위 안내:** 본 가이드는 MATLAB / PTB-3 GUI 런타임이 없는 헤드리스 환경에서 작성되었습니다. 아래 표의 **로컬 레포 경로와 줄 번호는 실제 파일에서 직접 확인한 검증 완료 참조**이며, **공식 PTB-3 데모 및 도움말 명령**은 로컬 MATLAB 명령창에서 직접 실행해 확인하는 표준 명령입니다.

---

## 1. 요구사항 체크리스트 & 모호한 지점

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

---

## 2. 어디서 무엇을 참고할까? (검증된 내 레포 + 공식 PTB-3/MATLAB)

### 2-1. 내 레포(`Matlab_study_KNU`) 검증 완료 참조 맵

| 필요한 기능 | 검증된 로컬 파일 경로 | 확인할 줄 번호 | 가져다 쓸 핵심 개념 |
|---|---|---|---|
| **OS 분기 & PTB 창 초기화** | `boilerplate/Boilerplate_CrossOS.m` | L28–77 | `ismac`/`ispc` 자동 분기, `PsychDefaultSetup(1)`, 모니터·색상, `OpenWindow`, `BlendFunction`, `RectCenter` |
| **Windows 제출용 기본 뼈대** | `boilerplate/Boilerplate_Windows.m` | L12–62 | Windows 전체화면 기본값 및 기본 초기화 흐름 |
| **Intel Mac 테스트용 4종 세팅** | `boilerplate/Boilerplate_IntelMac.m` | L34–41, L56 | `SkipSyncTests=2`, `TextRenderer=0`, `VisualDebugLevel=1`, `ConserveVRAM=64`, 창 모드 `openWindowRect` |
| **외부 이미지 로드 & 텍스처 등록** | `10th week/week10_Jukang.m` | L53–60 | `imread`로 컬러 사진 불러오기, 크기 확인, `CenterRectOnPoint`, `Screen('MakeTexture')`로 GPU 텍스처 생성 |
| **이진 흑백 행렬(0/255) & 텍스처** | `13th week/jukang_13.m` | L44–47 | 조건식으로 `0`/`255` 이진 행렬을 만든 뒤 `Screen('MakeTexture')`로 등록하는 방식 |
| **안내 문구 없이 순수 자극 캡처·저장** | `11th week/jukang_11.m` | L143–152 | `Screen('Flip', window, [], 1)`(dontclear=1) 직후 안내 문구 그리기 전에 `Screen('GetImage')` → `imwrite`로 순수 자극만 저장 |
| **기본 화면 캡처 & 이미지 저장** | `4th week/Line_1.m` | L44–45 | `Screen('GetImage', window)` → `imwrite` 기본 저장 흐름 |

> **로컬 `demo/` 폴더 확인 결과:** `demo/`에는 `Color_discrimination.m`, `color_table_demo.m`, `flanker_PsychImaging.m`, `flanker_Screen.m` 4개만 있으며, Mooney face 전용 로컬 데모는 없습니다.

### 2-2. 표준 공식 PTB-3 / MATLAB 명령창 확인 목록

- **PTB 화면·텍스처·캡처 도움말:** `Screen OpenWindow?`, `Screen MakeTexture?`, `Screen DrawTexture?`, `Screen GetImage?`, `help CreateGLOperator`, `help DrawFormattedText`
- **MATLAB 이미지 로드·변환·저장 도움말:** `help imread`, `help rgb2gray`, `help imgaussfilt`, `help imwrite`
- **표준 공식 PsychDemos / PsychTutorials (`edit`로 열기):**
  - `edit DriftDemo2` — 행렬 생성 → `MakeTexture` → `DrawTexture` 기본 흐름
  - `edit AlphaImageTutorial` — 알파 채널과 `BlendFunction` 원리 (원형/타원형 얼굴 마스크를 덧씌울 때 참고)

---

## 3. 논리 흐름 (직접 설계할 4단계)

1. **준비 단계:** 얼굴 컬러 사진 파일 경로 확인, OS별 PTB 창 설정 준비(`Boilerplate_CrossOS.m` 참고).
2. **로드 및 흑백 전처리 단계:** `imread`로 컬러 이미지 로드 → 2차원 흑백 행렬(0~255 범위 확인)로 변환 → 얼굴 크기가 너무 크면 화면 안에 들어오도록 비율 유지 리사이즈 여부 결정.
3. **Mooney 변환 단계 (스무딩 → 이진화 → PTB 처리):**
   - 먼저 적절한 강도의 블러(가우시안 필터 등)를 적용해 자잘한 픽셀 노이즈를 뭉개 덩어리(음영 블록)로 만듭니다. *(블러 없이 바로 이진화하면 지저분한 점묘화처럼 보여 Mooney face 느낌이 살지 않습니다.)*
   - 임계값(예: 중앙값, 평균 밝기, 또는 직접 조절한 기준값)을 경계로 `0`(검정)과 `255`(흰색) 두 값만 남깁니다.
   - PTB 창에 `MakeTexture` + `DrawTexture` + `Flip`으로 띄워 실제 눈으로 얼굴이 자연스럽게 지각되는지 점검합니다. (안내 문구를 띄울 경우 캡처 **이후**에 그립니다.)
4. **JPG 저장 및 종료 단계:** `Screen('GetImage', window, captureRect)`(또는 변환된 이미지 행렬)을 `imwrite(..., '*.jpg')`로 저장 → 키 입력 확인 후 안전 종료(`RestrictKeysForKbCheck([])`, `sca`, `ShowCursor`).

---

## 4. 스스로 결정할 설계 질문

1. **블러(smoothing)와 임계값(threshold)을 어떻게 정할 것인가?** 고정값(예: 평균/중앙값)으로 할지, 키보드로 실시간 조절하며 눈으로 최적값을 찾을지?
2. **"PTB 함수를 이용한 변환"을 구술로 질문받으면 어떻게 설명할 것인가?** 어느 단계에 어떤 PTB 함수를 썼고, 왜 그 방식을 택했는지 한 문장으로 정리해 두세요.
3. **저장할 JPG의 크기와 비율은 어떻게 맞출 것인가?** 원본 사진의 가로·세로 비율이 찌그러지지 않게 `destRect`를 계산했는지, 불필요한 회색 화면 여백이 같이 캡처되지 않는지 확인하세요.

---

## 5. 제출·발표 전 점검 체크리스트

- [ ] **얼굴 지각성 확인:** 저장된 `.jpg` 파일을 직접 열어 보았을 때, 너무 까맣거나 하얗게 날아가지 않고 흑/백 덩어리만으로 얼굴 윤곽이 자연스럽게 보이는지 확인했다.
- [ ] **안내 문구/여백 혼입 확인:** `Screen('GetImage')` 호출 시점이 안내 문구 출력 이전인지, 얼굴 영역(`captureRect`)만 깔끔하게 저장되었는지 확인했다.
- [ ] **JPG 화질 확인:** `imwrite`로 저장한 `.jpg` 파일에 심한 압축 번짐이 없는지(`'Quality'` 옵션 등) 확인했다.
- [ ] **OS 분기 & `SkipSyncTests` 점검:** 로컬 테스트(Intel Mac 창 모드 `SkipSyncTests=2`)와 제출/발표 환경(Windows 전체 화면 `SkipSyncTests=1` 또는 `0`)이 충돌하지 않도록 `Boilerplate_CrossOS.m` 분기를 유지했다.
- [ ] **안전 종료 확인:** 정상 종료와 `ESC` 중단 모두에서 `try/catch`를 통해 창·커서·키 잠금이 정상 복구되는지 확인했다.
- [ ] **로컬 MATLAB/PTB GUI 실행 검증:** 헤드리스 환경에서는 화면 렌더링과 이미지 품질을 검증할 수 없으므로, 반드시 로컬 MATLAB에서 실행해 결과 `.jpg`를 눈으로 최종 확인한다.

---

## 6. 참고할 수 있는 온라인 공개 코드·데모

> **확인 범위 (2026-12-28):** 아래 링크를 전부 열어 HTTP 200 응답을 확인했고, 각 저장소의 파일 목록과 본문(`moonify.m`, `Make_image.m`, `run.m`, `phase1_recog.m`, `load_mooney.m` 등)을 직접 읽었습니다. LICENSE 파일이 없는 저장소는 **"라이선스 표시 없음"**으로 적었습니다. 이 경우 저작자의 명시적 허락 없이 코드를 그대로 복사·재배포하면 안 되므로 함수 이름과 처리 구조만 참고하세요. 헤드리스 환경이라 MATLAB/PTB-3 실행 검증은 하지 못했습니다.

### 6-1. 한눈에 보기 (강한 순)

| 순 | 구분 | 저장소 · 파일 | 라이선스 | 마지막 커밋 | 이 과제와 맞는 점 / 다른 점 |
|---|---|---|---|---|---|
| ① | 자극 생성 MATLAB (거의 그대로) | [aimwestb/Mooney — `moonify.m`](https://github.com/aimwestb/Mooney/blob/main/moonify.m) | 표시 없음 | 2024-07-17 | `imread` → `rgb2gray` → `imgaussfilt` → `graythresh`(Otsu) → `imbinarize` → `imwrite`. 과제 1.2~1.4와 같은 순서. PTB 함수 없음, Image Processing Toolbox 필요 |
| ② | 자극 생성 MATLAB (논문 부속 코드) | [y-q-l/Mooney_EEG — `code/Make_image.m`](https://github.com/y-q-l/Mooney_EEG/blob/main/code/Make_image.m) | 표시 없음 | 2023-05-11 | 회색 변환 → `histeq` → FFT 가우시안 저역통과(Fc 10:10:80) → 중앙값 임계값 → `im2bw` → jpg 저장. 구형 함수(`isrgb`, `im2bw`) 사용, PTB 함수 없음 |
| ③ | PTB-3 Mooney 제시 과제 | [Niboshi1/insight-mooney — `run.m`](https://github.com/Niboshi1/insight-mooney/blob/main/run.m), [`ptb/phase1/phase1_recog.m`](https://github.com/Niboshi1/insight-mooney/blob/main/ptb/phase1/phase1_recog.m), [`utils/draw/load_mooney.m`](https://github.com/Niboshi1/insight-mooney/blob/main/utils/draw/load_mooney.m) | 표시 없음 | 2026-08-28 | PTB-3 `DrawTexture`로 Mooney 이미지 제시, `KbCheck` 반응, Eyelink/TTL 연동. 자극 **생성** 코드는 없고 자극 이미지 폴더도 레포에 없음 |
| ④ | 완성 Mooney 이미지 + MATLAB 앱 | [wobc/things-mooney — `mooney_toolbox/`](https://github.com/wobc/things-mooney/tree/main/mooney_toolbox) | MIT | 2025-05-28 | MATLAB R2018a+ / Image Processing Toolbox용 `mooney_app.mlapp`(앱 디자이너, 이진 파일)과 `stim/` 완성 이미지. 얼굴 사진 변환 과제용은 아님 |
| — | 비-MATLAB 대체 | [ag-perception-wallis-lab/mooney_maker](https://github.com/ag-perception-wallis-lab/mooney_maker) | MIT | 2026-10-12 | Python 패키지(`pip install mooney_maker`). Mean·Otsu·Canny 등 9가지 임계값 방법 |
| — | 비-MATLAB 대체 | [hoenir/mooneyExp](https://github.com/hoenir/mooneyExp) | MIT | 2021-02-12 | 완성 Mooney/회색 이미지(`img/`), jsPsych 온라인 프리테스트. 자극 생성은 Python 노트북 |

### 6-2. 무엇이 들어 있나 (어느 부분을 볼 것인가)

**① aimwestb/Mooney — `moonify.m` (파일 1개)**
- 함수 하나 `moonify(inputDir, outputDir, smoothingDegree, extension)`: 폴더의 이미지를 읽어 `imread` → `rgb2gray` → `imgaussfilt(gray, smoothingDegree)` → `graythresh` → `imbinarize` → `imwrite`로 `<원본이름>_mooney.<확장자>` 저장.
- 과제 1.2~1.4와 같은 순서(흑백 → 가우시안 블러 → 이진화 → 저장)를 가장 짧게 보여 줍니다. `smoothingDegree`를 바꿔 가며 결과를 눈으로 비교할 때 유용합니다.
- 다른 점: PTB 함수가 전혀 없습니다. 과제 1.3의 "PTB 함수를 이용"은 이 파일에 없으므로, 본 가이드 2-1의 `Screen('MakeTexture')`·`Screen('GetImage')` 흐름(본인 레포 `13th week/jukang_13.m` L44–47, `11th week/jukang_11.m` L143–152)을 이어 붙여야 합니다. `imwrite`에는 `imbinarize` 결과(논리형)를 그대로 넘기므로, 저장된 `.jpg`가 흑백 두 값으로만 나오는지 본인 MATLAB에서 직접 열어 확인하세요.
- 라이선스 표시가 없으니 그대로 복사해 제출물에 넣지 말고, 함수 이름과 처리 순서만 참고하세요.

**② y-q-l/Mooney_EEG — `code/Make_image.m` (나머지는 EEG 분석 스크립트)**
- jpg 폴더를 돌며 `rgb2gray`(이미 회색이면 그대로) → `histeq` → 2차원 FFT 후 주파수 영역 가우시안 저역통과(Fc = 10:10:80 여덟 단계) → `ifft2` → 그레이 영상의 **중앙값(median) ÷ 255**를 임계값으로 `im2bw` → `imwrite(..., 'JPEG')` 저장. 100~1000 px 크기만 처리하는 조건도 들어 있습니다.
- 논문(Lu & Singer, 2023, *Cerebral Cortex*, Eureka effect EEG) 부속 코드이고 README에 DOI가 있습니다. 블러 강도(Fc)를 여러 단계로 만들어 비교하는 방식과 중앙값 임계값을 보여 주는 실제 연구 코드입니다.
- 다른 점: `isrgb`·`im2bw`는 오래된 Image Processing Toolbox 함수이고, PTB 함수는 없습니다. 라이선스 표시 없음.

**③ Niboshi1/insight-mooney — PTB-3 Mooney 인식·기억 과제**
- 진입점 `run.m` → `config.m`(제시 시간, 자극 폴더 등) → `ptb/phase1/phase1_run.m`, `phase1_recog.m` / `phase2/…`. `phase1_recog.m`은 고정점(`draw_cross`) → `Screen('DrawTexture', window, imageTexture)` → `Screen('Flip')` → `KbCheck` 반응 대기 순서입니다.
- `utils/draw/load_mooney.m`은 폴더의 jpg를 `imread` → `imresize` → `Screen('MakeTexture')`로 올리고 `randperm`으로 섞는 부분만 있습니다. **자극을 만드는 코드는 없습니다.**
- 주의: 자극 이미지 폴더 `assets/stimulus_set/soft_norm`이 레포에 없어 파일을 직접 준비해야 합니다. Eyelink(`eyelinkInit`, `eyelinkCalibrate`), `PsychPortAudio`, TTL 함수를 함께 쓰고 `PsychDefaultSetup(2)`·`PsychImaging('OpenWindow')`라 본 과제의 `PsychDefaultSetup(1)`과 다릅니다. 라이선스 표시 없음.

**④ wobc/things-mooney — THINGS-Mooney 데이터베이스 (MIT)**
- `mooney_toolbox/mooney_app.mlapp`은 MATLAB App Designer 앱(파일이 이진 형식이라 MATLAB에서 열어야 코드가 보임; `README`에 MATLAB R2018a+ / Image Processing Toolbox 10.2+ 필요)이고, `stim/mooney`와 `stim/gray`에 완성 Mooney·회색 이미지가 대량으로 들어 있습니다.
- 과제처럼 "내 얼굴 사진 한 장을 변환"하는 용도보다는, 변환 결과가 어떤 모양이어야 하는지 비교할 예시 이미지나 smoothing/threshold 조절 참고용입니다. (Python 웹 GUI도 함께 들어 있음.)

**비-MATLAB 대체 (직접 쓰지는 못하지만 원리 확인용)**
- `ag-perception-wallis-lab/mooney_maker` (Python, MIT, JOV 2026): Mean·Otsu·CannyMaxEdge 등 9가지 smoothing/임계값 기법. 어느 임계값 방법이든 해석률은 비슷하고 **블러(smoothing) 정도가 더 중요하다**는 논문(Reining & Wallis, 2024)의 구현입니다.
- `hoenir/mooneyExp` (MIT): 이미 만들어 둔 Mooney/회색 이미지와 jsPsych 프리테스트, `stimulus_construction/`의 Python 노트북. MATLAB 코드는 PHOG 복잡도 계산 분석용뿐입니다.

**찾은 범위에서 확인한 한계:** MATLAB으로 만든 Mooney **자극 생성** 코드는 위 ①②④가 전부 확인됐고, 그중 PTB 함수로 블러·이진화까지 하는 코드는 없었습니다. PTB-3로 Mooney를 **제시**하는 완성 과제는 ③이 유일하게 확인됐습니다.
