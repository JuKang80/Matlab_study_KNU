% 기본설정 1
clear;
clc;
close all;
sca;

rng('shuffle');
Screen('Preference', 'SkipSyncTests', 1);
PsychDefaultSetup(1);

try
    % 기본 설정 2
    screens = Screen('Screens');
    screenNumber = max(screens);
    % 색에 대한 처리는, 색 지각이나 휘도 관련 통제 요소가 필요한 것이 아니라면 RGB값으로 관리하는게 직관적이라 판단했다.
    white = [255 255 255];
    black = [0 0 0];
    gray = [128 128 128];
    % 인덱스 방식을 사용하면 색상 테이블에서 값을 가져오는데 그게 우리가 아는 RGB값이 아닐 가능성이 있다.
    % 잘 없을 것 같긴 하지만, 일단 연습 및 휘도/색 관련 통제가 엄격하지 않아도 되면 RGB number 방식이 나은것 같다.

    % 기본 설정 3
    [window, windowRect] = Screen('OpenWindow', screenNumber, gray);
    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');
    Screen('TextSize', window, 24);
    HideCursor;
    Priority(MaxPriority(window));

    % 가로, 세로, 중심 정보
    screenWidth = windowRect(3);
    screenHeight = windowRect(4);
    [centerX, centerY] = RectCenter(windowRect);

    % 키 맵핑
    spaceKey = KbName('space');
    escKey = KbName('ESCAPE');
    KbReleaseWait;

    % 1. 사각형 격자 자극
    gridSize = 400;
    halfSizeOfGrid = gridSize / 2;
    widthArray = (-halfSizeOfGrid) : halfSizeOfGrid;
    [x, y] = meshgrid(widthArray, widthArray);

    pixelsPerPeriod = 33;
    gratingMatrix = sin(2 * pi * x / pixelsPerPeriod);
    grayVal = 128;
    grayscaleImageMatrix = grayVal + 127 * gratingMatrix;

    angle = 20;
    gratingtex = Screen('MakeTexture', window, grayscaleImageMatrix);
    dstRect = CenterRectOnPoint([0, 0, gridSize, gridSize], centerX, centerY);
    Screen('DrawTexture', window, gratingtex, [], dstRect, angle);
    DrawFormattedText(window, 'Press SPACE for next stimulus / ESC to exit', 'center', screenHeight * 0.85, white);
    Screen('Flip', window);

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

    % 2. 원형 격자 자극
    circleImg = grayscaleImageMatrix;
    outsideMask = x.^2 + y.^2 > halfSizeOfGrid^2;
    circleImg(outsideMask) = grayVal;
    circleTex = Screen('MakeTexture', window, circleImg);
    Screen('DrawTexture', window, circleTex, [], dstRect, angle);
    DrawFormattedText(window, 'Press SPACE or ESC to exit', 'center', screenHeight * 0.85, white);
    Screen('Flip', window);

    % 키 입력 코드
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
