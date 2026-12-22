% 13주차 과제 - Cross-OS (Intel Mac / Windows 겸용: Stepping feet 착시 -> Mainz-Linez 착시)

clear;
clc;
close all;
sca;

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
    bKey = KbName('b');
    escKey = KbName('ESCAPE');
    KbReleaseWait;
    RestrictKeysForKbCheck([spaceKey, bKey, escKey]);

    %% 1. Stepping feet motion illusion
    % 격자와 발 색 (원본 0~1 값을 0~255로 환산)
    colorBarLight = [242, 242, 242]; % 밝은 막대 0.95
    colorBarDark = [13, 13, 13];     % 어두운 막대 0.05
    colorFootLight = [247, 247, 0];  % 노란 발 (0.97, 0.97, 0)
    colorFootDark = [0, 0, 166];     % 파란 발 (0, 0, 0.65)

    % 원본 Step 모양 기본값
    feetWidth = 60;
    feetHeight = 24;
    barsPerFoot = 8;
    barWidth = feetWidth / barsPerFoot; % 7.5 px
    speed = 2;                          % 실제 이동 속도 = speed * 10 px/s

    feetPos = 0;      % 두 발의 왼쪽 x 좌표
    polarity = 1;     % 이동 방향 (+1 오른쪽, -1 왼쪽)
    lastT = GetSecs;  % 이전 프레임 시각

    while true
        % 경과 시간(dt)만큼 두 발을 같은 속도로 이동
        nowT = GetSecs;
        dt = nowT - lastT;
        lastT = nowT;
        feetPos = feetPos + polarity * speed * dt * 10;

        % 좌우 벽에 닿으면 방향 반전
        if feetPos <= 0
            polarity = 1;
        end
        if feetPos + feetWidth > screenWidth
            polarity = -1;
        end

        % 배경
        Screen('FillRect', window, gray);

        % 세로 격자: 왼쪽부터 어두운 막대, 밝은 막대 순으로 번갈아 그림
        % 다른 방법: 격자를 한 번 Screen('MakeTexture')로 구워 두고 DrawTexture로 그려도 된다.
        isDark = false;
        for x = 0 : barWidth : screenWidth
            isDark = ~isDark;
            if isDark
                barColor = colorBarDark;
            else
                barColor = colorBarLight;
            end
            Screen('FillRect', window, barColor, [x, 0, x + barWidth, screenHeight]);
        end

        % 두 발: 파란 발(위), 노란 발(아래)을 같은 feetPos로 그림
        % 다른 방법: Wiggle 모양은 Screen('FillPoly')의 평행사변형으로 구현할 수 있다.
        Screen('FillRect', window, colorFootDark, ...
            [feetPos, 80, feetPos + feetWidth, 80 + feetHeight]);
        Screen('FillRect', window, colorFootLight, ...
            [feetPos, screenHeight - 80 - feetHeight, feetPos + feetWidth, screenHeight - 80]);

        % 하단 안내 문구 (격자 위에서도 잘 보이도록 회색 띠를 깔고 출력)
        Screen('FillRect', window, gray, [0, screenHeight - 60, screenWidth, screenHeight]);
        DrawFormattedText(window, 'SPACE: Next illusion / ESC: Exit', 'center', screenHeight - 38, white);

        Screen('Flip', window);

        % 키 입력: ESC 즉시 중단, SPACE 다음 착시로 이동
        [~, ~, keyCode] = KbCheck;
        if keyCode(escKey)
            error('사용자에 의해 중단되었습니다.');
        end
        if keyCode(spaceKey)
            KbReleaseWait;
            break;
        end
    end

    %% 2. Mainz-Linez illusion
    % 원본 기본값 (angle = 90도 기준 세로선 6개, 빨간 공 6개, 검은 X 3개)
    speed = 60;       % 각속도 계수 (speed / 60 rad/s)
    angle = 90;       % 전체 회전 각도(도)
    amplitude = 20;   % 사인파 선의 진폭(px)
    lineWidth = 5;    % 흰 선의 굵기(px)
    radius = 15;      % 빨간 공 반지름(px)
    colorBall = [255, 0, 0]; % 빨간 공

    % 가로·세로 중 짧은 변을 기준으로 잡아 모든 요소가 화면 안에 들어오게 함
    stageHalf = min(centerX, centerY);
    period = 2 * round(stageHalf / 5); % 사인파 한 주기 길이
    stageSize = stageHalf * 0.8;       % 무대 반폭

    lineYs = [-0.9, -0.6, -0.3, 0.3, 0.6, 0.9] * stageSize; % 회전 전 기준선 6개
    lineX = -stageSize : 2 : stageSize - 2;            % 선 샘플 x 좌표 (2 px 간격)

    isLineVisible = true;  % SPACE로 선 보이기/숨기기
    isBallsFront = true;   % B로 공/선 앞뒤 순서 반전
    prevSpaceDown = false;
    prevBDown = false;
    t0 = GetSecs;

    % 회전 좌표 (x, y) -> PTB 화면 좌표 변환
    % screenX = centerX + x*cosd(angle) + y*sind(angle)
    % screenY = centerY + x*sind(angle) - y*cosd(angle)
    % 다른 방법: Screen('glTranslate') / glRotate / glScale로 원본 CTM을 그대로 재현할 수 있다.
    cosA = cosd(angle);
    sinA = sind(angle);

    while true
        t = GetSecs - t0;
        ballPos = stageSize * sin((speed / 60) * t); % 모든 공이 같은 x(회전 전)로 이동

        Screen('FillRect', window, gray); % 배경

        % 흰 사인파 선 6개와 빨간 공 6개
        for i = 1:numel(lineYs)
            yLine = lineYs(i);

            % 선 좌표 (회전 전 -> 화면)
            yPre = yLine + amplitude * sin(2 * pi * lineX / period);
            uLine = lineX * cosA + yPre * sinA;
            vLine = -lineX * sinA + yPre * cosA;
            lineXY = [centerX + uLine; centerY - vLine];

            % DrawLines는 두 열씩 한 선분으로 그리므로, 점을 이어 붙여 연속 곡선 행렬을 만든다
            lineSeg = zeros(2, 2 * (size(lineXY, 2) - 1));
            lineSeg(:, 1:2:end) = lineXY(:, 1:end-1);
            lineSeg(:, 2:2:end) = lineXY(:, 2:end);

            % 공 중심 좌표 (회전 전 (ballPos, yLine) -> 화면)
            uBall = ballPos * cosA + yLine * sinA;
            vBall = -ballPos * sinA + yLine * cosA;
            ballCX = centerX + uBall;
            ballCY = centerY - vBall;
            ballRect = [ballCX - radius, ballCY - radius, ballCX + radius, ballCY + radius];

            % isBallsFront이면 선을 먼저, 아니면 공을 먼저 그려 앞뒤 순서를 바꿈
            if isBallsFront && isLineVisible
                Screen('DrawLines', window, lineSeg, lineWidth, white);
            end
            Screen('FillOval', window, colorBall, ballRect);
            if ~isBallsFront && isLineVisible
                Screen('DrawLines', window, lineSeg, lineWidth, white);
            end
        end

        % 검은 X 3개 (회전 전 (0,0), (+stageSize,0), (-stageSize,0) -> 화면 세로 배열)
        s = radius * 0.5 / sqrt(2);
        xCenters = [0, stageSize, -stageSize];
        for i = 1:numel(xCenters)
            cxPre = xCenters(i);
            cyPre = 0;

            % X의 두 대각선 끝점 (회전 전 좌표)
            p1x = [cxPre - s, cxPre + s];
            p1y = [cyPre - s, cyPre + s];
            p2x = [cxPre - s, cxPre + s];
            p2y = [cyPre + s, cyPre - s];

            % 회전 후 PTB 좌표로 변환
            p1 = [centerX + p1x * cosA + p1y * sinA; ...
                  centerY + p1x * sinA - p1y * cosA];
            p2 = [centerX + p2x * cosA + p2y * sinA; ...
                  centerY + p2x * sinA - p2y * cosA];
            Screen('DrawLines', window, p1, 2, black);
            Screen('DrawLines', window, p2, 2, black);
        end

        % 하단 안내 문구
        DrawFormattedText(window, 'SPACE: Lines ON/OFF / B: Balls Front/Back / ESC: Exit', ...
            'center', screenHeight - 30, white);

        Screen('Flip', window);

        % 키 입력: ESC 즉시 중단, SPACE와 B는 눌린 순간에만 토글
        [~, ~, keyCode] = KbCheck;
        if keyCode(escKey)
            error('사용자에 의해 중단되었습니다.');
        end
        if keyCode(spaceKey) && ~prevSpaceDown
            isLineVisible = ~isLineVisible;
        end
        if keyCode(bKey) && ~prevBDown
            isBallsFront = ~isBallsFront;
        end
        prevSpaceDown = keyCode(spaceKey);
        prevBDown = keyCode(bKey);
    end

catch info
    RestrictKeysForKbCheck([]);
    Priority(0);
    fclose('all');
    sca;
    ShowCursor;
    rethrow(info);
end
