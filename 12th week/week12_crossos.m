% =========================================================================
% 12주차 과제 스타터 - Cross-OS (Intel Mac / Windows 겸용) (마감: 2026-12-15 화)
% (기반 템플릿: boilerplate/Boilerplate_CrossOS.m)
%
% [과제 요구사항]
%   1. 사각형 격자 자극: 약 20도 기울어진 정사각형 사인파 격자 구현
%   2. 원형 격자 자극: 약 20도 기울어진 원형 사인파 격자(하드 엣지 원형) 구현
%
% [참고 공식 PsychDemos] (MATLAB 명령창에서 열기)
%   - edit DriftDemo2
%   - edit GratingDemo
%   - edit AlphaImageTutorial (알파 마스크 대안 참고 시)
%   - 핵심 3줄: cos로 줄무늬 행렬 생성 -> MakeTexture -> DrawTexture 6번째 인자(angle)로 회전
%
% [1번 -> 2번 원형 자르기 초간단 아이디어]
%   - 원 바깥쪽 픽셀만 gray로 덮어쓰는 1줄 추가:
%     gratingCircle(x.^2 + y.^2 > halfSize^2) = gray;
%   - 이후 1번과 동일하게 DrawTexture(..., angle)로 회전 제시
% =========================================================================

clear;
clc;
close all;
sca;

rng('shuffle');

% OS별 환경 설정 (Intel Mac / Windows / 기타 OS)
if ismac && strcmp(computer('arch'), 'maci64')
    % Intel Mac 설정 (4종 호환 세팅 + 창 모드)
    Screen('Preference', 'SkipSyncTests', 2);
    Screen('Preference', 'TextRenderer', 0);
    Screen('Preference', 'VisualDebugLevel', 1);
    Screen('Preference', 'ConserveVRAM', 64);
    openWindowRect = [0, 0, 1280, 800]; % 창 모드 크기 [좌, 상, 우, 하]
elseif ispc
    % Windows 설정 (전체 화면)
    Screen('Preference', 'SkipSyncTests', 1);
    openWindowRect = [];                % 창 크기 지정 ([] = 전체 화면)
else
    % 기타 OS(Apple Silicon Mac, Linux 등) 설정
    Screen('Preference', 'SkipSyncTests', 1);
    openWindowRect = [];                % 창 크기 지정 ([] = 전체 화면)
end

PsychDefaultSetup(1);

