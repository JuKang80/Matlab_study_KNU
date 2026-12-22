% 13주차 PTB-3 관용 참고본 - Stepping feet 착시 (Intel Mac / Windows 겸용)
% 참고 공식 PsychDemos: edit DriftDemo2 (VBL 기반 Flip 루프), PsychDemos/PsychTutorials/DriftingMaskedGratingTutorial.m (OffsetRect), PsychDemos/ProceduralGarboriumDemo.m (CenterRectOnPointd)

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
    [window, windowRect] = Screen('OpenWindow', screenNumber, white, openWindowRect);
    HideCursor;

    [screenWidth, screenHeight] = Screen('WindowSize', window);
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

    barX = 0 : 2 * barWidth : screenWidth - 1;
    barRects = [barX; zeros(size(barX)); barX + barWidth; repmat(screenHeight, size(barX))];

    baseFoot = SetRect(0, 0, feetWidth, feetHeight);
    footOffsetY = 80 - feetHeight / 2;
    topFoot = CenterRectOnPointd(baseFoot, feetWidth / 2, centerY - footOffsetY);
    bottomFoot = CenterRectOnPointd(baseFoot, feetWidth / 2, centerY + footOffsetY);
    footColors = [blue; yellow]';

    feetX = 0;
    moveDirection = 1;
    vbl = Screen('Flip', window);

    while true
        Screen('FillRect', window, black, barRects);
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
