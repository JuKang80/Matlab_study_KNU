% 1. 흰 배경에 검은색 사각형이 랜덤하게 배치되어있는 masking 자극을 만드세요.
% 2. Masking 자극의 전체적인 모양을 원으로 만드세요.
% 3. 자극을 사진으로 저장하세요.

%% =========================================================================
% [11주차 과제 — Intel Mac 테스트용]
% 기반 템플릿: boilerplate/Boilerplate_IntelMac.m + Intel Mac 4종 호환 세팅
%
% ※ 최초 1회 확인: '시스템 설정 > 개인정보 보호 및 보안 > 손쉬운 사용 / 입력 모니터링'에
%    MATLAB이 허용(체크)되어 있어야 키보드 입력(KbCheck)이 정상 작동합니다.
% =========================================================================

%% [Part 1] 기본 환경 초기화 및 Intel Mac 호환 설정
% [Why] 이전 실행의 변수·열린 PTB 창이 남아 있으면 충돌이나 화면 먹통을 유발하므로 먼저 초기화합니다.
clear;
clc;
close all;
sca;

useWindowedMode = true; % [Why] Mac 로컬 개발/테스트 시 에러와 명령 창을 바로 확인하기 위해 창 모드를 기본으로 사용

% [Why] MATLAB은 재시작 시 난수 시드가 0으로 고정되므로, 실행마다 다른 랜덤 Masking을 만들기 위해 셔플합니다.
rng('shuffle');
seedInfo = rng;

% [Why — Intel Mac 4종 호환 세팅]
%   1. SkipSyncTests=2   : macOS 그래픽 합성기 때문에 Sync 검사가 실패해 창이 안 열리는 문제 방지
%   2. TextRenderer=0    : DrawFormattedText 호출 시 macOS 폰트 렌더러 충돌(튕김) 방지
%   3. VisualDebugLevel=1: 시작 시 불필요한 PTB 진단/경고 화면 생략
%   4. ConserveVRAM=64   : Intel 내장/구형 GPU의 OpenGL 버퍼 호환성 확보
Screen('Preference', 'SkipSyncTests', 2);
Screen('Preference', 'TextRenderer', 0);
Screen('Preference', 'VisualDebugLevel', 1);
Screen('Preference', 'ConserveVRAM', 64);

% [Why] Mac/Windows 간 키 이름을 통일(UnifyKeyNames)하면서 익숙한 0~255 색상 체계를 유지합니다.
PsychDefaultSetup(1);

