% =========================================================================
% [11주차 과제 요구사항]
% 1. 흰 배경에 검은색 사각형이 랜덤하게 배치되어있는 masking 자극을 만드세요.
% 2. Masking 자극의 전체적인 모양을 원으로 만드세요.
% 3. 자극을 사진으로 저장하세요.
% =========================================================================
%
% =========================================================================
% [11주차 과제 — 초보자용 TMI 완전 해설판 (11_jukang.m 100% 코드 동기화)]
%
% * 이 파일의 실행 코드는 최종 확정된 `11th week/11_jukang.m`과 한 글자도 빠짐없이
%   100% 동일합니다. (주석만 초보자 눈높이에 맞춰 극도로 상세하게 확장한 학습용 버전)
%
% * 이 파일을 읽는 법:
%   - 각 구역마다 [출처]가 적혀 있어 "어디서 가져온 패턴인지 / 본인이 정한 부분인지"
%     바로 구분할 수 있습니다.
%   - 모든 MATLAB / Psychtoolbox(PTB-3) 함수 호출마다:
%       (1) 인자(괄호 안에 넣는 값) 각각의 위치·의미·단위/범위·선택 이유
%       (2) 왜 이 줄이 필요한지(Why)와 빼면 실제로 어떤 에러/화면 이상이 생기는지
%     를 빠짐없이 설명했습니다.
%   - 특히 [Part 4: 원형 Masking 핵심 로직 심화 해설]에서는 모눈종이·쿠키 틀 비유와
%     행렬 크기 변화(50x50 -> 1976x1 -> 4x1976 / 3x1976)를 단계별로 완전히 해부했습니다.
%
% * 전체 실행 흐름 한눈에 보기 (파이프라인 요약):
%   [Part 1] 작업공간·화면 초기화 + 난수 시드 섞기 + OS별(Intel Mac / Windows) 설정
%      ↓
%   [Part 2] PTB 창 열기 + 알파 블렌딩·글자 크기·커서 숨김 + 화면 중앙 좌표 계산
%      ↓
%   [Part 3] 원형 Masking 치수(400px, 8px, 50%) + images 폴더 + SPACE/ESC 키 준비
%      ↓
%   [Part 4] ★핵심★ 50x50 격자 행렬 -> 원형 logical mask(1,976칸) -> 4xN rects & 3xN colors
%            -> 단 1번의 Screen('FillRect') 호출로 원형 Masking 일괄 그리기
%      ↓
%   [Part 5] Screen('Flip', ..., 1)로 화면 출력(백버퍼 유지) -> Screen('GetImage') 전체 창 캡처
%            -> imwrite로 무손실 PNG 저장 -> 캡처 후 하단 안내 문구 표시 & 재 Flip
%      ↓
%   [Part 6] SPACE/ESC 키 대기 -> 커서·우선순위·창 안전 종료 (에러 시 catch에서 동일 복구)
% =========================================================================


%% ========================================================================
% [Part 1] 기본 작업공간 초기화, 난수 시드 섞기, OS별 PTB 환경 설정
% =========================================================================
% [출처]
%   - 초기화 4종(clear/clc/close all/sca): 레포 `boilerplate/Boilerplate_CrossOS.m`,
%     `9th week/week_9th.m`, `10th week/week10_Jukang.m`에서 매주 반복 사용하는 표준 패턴
%   - 난수 초기화(rng('shuffle'), seedInfo = rng): `10th week/week10_Jukang.m` 및
%     작성자 본인의 `11_jukang.m` 패턴
%   - OS 3분기(Intel Mac / Windows / fallback): `11_jukang.m` 전용 크로스-OS 분기
%     (`boilerplate/Boilerplate_IntelMac.m` + `Boilerplate_Windows.m` 통합)
%   - PsychDefaultSetup(1): PTB 공식 `PsychOneliners/PsychDefaultSetup.m`

% [역할] MATLAB 작업공간(Workspace)에 남아 있는 모든 변수를 메모리에서 삭제합니다.
% [왜 / 빼면?] 이전 실행 때 만든 `rects`, `fileName` 같은 변수가 그대로 남아 있으면,
%             이번 코드에 오타가 있어도 옛날 변수값을 몰래 끌어다 써서 버그를 숨기거나
%             행렬 크기가 꼬일 수 있습니다.
clear; 

% [역할] 명령 창(Command Window)에 쌓여 있던 이전 출력 로그를 깨끗이 지웁니다.
% [왜 / 빼면?] 에러가 났을 때 옛날 에러 메시지인지 방금 난 에러인지 헷갈리지 않게 합니다.
%             (실행 결과 자체에는 영향을 주지 않지만 디버깅 가독성이 크게 좋아집니다.)
clc; 

% [역할] 열려 있는 일반 MATLAB 그래프 창(figure)을 모두 닫습니다.
% [왜 / 빼면?] 이전 실습에서 띄워 둔 그림 창이 백그라운드 메모리/화면 포커스를 잡아먹는 것을 막습니다.
close all; 

% [역할] `Screen('CloseAll')`의 공식 축약 명령어로, 열려 있는 모든 Psychtoolbox 창을 닫습니다.
% [왜 / 빼면?] 직전 실행이 에러로 비정상 종료되어 투명하거나 멈춘 PTB 창이 남아 있을 때
%             새 `OpenWindow`가 충돌하는 것을 예방합니다.
sca;

% [역할] MATLAB 의사난수 생성기(Random Number Generator)의 시드(Seed)를 현재 컴퓨터 시각으로 섞습니다.
% [인자 해설]
%   - 1번째 인자 `'shuffle'`: 현재 시계(초/밀리초)를 이용해 매 실행마다 서로 다른 시작점을 뽑으라는 뜻.
% [왜 / 빼면?] MATLAB을 새로 켠 직후에는 시드가 항상 `0`으로 고정되어 있습니다.
%             이 줄이 없으면 프로그램을 몇 번을 다시 실행해도 똑같은 흑백 사각형 패턴만 반복 생성됩니다.
rng('shuffle');

% [역할] 방금 `'shuffle'`로 설정된 난수 생성기의 상태(알고리즘 종류, 시드 번호 `seedInfo.Seed` 등)를
%        구조체(struct) 변수 `seedInfo`에 저장해 둡니다.
% [인자 해설] 인자 없이 `rng`만 호출하면 "현재 난수 설정을 읽어 반환"합니다.
% [왜 / 빼면?] 나중에 논문/보고서나 디버깅에서 "방금 만든 그 랜덤 패턴을 100% 똑같이 다시 재현"하고 싶을 때
%             `rng(seedInfo.Seed)`로 복원할 수 있습니다. (코드 안에서 직접 출력하진 않지만
%             작업공간에 남겨 두어 원할 때 확인할 수 있도록 작성자가 유지한 변수입니다.)
seedInfo = rng; 

