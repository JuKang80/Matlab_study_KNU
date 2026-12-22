clear; 
clc; 
close all; 
sca;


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

    screenWidth = windowRect(3);
    [centerX, centerY] = RectCenter(windowRect);
    escKey = KbName('ESCAPE');
    KbReleaseWait;
    RestrictKeysForKbCheck(escKey);

    barWidth = 10;
    feetWidth = 60;
    feetHeight = 24;
    speed = 5;
    blue = [0, 0, 166];
    yellow = [255, 255, 0];

    pixelsPerPeriod = 2 * barWidth;
    x = 1 : screenWidth;
    gratingMatrix = sind(360 * x / pixelsPerPeriod);
    gratingImg = white * (gratingMatrix < 0) + black * (gratingMatrix >= 0);
    gratingTexture = Screen('MakeTexture', window, gratingImg);

    baseFoot = SetRect(0, 0, feetWidth, feetHeight);
    footOffsetY = 80;
    topFoot = CenterRectOnPointd(baseFoot, feetWidth / 2, centerY - footOffsetY);
    bottomFoot = CenterRectOnPointd(baseFoot, feetWidth / 2, centerY + footOffsetY);

    feetX = 0;
    moveDirection = 1;

    while true
        Screen('DrawTexture', window, gratingTexture, [], windowRect, 0, 0);
        Screen('FillRect', window, blue, OffsetRect(topFoot, feetX, 0));
        Screen('FillRect', window, yellow, OffsetRect(bottomFoot, feetX, 0));
        Screen('Flip', window);

        feetX = feetX + moveDirection * speed;
        if feetX <= 0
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
