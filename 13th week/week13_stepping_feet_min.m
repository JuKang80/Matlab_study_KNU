% 13주차 최소 구현본 - Stepping feet 착시 (Intel Mac / Windows 겸용)
% 참고: 7th week/Week_7th.m (FillRect + while + KbCheck 기본 구조)

clear; clc; close all; sca;

% OS별 최소 환경 설정 (Intel Mac 창 모드 / Windows 전체 화면)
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
    %% 1. 화면 및 키보드 설정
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

    %% 2. 자극 파라미터 설정 (발 폭은 막대 폭의 짝수 배)
    barWidth = 10;          % 세로 막대 폭(px)
    feetWidth = 60;         % 발 가로 폭(px, 막대 6개 = 짝수)
    feetHeight = 24;        % 발 세로 높이(px)
    speed = 30;             % 이동 속도(px/s)
    blue = [0, 0, 166];     % 어두운 발(위) RGB
    yellow = [255, 255, 0]; % 밝은 발(아래) RGB
    topY = centerY - 80;
    botY = centerY + 80 - feetHeight;
    feetX = 0;              % 두 발의 공통 왼쪽 x 좌표(px)
    moveDir = 1;            % 이동 방향 (+1 오른쪽, -1 왼쪽)
    lastT = GetSecs;

    %% 3. 애니메이션 루프 (ESC로 종료)
    while true
        nowT = GetSecs;
        dt = nowT - lastT;
        lastT = nowT;
        feetX = feetX + moveDir * speed * dt;
        if feetX <= 0
            moveDir = 1;
        elseif feetX + feetWidth >= screenWidth
            moveDir = -1;
        end

        % 흑백 세로 줄무늬 그리기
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

        % 두 발 그리기 (항상 같은 feetX로 이동)
        Screen('FillRect', window, blue, [feetX, topY, feetX + feetWidth, topY + feetHeight]);
        Screen('FillRect', window, yellow, [feetX, botY, feetX + feetWidth, botY + feetHeight]);
        Screen('Flip', window);

        [~, ~, keyCode] = KbCheck;
        if keyCode(escKey)
            break;
        end
    end

    %% 4. 정상 종료
    RestrictKeysForKbCheck([]); ShowCursor; sca;
catch info
    RestrictKeysForKbCheck([]); ShowCursor; sca;
    rethrow(info);
end
