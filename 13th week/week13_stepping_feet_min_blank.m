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

    screenWidth = windowRect(3);
    screenHeight = windowRect(4);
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
    topY = centerY - 80;
    bottomY = centerY + 80 - feetHeight;
    feetX = 0;
    moveDirection = 1;
    lastTime = GetSecs;

    while true
        nowTime = GetSecs;
        dt = nowTime - lastTime;
        lastTime = nowTime;
        feetX = feetX + moveDirection * speed * dt;
        if feetX <= 0
            if moveDirection == -1, break; end % TEMP DEBUG: 1회 왕복 후 자동 종료
            moveDirection = 1;
        elseif feetX + feetWidth >= screenWidth
            moveDirection = -1;
        end

        isBlack = true;
        for x = 0 : barWidth : screenWidth
            if isBlack
                barColor = black;
            else
                barColor = white;
            end
            Screen('FillRect', window, barColor, [x, 0, x + barWidth, screenHeight]);
            isBlack = ~isBlack;
        end

        Screen('FillRect', window, blue, [feetX, topY, feetX + feetWidth, topY + feetHeight]);
        Screen('FillRect', window, yellow, [feetX, bottomY, feetX + feetWidth, bottomY + feetHeight]);
        Screen('Flip', window);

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