% -------------------------------------------------------------------------
% OS별 환경 설정 (Intel Mac 개발용 / Windows 제출·실행용)
% -------------------------------------------------------------------------
% [조건식 해설]
%   - `ismac`: 현재 MATLAB이 macOS에서 돌아가고 있으면 `true(1)`, 아니면 `false(0)` 반환.
%   - `computer('arch')`: 현재 CPU/OS 아키텍처 문자열 반환.
%       * Intel Mac  -> `'maci64'`
%       * Apple Silicon Mac(M1/M2/M3) -> `'maca64'` (또는 Rosetta 실행 시 `'maci64'`)
%       * 64비트 Windows -> `'win64'`
%   - `strcmp(A, B)`: 두 문자열 A와 B가 대소문자까지 완전히 같으면 `true(1)` 반환.
%   - `&&`: 왼쪽과 오른쪽 조건이 **둘 다 참**일 때만 참(단락 평가 AND).
%   - `ispc`: 현재 OS가 Windows이면 `true(1)`, 아니면 `false(0)` 반환.
% [왜 이렇게 3분기하는가?]
%   - 같은 파일 하나로 Intel Mac 노트북에서는 창 모드로 안전하게 개발/테스트하고,
%     제출·발표용 Windows PC에서는 코드를 한 줄도 고치지 않고 곧바로 전체 화면으로 실행하기 위함입니다.
if ismac && strcmp(computer('arch'), 'maci64')
    % [Intel Mac 전용 PTB 4종 호환 세팅]
    % `Screen('Preference', 설정이름, 값)`은 PTB의 전역 내부 옵션을 바꾸는 함수입니다.
    % 반드시 `Screen('OpenWindow', ...)`를 부르기 **전에** 설정해야 적용됩니다.

    % 1) SkipSyncTests = 2 (범위: 0=엄격 검사, 1=경고 후 진행, 2=검사 완전 생략)
    %    [왜 / 빼면?] macOS는 창 합성기(WindowServer)가 화면 갱신에 개입해 PTB의 정밀 수직동기화(VBL)
    %                검사가 자주 실패합니다. 0이나 1이면 창이 아예 안 열리고 빨간 에러로 멈출 수 있습니다.
    Screen('Preference', 'SkipSyncTests', 2);

    % 2) TextRenderer = 0 (0=구형 OS 기본 텍스트 렌더러, 1=신형 고품질 FreeType 플러그인 렌더러)
    %    [왜 / 빼면?] Intel Mac 환경에서는 신형 렌더러(1)로 `DrawFormattedText` 호출 시
    %                폰트 라이브러리 충돌로 MATLAB이 강제 종료(크래시)되는 경우가 있어 0으로 고정합니다.
    Screen('Preference', 'TextRenderer', 0);

    % 3) VisualDebugLevel = 1 (범위: 0~6, 숫자가 작을수록 시각 진단/경고 화면 축소)
    %    [왜 / 빼면?] 기본값(4)에서는 창 열기 직전 파란/빨간 경고 화면이 번쩍이며 불필요하게 지연됩니다.
    %                1은 치명적 오류 외의 시각 경고 화면을 줄여 쾌적하게 열어 줍니다.
    Screen('Preference', 'VisualDebugLevel', 1);

    % 4) ConserveVRAM = 64 (비트 플래그 합; 공식 `PsychDocumentation/ConserveVRAMSettings.m` 참조)
    %    - 값 `64` = `kPsychUseSoftwareRenderer`: macOS 창 모드에서 GPU 하드웨어 드라이버 버그를 피해
    %      Apple 소프트웨어 OpenGL 렌더러를 사용하도록 요청하는 안전 옵션입니다.
    %    - 참고: 값 `1`(`kPsychDisableAUXBuffers`)을 켜지 않았으므로 아래 `Flip`의 `dontclear=1`과
    %      충돌하지 않고 정상 동작합니다.
    Screen('Preference', 'ConserveVRAM', 64);

    % 창 모드 위치·크기 사각형 `[left, top, right, bottom]` (단위: 픽셀, 왼쪽 위가 원점 `(0,0)`)
    % - 가로 `1280 - 0 = 1280 px`, 세로 `800 - 0 = 800 px` 크기의 창을 화면 좌상단에 엽니다.
    % - [왜?] Mac에서 전체 화면이 멈추면 강제 종료가 번거롭고 명령 창을 보기 어려우므로,
    %        개발 중엔 창 모드로 열고 원하면 `[]`로 바꿔 전체 화면 테스트를 할 수 있게 했습니다.
    openWindowRect = [0, 0, 1280, 800]; % 전체 화면 테스트 시 []로 변경
    % 추가 Intel Mac 전용 설정은 여기에 작성
elseif ispc
    % [Windows 전용 설정 (수업 제출·실행 표준 환경)]
    % - SkipSyncTests = 1: 듀얼 모니터나 일반 랩톱에서도 Sync 실패로 튕기지 않게 완화하되,
    %   기본 진단 로그는 유지합니다. (엄격한 본 실험 시에만 0으로 전환)
    Screen('Preference', 'SkipSyncTests', 1);

    % - `openWindowRect = []`: 빈 행렬 `[]`을 `Screen('OpenWindow')`의 4번째 인자로 넘기면
    %   PTB는 "지정 영역 없음 -> 모니터 전체 화면(Fullscreen)"으로 해석합니다.
    %   (공식 데모 `PsychDemos/StereoDemo.m` 등에서도 동일하게 `[]` 사용)
    openWindowRect = [];
    % 추가 Windows 전용 설정은 여기에 작성
else
    % [기타 OS(Apple Silicon Mac, Linux 등) 안전 폴백 설정]
    Screen('Preference', 'SkipSyncTests', 1);
    openWindowRect = [];
end

% [역할] Psychtoolbox 기본 필수 설정을 한 번에 수행합니다.
% [출처] 공식 `PsychOneliners/PsychDefaultSetup.m`
% [인자 해설]
%   - 1번째 인자 `featureLevel = 1` (가능한 값: `0`, `1`, `2`):
%       * `0`: `AssertOpenGL`만 실행 (PTB OpenGL 설치 정상 여부 확인)
%       * `1`: `0`의 기능 + `KbName('UnifyKeyNames')` 실행 (Mac과 Windows의 키 이름 표기를 통일,
%              예: ESC 키를 두 OS 모두에서 `'ESCAPE'`로 동일하게 인식) + **색상 범위 0~255 유지**
%       * `2`: `1`의 기능 + 색상 체계를 `0.0 ~ 1.0` 소수(Normalized)로 변경
% [왜 2가 아니라 1을 선택했는가? / 빼면?]
%   - 1~10주차까지 계속 써 온 익숙한 0~255 색상 체계를 유지하기 위해 `1`을 씁니다.
%     (공식 `HelloShapesDemo.m`은 `PsychDefaultSetup(2)`를 쓰지만 여기선 0~255가 더 직관적입니다.)
%   - 이 줄을 빼면 `KbName('ESCAPE')`가 Windows/Mac 중 한쪽 OS에서 키 이름을 못 찾아 에러가 날 수 있습니다.
PsychDefaultSetup(1); 


%% ========================================================================
% [Part 2] 안전 실행 블록(try) 시작, 화면 창 열기, 렌더링·커서·중심 좌표 준비
% =========================================================================
% [출처]
%   - `try ... catch`: 공식 `PsychDemos/ErrorCatchDemo.m` 및 `boilerplate/Boilerplate_CrossOS.m`
%   - `Screens`/`WhiteIndex`/`BlackIndex`/`OpenWindow`/`RectCenter`:
%     공식 `PsychDemos/ECVP2013/HelloShapesDemo.m` 및 1~10주차 본인 코드

