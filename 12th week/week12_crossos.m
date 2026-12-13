% 12주차 과제 - Cross-OS (Intel Mac / Windows 겸용: 사각형 -> 원형 격자 자극)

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
    openWindowRect = [0, 0, 1280, 800];
elseif ispc
    % Windows 설정 (전체 화면)
    Screen('Preference', 'SkipSyncTests', 1);
    openWindowRect = [];
else
    % 기타 OS(Apple Silicon Mac, Linux 등) 설정
    Screen('Preference', 'SkipSyncTests', 1);
    openWindowRect = [];
end

PsychDefaultSetup(1);

try
    % 화면 및 기본 색상 설정
    screens = Screen('Screens');
    screenNumber = max(screens);
    white = WhiteIndex(screenNumber);
    black = BlackIndex(screenNumber);
    gray = white / 2;

    [window, windowRect] = Screen('OpenWindow', screenNumber, gray, openWindowRect);
    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');
    Screen('TextSize', window, 24);
    HideCursor;
    Priority(MaxPriority(window));

    screenWidth = windowRect(3);
    screenHeight = windowRect(4);
    [centerX, centerY] = RectCenter(windowRect);

    % 키보드 설정
    spaceKey = KbName('space');
    escKey = KbName('ESCAPE');
    KbReleaseWait;

    % 1. 사각형 격자 자극 (20도 회전)
    gridSize = 400;
    halfSizeOfGrid = gridSize / 2;
    widthArray = (-halfSizeOfGrid) : halfSizeOfGrid;
    [x, y] = meshgrid(widthArray, widthArray);

    pixelsPerPeriod = 33;
    gratingMatrix = sind(360 * x / pixelsPerPeriod);
    grayVal = 128;
    grayscaleImageMatrix = grayVal + 127 * gratingMatrix;

    angle = 20;
    gratingtexture = Screen('MakeTexture', window, grayscaleImageMatrix);
    stimulusRect = CenterRectOnPoint([0, 0, gridSize, gridSize], centerX, centerY);
    Screen('DrawTexture', window, gratingtexture, [], stimulusRect, angle);
    DrawFormattedText(window, 'Press SPACE for next stimulus / ESC to exit', 'center', screenHeight * 0.85, white);
    Screen('Flip', window);

    % SPACE로 다음 자극 전환 / ESC로 중단
    RestrictKeysForKbCheck([spaceKey, escKey]);
    while true
        [~, ~, keyCode] = KbCheck;
        if keyCode(escKey)
            error('사용자에 의해 중단되었습니다.');
        end
        if keyCode(spaceKey)
            KbReleaseWait;
            break;
        end
    end
    RestrictKeysForKbCheck([]);

    % 2. 원형 격자 자극 (원 바깥을 배경 회색으로 덮어 20도 회전)
    circleImg = grayscaleImageMatrix;
    outsideMask = x.^2 + y.^2 > halfSizeOfGrid^2;
    circleImg(outsideMask) = grayVal;
    circleTexture = Screen('MakeTexture', window, circleImg);
    Screen('DrawTexture', window, circleTexture, [], stimulusRect, angle);
    DrawFormattedText(window, 'Press SPACE or ESC to exit', 'center', screenHeight * 0.85, white);
    Screen('Flip', window);

    % SPACE 또는 ESC 키로 종료 대기
    RestrictKeysForKbCheck([spaceKey, escKey]);
    while true
        [~, ~, keyCode] = KbCheck;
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
