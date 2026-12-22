% 13주차 최소 구현본 - Mainz-Linez 착시 (Intel Mac / Windows 겸용)
% 참고: boilerplate/Boilerplate_IntelMac.m (DrawLines 응시점 + KbCheck 기본 구조)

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
    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');
    HideCursor;

    [centerX, centerY] = RectCenter(windowRect);
    escKey = KbName('ESCAPE');
    KbReleaseWait;
    RestrictKeysForKbCheck(escKey);

    %% 2. 자극 파라미터 설정 (세로 사인파 6개 + 빨간 공 6개 + 검은 X 3개)
    stageHalf = min(centerX, centerY);
    stageSize = stageHalf * 0.8;        % 무대 반폭(px)
    period = 2 * round(stageHalf / 5);  % 사인파 한 주기(px)
    amplitude = 20;                     % 사인파 진폭(px)
    lineWidth = 5;                      % 흰 선 굵기(px)
    radius = 15;                        % 빨간 공 반지름(px)
    omega = 1;                          % 공 왕복 각속도(rad/s)
    red = [255, 0, 0];
    lineXs = centerX + [-0.9, -0.6, -0.3, 0.3, 0.6, 0.9] * stageSize;
    yOffset = -stageSize : 2 : stageSize;
    xWave = amplitude * sin(2 * pi * yOffset / period);
    yPts = centerY + yOffset;
    xYs = [centerY - stageSize, centerY, centerY + stageSize];
    s = radius * 0.5 / sqrt(2);         % 검은 X 반폭(px)
    t0 = GetSecs;

    %% 3. 애니메이션 루프 (ESC로 종료)
    while true
        t = GetSecs - t0;
        ballY = centerY + stageSize * sin(omega * t);
        Screen('FillRect', window, gray);

        % 흰 사인파 선 6개와 직선 왕복 빨간 공 6개
        for k = 1:numel(lineXs)
            lineXY = [lineXs(k) + xWave; yPts];
            lineSeg = zeros(2, 2 * (size(lineXY, 2) - 1));
            lineSeg(:, 1:2:end) = lineXY(:, 1:end-1);
            lineSeg(:, 2:2:end) = lineXY(:, 2:end);
            Screen('DrawLines', window, lineSeg, lineWidth, white);
            ballRect = [lineXs(k) - radius, ballY - radius, lineXs(k) + radius, ballY + radius];
            Screen('FillOval', window, red, ballRect);
        end

        % 중앙 세로축 검은 X 응시점 3개
        for k = 1:numel(xYs)
            xy = [centerX - s, centerX + s, centerX - s, centerX + s; ...
                  xYs(k) - s,  xYs(k) + s,  xYs(k) + s,  xYs(k) - s];
            Screen('DrawLines', window, xy, 2, black);
        end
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
