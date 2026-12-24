clear;
clc;
close all;

rng('shuffle');

window = [];
try
    % 화면, 색 설정
    white = 255;
    black = 0;
    gray = 128;
    [window, windowRect] = PsychMetal('OpenWindow', 0, gray);
    PsychMetal('HideCursor'); % 커서 숨김

    % 모니터 좌표 및 키보드 설정
    screenWidth = windowRect(3) - windowRect(1);
    screenHeight = windowRect(4) - windowRect(2);
    centerY = (windowRect(2) + windowRect(4)) / 2;
    escKey = 41;   % ESC (HID usage 41)
    spaceKey = 44; % SPACE (HID usage 44)
    PsychMetal('KbWait', true); % 키를 떼고 시작 (기존 KbReleaseWait 대체)

    % 자극 파라미터 설정
    barWidth = 50; % 세로 줄무늬 막대 1칸의 가로 길이
    feetWidth = 160; % 발(움직이는것) 가로 폭. 짝수
    feetHeight = 24; % 발의 세로 높이
    speed = 1; % 발이 한번에 움직이는 속도
    blue = [0, 0, 166]; % 위쪽 어두운 발
    yellow = [255, 255, 0]; % 아래쪽 밝은 발
    tilt = 50;
    wiggleWidth = 20;
    wiggleHeight = 80;

    % 12주차 구현 참고

    %% 배경 구현
    pixelsPerPeriod = 2 * barWidth; % 1주기를 검은막대 1개 + 흰막대 1개
    x = 1 : screenWidth; % 화면 왼쪽끝부터 오른쪽끝까지
    gratingMatrix = sind(360 * x / pixelsPerPeriod); % pixelsPerPeriod마다 한 주기를 가진다.
    gratingImg = uint8(white * (gratingMatrix < 0) + black * (gratingMatrix >= 0));
    % 주기에서 음수이면 흰색(255), 양수이면 검정(0)으로 색을 넣는다. (uint8로 0~255 그대로 전달)
    gratingTexture = PsychMetal('MakeTexture', window, gratingImg); % GPU 텍스처로 등록을 한다.

    %% 두 발 구현
    footOffsetY = 80; % 화면 가운데에서 위, 아래로 80픽셀씩 떨어뜨리겠다.
    topFoot = [0, centerY - footOffsetY - feetHeight / 2, feetWidth, centerY - footOffsetY + feetHeight / 2];
    % 발 사각형 중심을 발 너비의 절반만큼, 가운데에서 80px 위로 오게
    bottomFoot = [0, centerY + footOffsetY - feetHeight / 2, feetWidth, centerY + footOffsetY + feetHeight / 2];
    % 발 사각형 중심을 발 너비의 절반만큼, 가운데에서 80px 아래로 오게

    feetX = 0; % 왼쪽 끝에서 출발
    moveDirection = 1; % 이동 방향에 대한 부호. +1이면 오른쪽 이동, -1이면 왼쪽 이동
    useWiggle = false; % 스페이스를 누르면 ~를 통해 wiggle 사용이 된다.
    spaceWasDown = false; % 스페이스바 눌렸는지 기억하게 해서 딱 한번 눌린것만 입력받는다.

    while true
        PsychMetal('DrawTexture', window, gratingTexture, [], windowRect, 0, 0); % 배경 그리기 (filterMode=0: nearest)
        if useWiggle
            topY1 = centerY - footOffsetY - wiggleHeight / 2;
            topY2 = centerY - footOffsetY + wiggleHeight / 2;
            bottomY1 = centerY + footOffsetY - wiggleHeight / 2;
            bottomY2 = centerY + footOffsetY + wiggleHeight / 2;
            topFootPoints = [feetX + tilt, topY1; feetX + tilt + wiggleWidth, topY1; feetX + wiggleWidth, topY2; feetX, topY2];
            % 위의 발 평행사변형 꼭짓점 4개(위쪽 두점만 tilt만큼 이동)
            bottomFootPoints = [feetX + tilt, bottomY1; feetX + tilt + wiggleWidth, bottomY1; feetX + wiggleWidth, bottomY2; feetX, bottomY2];
            % 아래 발 평행사변형 꼭짓점 4개(위쪽 두점만 tilt만큼 이동)
            PsychMetal('FillPoly', window, blue, topFootPoints);
            % 파란 발을 그린다
            PsychMetal('FillPoly', window, yellow, bottomFootPoints);
            % 노란 발을 그린다
        else
            PsychMetal('FillRect', window, blue, topFoot + [feetX, 0, feetX, 0]); % 파란 발을 feetX만큼 옮겨서 칠한다.
            PsychMetal('FillRect', window, yellow, bottomFoot + [feetX, 0, feetX, 0]); % 노란 발을 feetX만큼 옮겨서 칠한다.
        end
        PsychMetal('Flip', window);

        feetX = feetX + moveDirection * speed; % 이동방향과 얼마나 움직이는지 결정한다.
        if useWiggle, activeWidth = wiggleWidth + tilt; else, activeWidth = feetWidth; end
        if feetX <= 0
            moveDirection = 1; % 0보다 작아지면 다시 오른쪽으로 간다
        elseif feetX + activeWidth >= screenWidth % 오른쪽에 박으면 왼쪽으로 방향을 튼다.
            moveDirection = -1;
        end

        % 키 검사
        [~, ~, keyCode] = PsychMetal('KbCheck');
        if keyCode(escKey)
            break;
        end
        if keyCode(spaceKey) && ~spaceWasDown
            useWiggle = ~useWiggle;
        end
        spaceWasDown = keyCode(spaceKey);
    end

    PsychMetal('ShowCursor');
    PsychMetal('Close', window);
    window = [];
catch info
    try
        if ~isempty(window)
            PsychMetal('Close', window);
        end
    catch
    end
    try
        PsychMetal('ShowCursor');
    catch
    end
    rethrow(info);
end