% [역할] `try`와 `catch` 사이에 있는 코드를 실행하다가 에러가 발생하면 즉시 `catch info`로 점프합니다.
% [왜 / 빼면?] PTB 창(특히 Windows 전체 화면)이 열린 상태에서 코드 에러가 나면,
%             화면이 까맣거나 회색으로 굳은 채 마우스 커서와 키보드가 잠겨 컴퓨터를 못 쓰게 될 수 있습니다.
%             `try/catch`는 어떤 에러가 나도 마지막에 `sca; ShowCursor;`를 실행해 안전 탈출시켜 줍니다.
try 
    % ---------------------------------------------------------------------
    % 2-1. 모니터 번호 조회 및 기본 색상(흰색·검은색·회색) 계산
    % ---------------------------------------------------------------------

    % [역할] 현재 컴퓨터에 연결된 모든 디스플레이의 번호 배열을 가져옵니다.
    %        예: 모니터 1대 -> Windows `[0]`, macOS `[0]` / 듀얼 모니터 -> `[0, 1]` 또는 `[0, 1, 2]`
    % [왜?] 번호를 `0`으로 고정(하드코딩)하면 외부 실험 모니터가 연결된 환경에서 엉뚱한 화면에 뜹니다.
    screens      = Screen('Screens');       

    % [역할] 연결된 모니터 번호 중 가장 큰 번호를 선택합니다.
    % [인자 해설] `max(screens)`: 배열에서 최댓값 반환.
    % [왜?] 실험실 듀얼 모니터 환경에서는 주 화면(제어용)이 작은 번호, 피험자용 외부 모니터가 큰 번호로
    %      할당되므로 `max(screens)`가 Psychtoolbox의 표준 관례입니다(`HelloShapesDemo.m` L8 동일).
    screenNumber = max(screens);             

    % [역할] 선택한 모니터(`screenNumber`)에서 가장 밝은 흰색을 뜻하는 숫자(8비트 기준 `255`)를 구합니다.
    % [인자 해설] 1번째 인자 `screenNumber`: 색상 깊이를 조회할 모니터 번호.
    % [왜?] 모니터/설정에 따라 흰색이 255일 수도, 1.0일 수도 있으므로 숫자 `255`를 직접 쓰지 않고 조회합니다.
    white        = WhiteIndex(screenNumber); 

    % [역할] 선택한 모니터에서 가장 어두운 검은색 숫자(보통 `0`)를 구합니다.
    black        = BlackIndex(screenNumber); 

    % [역할] 흰색(`255`)의 절반인 중간 회색(`127.5`, 화면 출력 시 8비트 반올림 `128`)을 계산합니다.
    % [왜?]
    %   1) 과제 참고 이미지가 회색 배경 중앙에 흰/검 원형 Masking이 놓인 구도입니다.
    %   2) 인지실험에서 배경이 순백(255)이나 순흑(0)이면 눈부심·잔상(교란 변인)이 생기고,
    %      원형 자극 안의 흰색·검은색 사각형과 배경 경계가 섞여 버립니다. 중간 회색은 양쪽 모두와 대비가 뚜렷합니다.
    gray         = white / 2;   

    % ---------------------------------------------------------------------
    % 2-2. PTB 창 열기 및 그리기 품질/커서 기본 설정
    % ---------------------------------------------------------------------

    % [역할] 실제 자극을 그릴 OpenGL 화면 창을 엽니다.
    % [인자 해설] `Screen('OpenWindow', windowPtrOrScreenNumber [,color] [,rect])`
    %   - 1번째 `'OpenWindow'`: 창을 열라는 Screen 하위 명령어 문자열
    %   - 2번째 `screenNumber`: 어느 모니터에 열지 지정
    %   - 3번째 `gray`: 창을 열 때 초기 배경색(스칼라 `127.5`를 주면 R=G=B=127.5인 회색으로 채워짐)
    %   - 4번째 `openWindowRect`: 창 크기 `[left, top, right, bottom]`
    %       * Intel Mac에서는 `[0, 0, 1280, 800]` (창 모드)
    %       * Windows에서는 `[]` (전체 화면)
    % [반환값 해설]
    %   - `window`: 방금 열린 창을 가리키는 고유 번호(창 핸들, window pointer; 보통 `10` 같은 정수).
    %               앞으로 모든 그리기·Flip·캡처 명령에 "어느 창에 작업할지" 알려주는 주민등록번호 역할!
    %   - `windowRect`: 실제 열린 창의 픽셀 영역 `[left, top, right, bottom]` (예: `[0, 0, 1280, 800]` 또는 `[0, 0, 1920, 1080]`)
    [window, windowRect] = Screen('OpenWindow', screenNumber, gray, openWindowRect); 

    % [역할] OpenGL 알파 블렌딩(투명도 혼합 규칙)을 활성화합니다.
    % [출처] `boilerplate/Boilerplate_CrossOS.m`, `9th week/week_9th.m`, `10th week/week10_Jukang.m`
    % [인자 해설] `Screen('BlendFunction', windowPtr, sourceFactorNew, destinationFactorNew)`
    %   - 2번째 `window`: 적용할 PTB 창 핸들
    %   - 3번째 `'GL_SRC_ALPHA'`: 새로 그릴 픽셀(Source)에 자기 투명도 `alpha(0~1)`를 곱함
    %   - 4번째 `'GL_ONE_MINUS_SRC_ALPHA'`: 기존 배경 픽셀(Destination)에 `(1 - alpha)`를 곱해 더함
    %   - 최종 공식: `최종색 = alpha * 새색 + (1 - alpha) * 기존배경색`
    % [왜 / 빼면?]
    %   - 아래 `DrawFormattedText`로 하단 안내 문구를 그릴 때, 글자 테두리의 반투명 픽셀(안티앨리어싱)이
    %     회색 배경과 부드럽게 섞여 또렷하게 보입니다. 빼면 글자 가장자리가 거칠거나 네모난 자국이 남을 수 있습니다.
    %   - 주의: 흑백 사각형을 그리는 `Screen('FillRect', window, colors, rects)`에서 `colors`는 3행(RGB)이라
    %     암묵적 `alpha = 1.0`(완전 불투명)이므로 사각형은 배경이 비치지 않고 선명한 순백/순흑으로 그려집니다.
    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');

    % [역할] 이 창에서 `DrawFormattedText` 등이 사용할 기본 글자 크기를 `24` 포인트(픽셀 근사)로 고정합니다.
    % [인자 해설]
    %   - 2번째 `window`: 대상 창 핸들
    %   - 3번째 `24`: 글자 크기(양의 정수)
    % [왜 / 빼면?] 지정하지 않으면 OS 기본 글꼴 크기가 제멋대로 적용되어, Windows에서는 글자가 너무 크거나
    %             작고 Intel Mac(`TextRenderer=0`)에서는 하단 `screenHeight - 40` 위치에서 잘릴 수 있습니다.
    Screen('TextSize', window, 24);

    % [역할] 실험 창이 떠 있는 동안 마우스 화살표 커서를 화면에서 숨깁니다.
    % [왜 / 빼면?]
    %   1) 자극을 눈으로 확인할 때 마우스 커서가 원형 Masking 위에 얹혀 시선을 방해합니다.
    %   2) 아래 종료/catch 블록의 `ShowCursor`와 짝(Hide -> Show)을 맞추는 것이 PTB 안전 규칙입니다.
    HideCursor;

    % ---------------------------------------------------------------------
    % 2-3. 창 해상도 및 화면 정중앙 좌표 계산
    % ---------------------------------------------------------------------

    % [역할] `windowRect = [left, top, right, bottom]`에서 4번째 값(`bottom` = 화면 세로 높이, px)을 꺼냅니다.
    % [왜?] 하단 안내 문구의 Y 좌표(`screenHeight - 40`)를 모니터 해상도가 바뀌어도 자동으로 맞추기 위함입니다.
    screenHeight = windowRect(4); % 화면 세로 

    % [역할] `windowRect`의 3번째 값(`right` = 화면 가로 너비, px)을 꺼냅니다.
    % [참고] 이 스크립트에서는 직접 참조하지 않지만, 창 크기 정보를 세로와 쌍으로 확인하기 위해 보관합니다.
    screenWidth = windowRect(3); % 화면 가로

    % [역할] `windowRect` 사각형의 정중앙 좌표 `(centerX, centerY)`를 계산해 반환합니다.
    % [출처] PTB 기본 유틸리티 `PsychRects/RectCenter.m`
    % [계산식] 내부적으로 `centerX = (left + right) / 2`, `centerY = (top + bottom) / 2`를 수행합니다.
    %         예: `[0, 0, 1280, 800]` -> `centerX = 640`, `centerY = 400`.
    % [왜?] 좌표를 `640, 400`처럼 숫자로 박아두면 Windows(1920x1080)에서 원이 왼쪽 위로 쏠려 버립니다.
    [centerX, centerY] = RectCenter(windowRect);

    % [역할] 혹시 해상도가 홀수여도 중심 좌표가 `640.5` 같은 소수가 되지 않도록 가장 가까운 정수로 반올림합니다.
    % [왜 / 빼면?] 사각형 격자 좌표가 `0.5` 픽셀씩 어긋나면 격자 경계가 미세하게 흐려지거나 1픽셀 비대칭이 생깁니다.
    centerX = round(centerX); % 정수 계산이 깔끔해 보여서 round를 통해 정수로 반올림했다. 
    centerY = round(centerY); % 정수로 반올림 