try
    % 화면 및 기본 색상 설정
    screens      = Screen('Screens');         % 연결된 모니터 번호 목록
    screenNumber = max(screens);              % 사용할 모니터 번호 (보통 보조/주 모니터)
    white        = WhiteIndex(screenNumber);  % 흰색 밝기 값 (보통 255)
    black        = BlackIndex(screenNumber);  % 검정 밝기 값 (보통 0)
    gray         = white / 2;                 % 배경용 중간 회색 값 (보통 127.5)

    [window, windowRect] = Screen('OpenWindow', screenNumber, gray, openWindowRect); % window: 열린 창 핸들, windowRect: 창 좌표 [좌, 상, 우, 하]
    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');
    Screen('TextSize', window, 24);
    HideCursor;
    Priority(MaxPriority(window));

    screenWidth  = windowRect(3);             % 창 가로 폭 (px)
    screenHeight = windowRect(4);             % 창 세로 높이 (px)
    [centerX, centerY] = RectCenter(windowRect); % 화면 정중앙의 X, Y 좌표 (px)

    % 키보드 설정
    spaceKey = KbName('space');               % SPACE 키 번호
    escKey   = KbName('ESCAPE');              % ESC 키 번호
    KbReleaseWait;

    Screen('FillRect', window, gray);
    DrawFormattedText(window, 'Week 12 Starter (Cross-OS) | Press SPACE or ESC to exit', 'center', 'center', white);
    Screen('Flip', window);


    % =========================================================================
    % [12주차 격자 자극 구현 — 1~4단계 작성 완료, 5단계 직접 채워 넣기]
    %   * 데모 줄번호는 한글 주석판(ptb3-demos-ko/PsychDemos/) 기준입니다.
    % =========================================================================

    % -------------------------------------------------------------------------
    % 1. 도화지 좌표판 만들기
    % -------------------------------------------------------------------------
    gridSize = 400;                                         % 정사각형 격자 도화지 한 변의 길이(픽셀) [실험: 200 작게 / 600 크게]
    halfSizeOfGrid = gridSize / 2;                          % 중심(0)을 기준으로 좌우·상하로 뻗어 나갈 절반 길이(200픽셀)
    widthArray = (-halfSizeOfGrid) : halfSizeOfGrid;        % 콜론(:)으로 -200~+200까지 1씩 커지는 1줄 눈금 생성(양끝을 -/+로 두어 0이 정가운데에 옴, 총 401칸)
    [x, y] = meshgrid(widthArray, widthArray);              % 1줄 눈금을 가로(x)·세로(y) 401x401 2차원 좌표판으로 확장(정가운데가 (0, 0)이 되어 대칭·원 계산이 쉬워짐)


    % -------------------------------------------------------------------------
    % 2. 줄무늬 파도 만들기 및 0~255 밝기 변환
    % -------------------------------------------------------------------------
    pixelsPerPeriod = 33;                                   % 흰줄+검은줄 1주기(파도 1회 반복)가 차지하는 폭(33픽셀) [실험: 15 촘촘하게 / 80 굵게]
    gratingMatrix = sin(2 * pi * x / pixelsPerPeriod);      % [1] x/pixelsPerPeriod = 몇 주기째인지 -> [2] *2*pi = 1주기당 한 바퀴(360도) 각도로 변환 -> [3] sin(...) = -1(검정)~+1(흰색) 반복 줄무늬 파도 생성
    grayVal = 128;                                          % 2차원 행렬 계산용 회색 숫자 1개(±127을 더해 1~255 정수 범위에 맞추고, 1x3 RGB gray 환경과도 동일하게 동작)
    grayscaleImageMatrix = grayVal + 127 * gratingMatrix;   % -1~+1 파도에 127(대비)을 곱하고 128을 더해 1~255 밝기로 변환(128을 곱하면 최댓값 256 초과) [실험: 50 흐린 대비 / 127 최대 대비]


    % -------------------------------------------------------------------------
    % 3. 1번 사각형 격자 20도 회전 출력
    % -------------------------------------------------------------------------
    angle = 20;                                             % 격자를 시계 방향으로 회전할 각도(도) [실험: 0 수직 / 30·45 더 기울임 / -20 반대 회전 등으로 바꿔도 됨]
    gratingtex = Screen('MakeTexture', window, grayscaleImageMatrix); % 0~255 밝기 행렬을 GPU 텍스처로 등록(회전 출력하려면 PutImage 대신 텍스처 필요)
    dstRect = CenterRectOnPoint([0, 0, gridSize, gridSize], centerX, centerY); % gridSize 크기의 정사각형을 화면 정중앙(centerX, centerY)에 배치한 목표 좌표 계산
    Screen('DrawTexture', window, gratingtex, [], dstRect, angle); % 등록한 격자 텍스처 전체([])를 화면 정중앙(dstRect)에 angle도 회전해 그리기
    Screen('Flip', window);                                 % 그린 1번 사각형 격자를 실제 모니터 화면에 출력(앞선 안내 화면을 덮음)


    % -------------------------------------------------------------------------
    % 4. SPACE로 다음 / ESC로 종료 전환
    % -------------------------------------------------------------------------
    RestrictKeysForKbCheck([spaceKey, escKey]);             % 다른 키 오입력을 막기 위해 SPACE와 ESC 키만 감지하도록 제한
    while true                                              % SPACE 또는 ESC가 눌릴 때까지 1번 사각형 격자를 유지하며 대기
        [~, ~, keyCode] = KbCheck;                          % 현재 키보드 상태를 읽어 눌린 키 자리가 1인 keyCode만 받음(안 쓰는 앞 2개 값은 ~로 무시)
        if keyCode(escKey)                                  % ESC 키가 눌렸는지 확인
            error('사용자에 의해 중단되었습니다.');           % 즉시 catch 블록으로 빠져나가 창과 키 잠금을 안전하게 해제하고 종료
        end
        if keyCode(spaceKey)                                % SPACE 키가 눌렸는지 확인
            KbReleaseWait;                                  % SPACE에서 손을 뗄 때까지 기다려 2번 화면까지 한 번에 넘어가는 중복 입력 방지
            break;                                          % 대기 루프를 빠져나가 5단계 원형 격자 출력으로 진행
        end
    end
    RestrictKeysForKbCheck([]);                             % 대기 종료 후 키 제한을 해제해 이후 키 입력이 정상 동작하도록 복구


    % -------------------------------------------------------------------------
    % 5. 2번 원형 격자 만들기 및 출력 (직접 채워 넣기)
    % -------------------------------------------------------------------------
    % [참고 위치]
    %   - 본인 코드 11th week/jukang_11.m (L101: 거리 제곱 원 판별식, L131: 조건에 맞는 칸만 색 덮어쓰기)
    %   - 3단계의 MakeTexture -> DrawTexture(..., [], 위치변수, 20) -> Flip 구조 그대로 재사용
    %   - 무시할 것: GratingDemo.m L115-120, DriftDemo2.m L154-157(흐린 가우시안 원 — 과제는 경계가 뚜렷한 원)
    %
    % [채워 넣을 순서]
    %   1) 행렬 복사: grayscaleImageMatrix를 새 변수(예: circleImg)에 복사해 원본 사각형 보존
    %   2) 원 바깥 마스크: x.^2 + y.^2 > halfSizeOfGrid^2 로 반지름 바깥 픽셀 찾기 (중심이 이미 0이라 뺄셈 불필요)
    %   3) 배경색 덮기: 원 바깥 칸에만 스칼라 회색값 grayVal 대입 (2차원 행렬에는 숫자 1개 사용 — 1x3 RGB gray 환경과도 호환)
    %   4) 텍스처 출력: MakeTexture -> DrawTexture(..., [], 위치변수, 20) -> Flip으로 2번 원형 격자 표시
    %      (출력 후 아래쪽 키 입력 블록이 최종 SPACE/ESC 종료 대기를 처리함)


    % SPACE 또는 ESC 키로 종료 대기
    RestrictKeysForKbCheck([spaceKey, escKey]);
    while true
        [~, ~, keyCode] = KbCheck;            % keyCode: 눌린 키 위치가 1로 표시되는 논리 벡터
        if keyCode(spaceKey) || keyCode(escKey)
            KbReleaseWait;
            break;
        end
    end

    % 정상 종료 및 자원 해제
    RestrictKeysForKbCheck([]);
    Priority(0);
    fclose('all');
    sca;
    ShowCursor;
catch info
    RestrictKeysForKbCheck([]);
    Priority(0);
    fclose('all');
    sca;
    ShowCursor;
    rethrow(info);
end
