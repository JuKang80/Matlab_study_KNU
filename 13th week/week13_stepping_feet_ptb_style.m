clear; clc; close all; sca;

if ismac
    Screen('Preference', 'SkipSyncTests', 2);
    Screen('Preference', 'TextRenderer', 0);
    Screen('Preference', 'VisualDebugLevel', 1);
    Screen('Preference', 'ConserveVRAM', 64);
    openWindowRect = [0, 0, 1280, 800];
else
    Screen('Preference', 'SkipSyncTests', 1);
    openWindowRect = [];
end
PsychDefaultSetup(1);

try
    screenNumber = max(Screen('Screens'));
    white = WhiteIndex(screenNumber);
    black = BlackIndex(screenNumber);
    gray = white / 2;
    [window, windowRect] = Screen('OpenWindow', screenNumber, gray, openWindowRect);
    HideCursor;

    [screenWidth, ~] = Screen('WindowSize', window);
    [~, centerY] = RectCenter(windowRect);
    escKey = KbName('ESCAPE');
    KbReleaseWait;
    RestrictKeysForKbCheck(escKey);

    barWidth = 10;
    feetWidth = 60;
    feetHeight = 24;
    speed = 30;
    blue = [0, 0, 166];
    yellow = [255, 255, 0];

    pixelsPerPeriod = 2 * barWidth;
    x = (0 : screenWidth - 1) + 0.5;
    gratingMatrix = sind(360 * x / pixelsPerPeriod);
    gratingImg = white * (gratingMatrix < 0) + black * (gratingMatrix >= 0);
    gratingTexture = Screen('MakeTexture', window, gratingImg);

    baseFoot = SetRect(0, 0, feetWidth, feetHeight);
    footOffsetY = 80 - feetHeight / 2;
    topFoot = CenterRectOnPointd(baseFoot, feetWidth / 2, centerY - footOffsetY);
    bottomFoot = CenterRectOnPointd(baseFoot, feetWidth / 2, centerY + footOffsetY);
    footColors = [blue; yellow]';

    feetX = 0;
    moveDirection = 1;
    vbl = Screen('Flip', window);

    while true
        Screen('DrawTexture', window, gratingTexture, [], windowRect, 0, 0);
        footRects = [OffsetRect(topFoot, feetX, 0); OffsetRect(bottomFoot, feetX, 0)]';
        Screen('FillRect', window, footColors, footRects);

        nextVbl = Screen('Flip', window);
        dt = nextVbl - vbl;
        vbl = nextVbl;

        feetX = feetX + moveDirection * speed * dt;
        if feetX <= 0
            if moveDirection == -1, break; end % TEMP DEBUG: 1회 왕복 후 자동 종료
            moveDirection = 1;
        elseif feetX + feetWidth >= screenWidth
            moveDirection = -1;
        end

        [~, ~, keyCode] = KbCheck;
        if keyCode(escKey)
            break;
        end
    end

    RestrictKeysForKbCheck([]); ShowCursor; sca;
catch info
    RestrictKeysForKbCheck([]); ShowCursor; sca;
    rethrow(info);
end