%% ========================================================================
% [Part 3] Masking 자극 치수, 이미지 저장 폴더, 종료 키 설정
% =========================================================================
% [출처]
%   - 파라미터 변수명(`stimulusSize`, `cellSize`, `radius`, `blackProbability`) 및 키 설정:
%     작성자 본인 코드(`11_jukang.m`, `9th week/week_9th.m`, `10th week/week10_Jukang.m`)

    % [역할] 원형 Masking 자극 전체의 지름(단위: 픽셀).
    % [왜 400인가?] 1280x800 창과 1920x1080 전체 화면 양쪽 모두에서 중앙에 넉넉히 들어오면서,
    %              아래 `cellSize = 8`로 딱 나누어떨어지는(`400 / 8 = 50`) 깔끔한 크기입니다.
    stimulusSize = 400; % 마스킹 원의 지름 길이 

    % [역할] 원 안을 채우는 작은 흑백 정사각형 1칸의 가로=세로 길이(단위: 픽셀).
    % [중요 제약!] `stimulusSize`가 `cellSize`로 **정확히 나누어떨어져야** 합니다 (`mod(400, 8) == 0`).
    %             만약 `cellSize = 9`처럼 나누어떨어지지 않으면 `numCells = 44.444...`가 되어
    %             `1:numCells`가 `1:44`로 잘리고, 오른쪽·아래쪽에 빈 틈이 생겨 좌우/상하 대칭이 깨집니다!
    % [조절 팁] `4`로 줄이면 100x100 격자로 더 촘촘한 노이즈가 되고, `10`으로 늘리면 40x40으로 굵어집니다.
    cellSize = 8; % 개별 흑백 사각형 한 칸의 가로 길이. 4로 설정하면 더 촘촘하게 나온다. 

    % [역할] 원형 Masking의 반지름(`400 / 2 = 200 px`).
    % [왜?] 원의 방정식 `(x - centerX)^2 + (y - centerY)^2 <= radius^2`에서 안/밖 판정 기준으로 씁니다.
    radius = stimulusSize / 2; % 마스킹 원 반지름 

    % [역할] 원 안쪽의 각 정사각형 칸이 검은색(`black`)으로 칠해질 확률 (범위: `0.0 ~ 1.0`).
    % [왜 0.5인가?] `0.5`(50%)로 두면 흰 칸과 검은 칸의 기대 비율이 50:50이 되어,
    %              전체 자극이 지나치게 밝거나 어둡게 치우치지 않는 표준 이진 노이즈(Binary Noise)가 됩니다.
    blackProbability = 0.5; 

    % [역할] 원이 꼭 맞게 들어가는 `400 x 400` 정사각형 모눈종이(격자)의 **왼쪽 상단 모서리 좌표** 계산.
    % [계산 예] `centerX = 640, centerY = 400, radius = 200`이라면:
    %           - `gridLeft = 640 - 200 = 440` (격자의 가장 왼쪽 X)
    %           - `gridTop  = 400 - 200 = 200` (격자의 가장 위쪽 Y)
    %           - 따라서 격자 전체 범위는 X: `440 ~ 840`, Y: `200 ~ 600` (정확히 화면 정중앙 대칭!)
    gridLeft = centerX - radius; 
    gridTop = centerY - radius; 

    % [역할] 가로/세로 각각 몇 칸의 사각형이 들어가는지 계산 (`400 / 8 = 50`칸 -> 총 `50 x 50 = 2,500`칸).
    numCells = stimulusSize / cellSize; % 400/8 = 50칸 (가로 50칸 X 세로 50칸)

    % ---------------------------------------------------------------------
    % 3-1. 캡처한 PNG 사진을 저장할 `images` 폴더 자동 준비
    % ---------------------------------------------------------------------
    % [출처] `10th week/week10_Jukang.m` L39~42, `boilerplate/Boilerplate_CrossOS.m` L108~111

    % [역할] 현재 MATLAB 작업 폴더(`pwd`) 아래에 `'images'` 하위 경로를 OS에 맞게 합쳐 만듭니다.
    % [인자 해설] `fullfile(폴더1, 폴더2, ...)`:
    %   - macOS에서는 `'/'`로 연결 (예: `'/Users/.../11th week/images'`)
    %   - Windows에서는 `'\'`로 연결 (예: `'C:\...\11th week\images'`)
    % [왜?] `'images/파일명'`처럼 슬래시를 직접 쓰면 OS 이동 시 경로 오류가 날 수 있어 `fullfile`을 씁니다.
    saveFolder = fullfile(pwd, 'images');

    % [역할] `saveFolder` 폴더가 실제로 존재하지 않으면(`~isfolder(...)`) 새로 생성(`mkdir`)합니다.
    % [왜 / 빼면?] 폴더가 없는 상태에서 `imwrite(imgArray, savePath)`를 호출하면
    %             "파일을 쓰기 위해 열 수 없습니다" 에러가 나며 저장이 실패합니다.
    if ~isfolder(saveFolder)
        mkdir(saveFolder);
    end

    % ---------------------------------------------------------------------
    % 3-2. 자극 확인 후 종료에 사용할 키보드 키 코드 준비
    % ---------------------------------------------------------------------
    % [출처] `9th week/week_9th.m` L63~64, `10th week/week10_Jukang.m` L63~68

    % [역할] `'space'` 키와 `'ESCAPE'` 키에 해당하는 키보드 숫자 코드(배열 인덱스)를 조회합니다.
    % [인자 해설] `KbName('키이름')`: 위 `PsychDefaultSetup(1)` 덕분에 Mac/Windows 모두 동일 이름 사용 가능.
    % [왜?] 나중에 `KbCheck`가 돌려주는 256칸 논리 배열 `keyCode`에서 "스페이스바가 눌렸나?"를
    %      `keyCode(spaceKey)` 한 줄로 확인하기 위해 미리 번호를 뽑아 둡니다.
    spaceKey = KbName('space'); % 보고싶은만큼 보고 종료하기 위해 넣었다. 
    escKey   = KbName('ESCAPE'); % 강제종료(?) 느낌으로 넣었다. 
    % 현재 과제에선 크게 이 둘의 구분이 의미가 없을 수 있겠지만 일단 이전부터 esc 종료를 넣어왔기에 유지했다. 

    % [역할] 지금 이 순간 눌려 있는 모든 키보드 키에서 손이 떨어질 때까지 기다립니다.
    % [왜 / 빼면?] MATLAB 편집기에서 단축키(F5 등)나 Enter를 눌러 스크립트를 실행한 직후
    %             잔여 키 신호가 남아 있으면, 자극을 보기도 전에 종료 루프가 즉시 끝나 버릴 수 있습니다.
    KbReleaseWait; % 시작 전 혹시 눌린 키 입력을 방지하기 위함이다. 