try
    % ---------------------------------------------------------------------
    % 1-1. 모니터, 색상 및 창 열기 (창 모드 / 전체 화면 전환)
    % ---------------------------------------------------------------------
    screens      = Screen('Screens');
    screenNumber = max(screens);
    white        = WhiteIndex(screenNumber);
    black        = BlackIndex(screenNumber);
    gray         = white / 2; % [Why] 참고 이미지와 동일한 회색 배경 + 눈부심/잔상 교란 변인 제거

    if useWindowedMode
        [window, windowRect] = Screen('OpenWindow', screenNumber, gray, [0, 0, 1280, 800]);
    else
        [window, windowRect] = Screen('OpenWindow', screenNumber, gray);
    end

    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');
    Screen('TextSize', window, 24);
    HideCursor; % [Why] 커서가 자극 위에 올라가 GetImage 캡처에 찍히는 것을 방지

    Priority(MaxPriority(window));

    screenHeight = windowRect(4);
    [centerX, centerY] = RectCenter(windowRect);
    % [Why] 정수 픽셀 정렬로 사각형 경계 번짐과 GetImage 영역 오차 방지
    centerX = round(centerX);
    centerY = round(centerY);

    %% [Part 2] Masking 자극 파라미터, 저장 폴더 및 키 설정
    % [Why] stimSize(400)가 cellSize(8)의 정수배(50x50 격자)여야 좌우/상하 대칭 원형 격자가 완성됩니다.
    stimSize  = 400;          % 원형 자극 지름(픽셀)
    cellSize  = 8;            % 개별 흑백 사각형 한 변 크기(픽셀)
    radius    = stimSize / 2; % 원 반지름(200픽셀)
    blackProb = 0.5;          % [Why] 흰/검 50:50 균등 비율로 밝기 편향 없는 Masking 자극 구성
    padding   = 40;           % [Why] 참고 이미지처럼 원 바깥에 적당한 회색 정사각형 여백 확보

    % [Why] 전체 창(1280x800)이 아니라 자극 정사각형 영역(480x480)만 깔끔하게 캡처하기 위한 좌표
    captureHalf = radius + padding;
    captureRect = round([centerX - captureHalf, centerY - captureHalf, ...
                         centerX + captureHalf, centerY + captureHalf]);

    gridLeft = centerX - radius;
    gridTop  = centerY - radius;
    numCells = stimSize / cellSize;

    % [Why] 생성된 이미지를 images 폴더에 분리 저장하고, 폴더가 없을 때 에러 방지
    saveFolder = fullfile(pwd, 'images');
    if ~isfolder(saveFolder)
        mkdir(saveFolder);
    end

    spaceKey = KbName('space');
    escKey   = KbName('ESCAPE');
    KbReleaseWait;

    %% [Part 3] 원형 Masking 자극 그리기
    Screen('FillRect', window, gray);

    % Build matching coordinate matrices, then select only cells whose centers fall inside the circle.
    [cellCols, cellRows] = meshgrid(1:numCells, 1:numCells);
    x1 = gridLeft + (cellCols - 1) * cellSize;
    y1 = gridTop  + (cellRows - 1) * cellSize;
    cellCenterX = x1 + cellSize / 2;
    cellCenterY = y1 + cellSize / 2;
    insideMask = (cellCenterX - centerX).^2 + (cellCenterY - centerY).^2 <= radius^2;

    cellX1 = x1(insideMask);
    cellY1 = y1(insideMask);
    rects = [cellX1(:)'; cellY1(:)'; ...
             cellX1(:)' + cellSize; cellY1(:)' + cellSize];

    % One color column per rect column; the shared mask preserves their correspondence.
    cellColors = white * ones(numCells);
    blackMask = insideMask & (rand(numCells) < blackProb);
    cellColors(blackMask) = black;
    colors = repmat(cellColors(insideMask)', 3, 1);
    Screen('FillRect', window, colors, rects);

    %% [Part 4] 화면 제시(Flip) -> 자극 영역 캡처(GetImage) -> PNG 저장(imwrite)
    % [Why] 반드시 Flip 이후에 GetImage를 호출해야 실제 그려진 자극이 캡처됩니다.
    %       또한 dontclear=1을 지정해야 Flip 후에도 백버퍼에 자극이 유지되어 아래 안내 문구 추가 시 사라지지 않습니다.
    Screen('Flip', window, [], 1);
    imgArray = Screen('GetImage', window, captureRect);

    % [Why] 고대비 흑백 경계 손실을 막기 위해 무손실 PNG를 사용하며, 타임스탬프로 덮어쓰기를 방지합니다.
    timeStamp = char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
    fileName  = sprintf('masking_stim_%s.png', timeStamp);
    savePath  = fullfile(saveFolder, fileName);
    imwrite(imgArray, savePath);

    % [Why] 캡처가 끝난 뒤 자극 아래(캡처 영역 밖)에 저장 완료 안내를 띄워 육안 확인 후 종료할 수 있게 합니다.
    infoText = sprintf('Saved: %s | Press SPACE or ESC to exit', fileName);
    textY    = min(captureRect(4) + 30, screenHeight - 40);
    DrawFormattedText(window, infoText, 'center', textY, white);
    Screen('Flip', window);

    %% [Part 5] 확인 대기 및 안전 종료
    RestrictKeysForKbCheck([spaceKey, escKey]);
    while true
        [~, ~, keyCode] = KbCheck;
        if keyCode(spaceKey) || keyCode(escKey)
            KbReleaseWait;
            break;
        end
    end
    RestrictKeysForKbCheck([]);

    Priority(0);
    ShowCursor;
    sca;
    fprintf('Masking 자극 저장 완료: %s (Seed: %d)\n', savePath, seedInfo.Seed);

catch info
    Priority(0);
    RestrictKeysForKbCheck([]);
    ShowCursor;
    sca;
    rethrow(info);
end