%% ========================================================================
% [Part 4] ★★★ 원형 Masking 자극 핵심 로직 (TMI 심화 해설) ★★★
% =========================================================================
% [출처]
%   - 일괄 사각형 그리기(`FillRect`에 `4xN rects`와 `3xN colors` 전달):
%     PTB 공식 `Screen('FillRect?')` 다중 사각형 스펙 (`11th week` 배열 기반 배치 그리기 표준)
%   - 대조 참고용 공식 PTB 데모: `PsychDemos/FastMaskedNoiseDemo.m` (아래 비교표 참조)
%
% ┌───────────────────────────────────────────────────────────────────────┐
% │ ★ 처음 보는 사람을 위한 원형 Masking 직관 비유 (4단계로 이해하기) ★     │
% │                                                                       │
% │  1) [회색 도화지 깔기]                                                 │
% │     먼저 화면 전체를 회색으로 칠합니다. (원 바깥쪽은 아예 안 그릴 거라   │
% │     자동으로 회색 배경으로 남게 됩니다!)                                │
% │                                                                       │
% │  2) [50x50 모눈종이 펼치기]  --> `meshgrid`, `x1`, `y1`               │
% │     화면 정중앙에 400x400px 정사각형 모눈종이(가로 50칸 x 세로 50칸 =   │
% │     총 2,500칸, 한 칸은 8x8px)를 머릿속(행렬)에 펼쳐 놓고,              │
% │     모든 칸의 왼쪽 위 좌표(x1, y1)와 정중앙 좌표(cellCenterX, Y)를     │
% │     한 번에 계산합니다.                                                │
% │                                                                       │
% │  3) [동그란 쿠키 틀(스텐실) 찍기]  --> `insideMask`                    │
% │     각 칸의 중심에서 화면 중심까지의 거리 제곱 `dx^2 + dy^2`이          │
% │     반지름 제곱 `200^2` 이하인 칸만 `true(1)`로 표시합니다.             │
% │     2,500칸 중 원 안에 들어오는 **1,976칸만 살아남고**,                │
% │     원 바깥 모서리 524칸은 `false(0)`로 버려집니다!                    │
% │                                                                       │
% │  4) [동전 던지기 + 도장 한 번에 찍기]  --> `blackMask`, `FillRect`     │
% │     살아남은 1,976칸은 기본이 흰색(255)인데, 각 칸마다 0~1 난수를 뽑아  │
% │     0.5보다 작으면 검은색(0)으로 바꿉니다.                             │
% │     그리고 1,976칸의 위치표 `rects`(4x1976)와 색깔표 `colors`(3x1976)를 │
% │     `Screen('FillRect')`에 **딱 한 번** 넘기면 원형 Masking 완성!       │
% └───────────────────────────────────────────────────────────────────────┘
%
% [행렬 크기 & 데이터 흐름 파이프라인 (실제 숫자 기준: 400px / 8px = 50칸)]
%
%   (1) meshgrid(1:50, 1:50)  --->  cellCols (50x50), cellRows (50x50)
%   (2) 픽셀 좌표 변환         --->  x1, y1, cellCenterX, cellCenterY (모두 50x50)
%   (3) 원 안쪽 판정           --->  insideMask (50x50 logical; true=1976개, false=524개)
%   (4) 논리 인덱싱(열 우선!)  --->  cellX1 = x1(insideMask)   -> 1976x1 열벡터
%                                    cellY1 = y1(insideMask)   -> 1976x1 열벡터
%   (5) FillRect용 위치 행렬   --->  rects  = [x1; y1; x2; y2] -> 4 x 1976 행렬
%   (6) 랜덤 흑백 색상 배정    --->  cellColors (50x50, 값 0 또는 255)
%                                    cellColors(insideMask)'   -> 1 x 1976 행벡터
%                                    colors = repmat(...,3,1)  -> 3 x 1976 행렬 (RGB)
%   (7) 일괄 렌더링            --->  Screen('FillRect', window, colors, rects)
%                                    (열 k의 colors(:,k) 색으로 열 k의 rects(:,k) 사각형을 그림!)
%
% [알파 블렌딩·그리기 순서(Draw Order) 정리]
%   1. `FillRect(window, gray)`          -> 백버퍼 전체를 회색(127.5)으로 초기화
%   2. `FillRect(window, colors, rects)` -> 백버퍼 중앙에 원 안 1,976개 흑/백 사각형 덧그림
%      (colors가 3행 RGB라 알파=1.0 불투명 -> 회색 위를 깔끔하게 덮어씀, 원 바깥은 회색 유지)
%   3. `Flip(window, [], 1)`             -> 화면 표시 + 백버퍼 내용 유지(`dontclear=1`)
%   4. `GetImage(window)` + `imwrite`    -> 글자 없는 깨끗한 원형 자극 화면만 캡처·저장
%   5. `DrawFormattedText` + `Flip`      -> 유지된 백버퍼 위에 하단 안내 글자만 얹어 표시
%
% [참고: 공식 `FastMaskedNoiseDemo.m`의 알파 Aperture 방식과 무엇이 다른가?]
%   - `FastMaskedNoiseDemo.m`은 (a) 노이즈 텍스처를 그린 뒤 (b) 가운데 구멍만 투명(`alpha=0`)하고
%     바깥은 불투명(`alpha=255`)한 회색 오프스크린 창(`OpenOffscreenWindow` + `FillOval`)을
%     알파 블렌딩으로 덮어씌워 원을 자릅니다. -> 경계가 매끈한 동적(매 프레임 바뀌는) 노이즈에 유리하지만
%     텍스처 생성/해제와 오프스크린 알파 채널 관리가 복잡합니다.
%   - 반면 본 코드(`11_jukang.m`)는 알파 구멍을 뚫는 대신 **수학적으로 원 안쪽 셀만 선별(`insideMask`)해
%     `FillRect` 한 번으로 그리는 방식**입니다. 정지 자극 1장을 만들 때 훨씬 짧고 투명하며,
%     모든 셀의 위치·색이 MATLAB 행렬로 그대로 남아 구술 설명과 검증이 매우 쉽습니다.
% =========================================================================

    % [역할] 백버퍼(보이지 않는 뒷면 캔버스) 전체를 회색(`gray`)으로 덮어 초기화합니다.
    % [인자 해설] `Screen('FillRect', windowPtr [,color] [,rect])`
    %   - 2번째 `window`: 그릴 대상 창
    %   - 3번째 `gray`: 채울 색상(127.5 -> R=G=B=127.5 회색)
    %   - 4번째 `rect` 생략: 생략하면 창 전체를 채웁니다.
    % [왜 / 빼면?] 원 바깥쪽 셀은 아래에서 그리지 않고 건너뛰므로, 바탕이 깨끗한 회색이어야
    %             회색 배경 위에 원형 Masking이 또렷하게 떠오릅니다.
    Screen('FillRect', window, gray);

    % [역할] 1부터 `numCells`(50)까지의 열 번호 행렬 `cellCols`와 행 번호 행렬 `cellRows`를 만듭니다.
    % [인자 해설] `[X, Y] = meshgrid(x벡터, y벡터)`
    %   - 1번째 인자 `1:numCells` (`[1, 2, ..., 50]`): 가로 방향(열, Column) 인덱스 목록
    %   - 2번째 인자 `1:numCells` (`[1, 2, ..., 50]`): 세로 방향(행, Row) 인덱스 목록
    % [결과 모양 예시 (만약 numCells = 3이라면)]
    %   cellCols = [1 2 3;      cellRows = [1 1 1;
    %               1 2 3;                  2 2 2;
    %               1 2 3]                  3 3 3]
    %   -> `(r행, c열)` 위치에는 항상 `cellRows(r,c) = r`, `cellCols(r,c) = c`가 들어 있습니다!
    % [왜 / 빼면?] 이중 `for`문(`for r=1:50, for c=1:50`)을 돌리지 않고도 2,500칸의 좌표를
    %             행렬 연산 한 줄로 동시에 계산하기 위한 출발점입니다.
    [cellCols, cellRows] = meshgrid(1:numCells, 1:numCells);

    % [역할] 2,500개 각 칸의 **왼쪽 상단 모서리 X, Y 픽셀 좌표**를 한 번에 계산합니다.
    % [왜 `(cellCols - 1)`에서 1을 빼는가?]
    %   - MATLAB 인덱스는 `1`부터 시작합니다(`1, 2, ..., 50`).
    %   - 1번째 칸(`cellCols = 1`)은 격자 시작점 `gridLeft`에서 `0`px 이동한 곳에 놓여야 합니다!
    %     * 1번째 칸: `gridLeft + (1 - 1) * 8 = 440` (끝: 448)
    %     * 2번째 칸: `gridLeft + (2 - 1) * 8 = 448` (끝: 456)
    %     * ...
    %     * 50번째 칸: `gridLeft + (50 - 1) * 8 = 832` (끝: 840 = `centerX + 200`!)
    %   - 만약 `- 1`을 빼먹으면 전체 격자가 오른쪽·아래쪽으로 `8px`(1칸) 밀려 원 중심이 어긋납니다.
    %   - 참고: PTB 화면 좌표계는 **오른쪽이 +X, 아래쪽이 +Y**입니다(수학 그래프와 Y 방향이 반대!).
    x1 = gridLeft + (cellCols - 1) * cellSize;
    y1 = gridTop + (cellRows - 1) * cellSize;

    % [역할] 2,500개 각 정사각형 칸의 **정중앙 X, Y 픽셀 좌표**를 계산합니다.
    % [계산 원리] 왼쪽 끝 `x1`에서 가로 길이의 절반(`cellSize / 2 = 4px`)을 더하면 칸의 중심 X가 됩니다.
    % [왜 좌상단 `(x1, y1)`이 아니라 칸의 중심 `(cellCenterX, cellCenterY)`로 원 안/밖을 판정하는가?]
    %   - 만약 왼쪽 상단 모서리 `(x1, y1)`을 기준으로 판정하면, 오른쪽·아래쪽 끝 칸들은 모서리가
    %     원 안에 있어도 몸통이 밖으로 삐져나오고 왼쪽·위쪽은 잘려 **좌우/상하 비대칭 원**이 됩니다!
    %   - 칸의 중심을 기준으로 판정해야 1번째 칸(중심 `-196px`)과 50번째 칸(중심 `+196px`)의 거리가
    %     정확히 같아져 완벽한 상하좌우 대칭 원이 만들어집니다.
    cellCenterX = x1 + cellSize / 2; 
    cellCenterY = y1 + cellSize / 2; 

    % [역할] 각 칸의 중심이 반지름 `radius`(200px) 원 안에 들어오는지 판정하는 **50x50 논리 행렬(Logical Mask)** 생성.
    % [수학 원리 — 피타고라스 정리 & 원의 방정식]
    %   - 화면 중심 `(centerX, centerY)`에서 칸 중심 `(cellCenterX, cellCenterY)`까지의 거리 `d`는:
    %       `d = sqrt((cellCenterX - centerX)^2 + (cellCenterY - centerY)^2)`
    %   - 원 안쪽 조건은 `d <= radius`인데, 양변이 모두 0 이상이므로 제곱해도 부등호가 100% 똑같습니다:
    %       `(cellCenterX - centerX)^2 + (cellCenterY - centerY)^2 <= radius^2`
    %   - 제곱근 `sqrt()`를 생략하면 수식이 깔끔하고 불필요한 제곱근 연산을 피할 수 있습니다.
    % [문법 주의 — 왜 `.^2`에 점(`.`)이 붙고 `radius^2`엔 안 붙는가?]
    %   - `cellCenterX - centerX`는 `50 x 50` 행렬입니다!
    %   - `.^2` (원소별 제곱): 2,500개 칸 **각각의 숫자**를 제곱합니다. (우리가 원하는 계산!)
    %   - 만약 점을 빼고 `^2`를 쓰면 행렬 곱셈 `A * A`가 되어 완전히 엉뚱한 값이 나옵니다!
    %   - 반면 `radius`는 숫자 1개(스칼라 `200`)이므로 `radius^2`는 그냥 `200 * 200 = 40000`입니다.
    % [결과] `insideMask`는 `50 x 50` 크기의 `logical` 행렬 (`true=1`이 1,976개, `false=0`이 524개).
    insideMask = (cellCenterX - centerX).^2 + (cellCenterY - centerY).^2 <= radius^2; 

    % [역할] `insideMask`가 `true`(원 안쪽)인 칸의 좌상단 좌표 `x1`, `y1`만 쏙 골라냅니다(Logical Indexing).
    % [동작 원리 — 매우 중요!]
    %   - MATLAB에서 `행렬(논리마스크)`을 쓰면, `true`인 칸들의 값만 **열 우선 순서(Column-Major Order:
    %     1열 위->아래, 그다음 2열 위->아래 ...)**로 차례대로 꺼내 **1열짜리 세로 벡터(`1976 x 1`)**로 돌려줍니다.
    %   - `x1(insideMask)`와 `y1(insideMask)`는 똑같은 `insideMask`를 썼기 때문에
    %     `cellX1(k)`와 `cellY1(k)`는 100% 같은 `k`번째 사각형의 `(x1, y1)` 짝이 보장됩니다!
    cellX1 = x1(insideMask);
    cellY1 = y1(insideMask); 

    % [역할] `Screen('FillRect')`가 요구하는 **`4 x N` (`4 x 1976`) 사각형 좌표 행렬**을 조립합니다.
    % [PTB 공식 스펙 — `Screen('FillRect?')`]
    %   - 사각형 1개일 때는 `[left, top, right, bottom]`(1x4 또는 4x1)이지만,
    %     사각형 `N`개를 한 번에 그리려면 **반드시 `4 x N` 행렬**로 넘겨야 합니다!
    %       * 1행: 모든 사각형의 `left`   (`x1`)
    %       * 2행: 모든 사각형의 `top`    (`y1`)
    %       * 3행: 모든 사각형의 `right`  (`x1 + cellSize`)
    %       * 4행: 모든 사각형의 `bottom` (`y1 + cellSize`)
    %     즉, `k`번째 열 `rects(:, k)`가 `k`번째 사각형의 `[left; top; right; bottom]`이 됩니다.
    % [문법 기호 완전 해부]
    %   - `cellX1(:)`: 어떤 모양의 배열이든 무조건 세로 1열(`N x 1`)로 펴는 안전 습관
    %   - `'` (전치, Transpose): 세로(`N x 1`)를 가로 1행(`1 x N`)으로 눕힙니다.
    %   - `;` (세미콜론): 행(줄)을 바꿔 **아래로 쌓기(세로 연결)**!
    %     ★ 주의: 여기서 세미콜론 `;` 대신 쉼표 `,`를 쓰면 가로로 이어붙여져(`1 x 2N`)
    %            행 길이가 안 맞아 즉시 `Dimensions of arrays being concatenated are not consistent` 에러가 납니다!
    rects = [cellX1(:)'; cellY1(:)'; cellX1(:)' + cellSize; cellY1(:)' + cellSize];

    % [역할] 일단 50x50 모든 칸의 색상을 흰색(`white = 255`)으로 초기화한 `50 x 50` 행렬을 만듭니다.
    % [인자 해설] `ones(numCells)`: 모든 원소가 `1`인 `50 x 50` 행렬 생성 -> `white *`를 곱해 전부 `255`로 채움.
    % [왜 흰색으로 먼저 채우는가?] 과제 1번("흰 배경에 검은색 사각형이 랜덤하게 배치")에 맞춰
    %                           원 안쪽 기본 바탕색을 흰색으로 두고, 당첨된 칸만 검은색으로 덮기 위함입니다.
    cellColors = white * ones(numCells);

    % [역할] 원 안쪽 칸들 중에서 `blackProbability`(0.5 = 50%) 확률로 검은색이 될 칸을 고릅니다.
    % [단계별 해부]
    %   1) `rand(numCells)`: `0.0`과 `1.0` 사이의 균등분포 난수(예: 0.13, 0.87, ...)로 채워진 `50 x 50` 행렬 생성.
    %   2) `rand(numCells) < blackProbability`: 각 칸의 난수가 `0.5`보다 작으면 `true(1)`, 이상이면 `false(0)`.
    %      -> 각 칸이 독립적으로 동전을 던져 앞면이 나올 확률 50%와 정확히 같습니다!
    %   3) `insideMask & (...)`: 원소별 논리 AND(`&`). "원 안쪽이면서(`insideMask`) 동시에 검은색 당첨"인 칸만 `true`.
    %      (어차피 아래에서 `insideMask`로 한 번 더 거르지만, 의도를 명확히 하고 원 밖이 바뀌지 않게 보호합니다.)
    blackMask = insideMask & (rand(numCells) < blackProbability);

    % [역할] `blackMask`가 `true`인 칸의 값만 `white(255)`에서 `black(0)`으로 바꿉니다.
    % [결과] 이제 `cellColors` 안의 원 내부 1,976칸은 약 절반이 `0`(검정), 약 절반이 `255`(흰색)입니다.
    cellColors(blackMask) = black;

    % [역할] `Screen('FillRect')`가 요구하는 **`3 x N` (`3 x 1976`) RGB 색상 행렬**을 만듭니다.
    % [단계별 해부]
    %   1) `cellColors(insideMask)`: `rects`를 만들 때와 **완전히 동일한 `insideMask`**로 추출(`1976 x 1`).
    %      -> 덕분에 `k`번째 열의 `colors(:, k)`가 `k`번째 열의 `rects(:, k)`와 100% 같은 칸을 가리킵니다!
    %   2) `cellColors(insideMask)'`: 전치(`'`)로 `1 x 1976` 가로 행벡터로 눕힙니다.
    %   3) `repmat(A, 3, 1)`: 행렬 `A`를 **세로로 3번, 가로로 1번** 복제합니다 -> 최종 크기 **`3 x 1976`**!
    %      * 1행 = R(빨강), 2행 = G(초록), 3행 = B(파랑)
    %      * 흰 칸 열은 `[255; 255; 255]`, 검은 칸 열은 `[0; 0; 0]`이 됩니다.
    % [왜 1xN이 아니라 3xN으로 만드는가?]
    %   - `Screen('FillRect')`에 여러 사각형의 색을 각각 지정할 때는 `3 x N`(RGB) 또는 `4 x N`(RGBA)이
    %     표준 형식입니다. `1 x N`을 넘기면 색상이 1개 벡터로 오인되어 오류가 날 수 있습니다.
    colors = repmat(cellColors(insideMask)', 3, 1);

    % [역할] 준비한 `colors`(3x1976)와 `rects`(4x1976)를 PTB에 넘겨 **원형 Masking 전체를 단 1번의 호출로 그립니다!**
    % [인자 해설] `Screen('FillRect', windowPtr, colorMatrix, rectMatrix)`
    %   - 2번째 `window`: 그릴 창 핸들
    %   - 3번째 `colors`: `3 x 1976` RGB 색상 행렬 (각 열이 사각형 1개의 색)
    %   - 4번째 `rects`: `4 x 1976` 사각형 좌표 행렬 (각 열이 사각형 1개의 `[left; top; right; bottom]`)
    % [주의] 이 시점에서는 아직 **보이지 않는 백버퍼(뒷면 도화지)**에만 그려져 있으며,
    %       실제 모니터 화면에는 아래 `Screen('Flip')`을 호출하는 순간 나타납니다.
    Screen('FillRect', window, colors, rects);


%% ========================================================================
% [Part 5] 화면 제시(Flip) -> 전체 창 캡처(GetImage) -> PNG 저장 -> 안내 표시
% =========================================================================
% [출처]
%   - `Screen('Flip', window, [], 1)` & `Screen('GetImage', window)`:
%     PTB 공식 `Screen('Flip?')`, `Screen('GetImage?')` 문서
%   - 전체 PTB 창 캡처(`rect` 생략) + 타임스탬프 무손실 PNG 저장:
%     `11th week/11_jukang.m` 확정 스펙

    % [역할] 백버퍼에 그려 둔 원형 Masking 자극을 모니터(전면 버퍼, Front Buffer)로 뒤집어 표시합니다.
    % [인자 해설] `Screen('Flip', windowPtr [, when] [, dontclear])`
    %   - 2번째 `window`: 대상 창 핸들
    %   - 3번째 `[]` (`when`): 언제 화면을 바꿀지 시각 지정. `[]`(빈 값)을 주면 "다음 수직동기화 시점에 즉시 표시".
    %   - 4번째 `1` (`dontclear`, 범위: `0`, `1`, `2`):
    %       * `0` (기본값): Flip 직후 백버퍼를 배경색(회색)으로 깨끗이 지워 버림.
    %       * `1`: Flip 직후에도 **백버퍼에 방금 그린 원형 Masking 자극을 지우지 않고 그대로 보존**!
    % [왜 `dontclear = 1`이 꼭 필요한가? / 빼면?]
    %   - 아래에서 사진을 먼저 캡처·저장한 뒤, 화면 하단에 "Saved: ... | Press SPACE or ESC to exit"
    %     안내 글자만 덧붙여 한 번 더 `Screen('Flip', window)`를 호출합니다.
    %   - 만약 여기서 `1`을 빼고 기본값 `0`을 쓰면, 두 번째 Flip 때 원형 Masking 자극은 싹 사라지고
    %     빈 회색 화면에 하단 글자만 덩그러니 남게 됩니다!
    Screen('Flip', window, [], 1); % 4번째는 dontclear인데 1 넣으면 clear하지 않는다. 
    % 즉, flip 이후 백버퍼에 지워지지 않고 남아있다. 

    % [역할] 현재 모니터(전면 버퍼)에 실제로 표시되어 있는 PTB 창 전체 화면을 이미지 행렬로 캡처합니다.
    % [인자 해설] `Screen('GetImage', windowPtr [, rect] [, bufferName])`
    %   - 2번째 `window`: 캡처할 창 핸들
    %   - 3번째 `rect` 생략: 생략하면 **PTB 창 전체**를 캡처합니다.
    %     (Intel Mac 창 모드: `800 x 1280 x 3`, Windows 전체 화면 예: `1080 x 1920 x 3` 크기의 `uint8` RGB 배열)
    %   - 4번째 `bufferName` 생략: 기본값 `'frontBuffer'`(방금 Flip으로 화면에 띄운 버퍼)를 읽어옵니다.
    % [왜 반드시 `Flip` 뒤에 호출해야 하는가? / 순서가 바뀌면?]
    %   - `Flip` 전에 `GetImage`를 부르면 전면 버퍼에는 아직 아무것도 안 올라간 상태이므로
    %     자극이 없는 **텅 빈 회색 사진**이 저장됩니다!
    %   - 반대로 안내 문구(`DrawFormattedText`)보다 **앞에서** 캡처하므로, 저장된 PNG 사진에는
    %     방해되는 안내 글자가 전혀 찍히지 않고 깨끗한 회색 배경 + 원형 Masking만 담깁니다.
    imgArray = Screen('GetImage', window);

    % [역할] 현재 날짜·시각을 `'20261210_150512'` 형태의 문자열로 만듭니다.
    % [인자 해설] `datetime('now', 'Format', 'yyyyMMdd_HHmmss')`
    %   - `'now'`: 지금 이 순간의 컴퓨터 날짜/시각
    %   - `'Format', 'yyyyMMdd_HHmmss'`: 연4자리·월2자리·일2자리_시2자리·분2자리·초2자리 (파일명에 못 쓰는 `:` 제거!)
    %   - `char(...)`: `datetime` 객체를 일반 문자 배열(`'...'`)로 변환해 `sprintf`에 안전하게 넣음.
    % [왜?] 고정 파일명 `'mask.png'`만 쓰면 실행할 때마다 이전 자극 사진을 덮어써 버립니다.
    timeStamp = char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));

    % [역할] 타임스탬프를 조합해 고유한 PNG 파일명 문자열을 만듭니다.
    % [인자 해설] `sprintf(형식문자열, 값)`: `%s` 자리에 문자열 `timeStamp`를 끼워 넣음.
    %            예: `'masking_stim_20261210_150512.png'`
    fileName  = sprintf('masking_stim_%s.png', timeStamp);

    % [역할] 폴더 경로(`saveFolder`)와 파일명(`fileName`)을 합쳐 최종 저장 경로를 만듭니다.
    savePath  = fullfile(saveFolder, fileName);

    % [역할] 캡처한 RGB 행렬 `imgArray`를 실제 이미지 파일로 디스크에 저장합니다(과제 3번 핵심!).
    % [인자 해설] `imwrite(이미지행렬, 저장경로)`: 확장자 `.png`를 보고 자동으로 PNG 인코더를 선택합니다.
    % [왜 JPG가 아니라 PNG인가?]
    %   - JPG는 손실 압축이라 흑백 사각형 경계에 뿌연 노이즈(압축 아티팩트)가 생깁니다.
    %   - 고대비 흑백 시각 자극은 픽셀 값을 1도 왜곡하지 않는 **무손실 PNG**로 저장하는 것이 실험 표준입니다.
    imwrite(imgArray, savePath);

    % [역할] 방금 저장된 파일명과 종료 방법을 화면 아래쪽에 안내할 문구 문자열을 만듭니다.
    % [참고] 순수 영문 ASCII를 사용해 Intel Mac의 `TextRenderer=0`과 Windows 모두에서 한글 깨짐 없이 출력됩니다.
    infoText = sprintf('Saved: %s | Press SPACE or ESC to exit', fileName);

    % [역할] 안내 문구를 띄울 세로 위치(Y 좌표): 창 맨 아래(`screenHeight`)에서 위로 `40px` 띄운 곳.
    % [계산 확인]
    %   - Intel Mac(1280x800): 원 하단 `600`, `textY = 760` -> 원과 160px 떨어져 겹치지 않고 하단도 안 잘림.
    %   - Windows(1920x1080): 원 하단 `740`, `textY = 1040` -> 여유 있게 배치됨.
    textY    = screenHeight - 40; % 화면 하단 잘림 방지

    % [역할] 백버퍼(위 `dontclear=1` 덕분에 원형 Masking이 그대로 남아 있음) 위에 안내 문구를 그립니다.
    % [출처] PTB 공식 `PsychBasic/DrawFormattedText.m`
    % [인자 해설] `DrawFormattedText(win, tstring, sx, sy, color)`
    %   - 1번째 `window`: 대상 창 핸들
    %   - 2번째 `infoText`: 화면에 출력할 문자열
    %   - 3번째 `'center'`: 가로 정렬 기준(`'center'` = 창 가로 정중앙 자동 정렬)
    %   - 4번째 `textY`: 세로 위치(픽셀 Y 좌표)
    %   - 5번째 `white`: 글자 색상(`255` = 흰색)
    DrawFormattedText(window, infoText, 'center', textY, white);

    % [역할] 원형 Masking + 방금 덧붙인 하단 안내 문구를 함께 모니터에 표시합니다.
    % [참고] 이번에는 3·4번째 인자를 생략했으므로 즉시 Flip하고, 더 이상 백버퍼를 재사용할 일이 없어 기본값으로 둡니다.
    Screen('Flip', window); % 앞선 Flip에서 dontclear=1로 유지된 자극 위에 안내 문구가 함께 표시됨


%% ========================================================================
% [Part 6] 육안 확인 키 대기 및 정상/오류 안전 종료
% =========================================================================
% [출처]
%   - `RestrictKeysForKbCheck` + `while true` + `KbCheck` + `KbReleaseWait`:
%     `9th week/week_9th.m` L79~91, `boilerplate/Boilerplate_CrossOS.m` L108~119
%   - `catch info` 안전 복구: 공식 `PsychDemos/ErrorCatchDemo.m` 및 `boilerplate/`

    % [역할] 키보드 검사(`KbCheck`)가 오직 `spaceKey`와 `escKey` 두 키만 반응하도록 필터를 겁니다.
    % [인자 해설] `[spaceKey, escKey]`: 감시할 키 코드 목록 배열.
    % [왜?] 다른 키나 특수 키(CapsLock 등)가 눌려 있어도 무시하고 원하는 종료 키만 깔끔하게 감지합니다.
    %       (주의: 끝나면 반드시 `RestrictKeysForKbCheck([])`로 해제해야 다음 실행에 지장이 없습니다!)
    RestrictKeysForKbCheck([spaceKey, escKey]);

    % [역할] 사용자가 SPACE나 ESC를 누를 때까지 화면을 유지하며 무한 대기합니다.
    % [왜 / 빼면?] 저장 직후 바로 `sca`로 창을 닫아 버리면, 원형 Masking이 제대로 생겼는지
    %             눈으로 확인할 틈도 없이 창이 0.01초 만에 번쩍하고 사라져 버립니다.
    while true
        % [역할] 현재 키보드 눌림 상태를 즉시 읽습니다.
        % [반환값 해설] `[keyIsDown, secs, keyCode] = KbCheck;`
        %   - 1번째 `~` (`keyIsDown`): 아무 키나 눌렸는지 여부 (여기선 안 써서 `~`로 버림)
        %   - 2번째 `~` (`secs`): 키 감지 시각(초) (RT 측정 과제가 아니라서 `~`로 버림)
        %   - 3번째 `keyCode`: 256칸 논리 배열. 눌린 키의 인덱스 칸만 `1(true)`이 됨.
        % [macOS 주의] Mac에서 키가 안 먹히면 '시스템 설정 > 개인정보 보호 및 보안 >
        %             손쉬운 사용 / 입력 모니터링'에 MATLAB 허용 체크가 되어 있는지 확인하세요.
        [~, ~, keyCode] = KbCheck;

        % [역할] SPACE 또는(`||`) ESC 키가 눌렸으면 손이 떨어질 때까지 기다린 뒤(`KbReleaseWait`) 루프 탈출(`break`).
        % [왜 `KbReleaseWait`를 넣고 탈출하는가?] 키를 꾹 누른 채 종료되면 그 키 입력이
        %                                     MATLAB 명령 창에 그대로 찍히는 것을 방지합니다.
        if keyCode(spaceKey) || keyCode(escKey)
            KbReleaseWait;
            break;
        end
    end

    % [역할] 위에서 걸었던 키보드 필터를 빈 배열 `[]`로 해제하여 모든 키가 다시 정상 인식되게 원복합니다.
    RestrictKeysForKbCheck([]);


    % ---------------------------------------------------------------------
    % 정상 종료 정리(Teardown)
    % ---------------------------------------------------------------------

    % [역할] MATLAB 프로세스의 OS 실행 우선순위(Priority)를 기본 일반 수준(`0`)으로 되돌립니다.
    % [★ 작성자 질문 답변: "Priority(0)은 왜 존재하는거지?"]
    %   - 비유하자면 **'응급차 사이렌 끄기'** 버튼입니다!
    %   - 정밀 타이밍 실험 보일러플레이트(`boilerplate/Boilerplate_*.m`)에서는 자극이 끊기지 않게
    %     시작할 때 `Priority(MaxPriority(window))`로 CPU 우선순위를 최대로 끌어올립니다(사이렌 켜기).
    %   - 만약 우선순위를 올린 채 종료하면 OS의 다른 앱들이 버벅일 수 있어서, 종료/catch 블록에
    %     항상 `Priority(0)`을 넣어 기본 상태로 내려놓는 것이 PTB의 안전 습관입니다.
    %   - 이번 11주차 코드는 정지 자극 1장만 저장해서 위에서 `Priority`를 올리지 않았기 때문에
    %     `Priority(0)`은 "이미 0이지만 혹시 이전 스크립트나 추후 수정으로 올라가 있더라도
    %     안전하게 기본값 0으로 복구해 두는 무해한 안전장치" 역할을 합니다.
    Priority(0); % OS 프로세스 우선순위를 기본값(0)으로 원복하는 안전장치

    % [역할] 위에서 숨겼던 마우스 커서를 다시 보이게 되돌립니다.
    ShowCursor; 

    % [역할] 열려 있는 모든 PTB 창(`window`)과 OpenGL 리소스를 닫고 메모리를 반환합니다.
    sca;

    % [역할] 명령 창에 완료 메시지를 출력합니다.
    % [인자 해설] 끝의 `\n`은 줄바꿈(Newline) 문자입니다.
    % [왜 `\n`이 필요한가?] `\n`이 없으면 다음 MATLAB 프롬프트가 `Masking 자극 저장 완료>> `처럼
    %                     바로 옆에 붙어서 출력됩니다.
    fprintf('Masking 자극 저장 완료\n'); % 굳이 어디에 저장했고 시드가 뭔지 언급하지 않아도 될것 같다. 

% [역할] `try` 블록 안의 어느 줄에서든 에러가 발생하면 즉시 여기로 점프하며,
%        에러 원인 정보가 `info` 변수(MException 객체)에 담깁니다.
catch info
    % [왜 정상 종료와 똑같이 복구 코드를 한 번 더 쓰는가?]
    %   - 중간에 에러가 나면 위쪽의 정상 종료(`Priority(0); ShowCursor; sca;`)까지 도달하지 못하고
    %     바로 `catch`로 건너뛰기 때문입니다. 여기서 화면·커서·키 제한을 풀어 주지 않으면
    %     전체 화면이 멈춘 채 빠져나올 수 없습니다.
    Priority(0); % OS 프로세스 우선순위를 기본값(0)으로 원복하는 안전장치
    RestrictKeysForKbCheck([]);
    ShowCursor;
    sca;

    % [역할] 화면을 안전하게 닫은 뒤, 원래 발생했던 에러(`info`)를 MATLAB 명령 창에 빨간 글씨로 다시 보고합니다.
    % [왜 / 빼면?] `rethrow(info)`를 빼면 에러가 나도 조용히 끝나 버려 "왜 창이 꺼졌는지, 몇 번째 줄이
    %             틀렸는지" 전혀 알 수 없게 됩니다!
    rethrow(info);
end
