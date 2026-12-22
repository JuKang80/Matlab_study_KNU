clear; 
clc; 
close all; 
sca;

rng('shuffle');
Screen('Preference', 'SkipSyncTests', 1);
PsychDefaultSetup(1);

try
    % 화면, 색 설정
    screenNumber = max(Screen('Screens'));
    white = WhiteIndex(screenNumber); 
    black = BlackIndex(screenNumber);
    gray = white / 2;
    [window, windowRect] = Screen('OpenWindow', screenNumber, gray, []);
    HideCursor; %  커서 숨김

    % 모니터 좌표 및 키보드 설정
    screenWidth = windowRect(3);
    screenHeight = windowRect(4);
    [~, centerY] = RectCenter(windowRect);
    escKey = KbName('ESCAPE');
    spaceKey = KbName('space');
    KbReleaseWait;
    RestrictKeysForKbCheck([escKey, spaceKey]);

    % 자극 파라미터 설정 
    barWidth = 10; % 세로 줄무늬 막대 1칸의 가로 길이
    feetWidth = 60; % 발(움직이는것) 가로 폭. 짝수
    feetHeight = 24; % 발의 세로 높이
    speed = 5; % 발이 한번에 움직이는 속도
    blue = [0, 0, 166]; % 위쪽 어두운 발 
    yellow = [255, 255, 0]; % 아래쪽 밝은 발
    slant = 15;
    % [파라미터 변화 효과] barWidth vs feetWidth: 짝수 배(60/10=6)면 번갈아 내딛는 Step, 홀수 배(50/10=5)면 벌레처럼 늘었다 줄어듦 (Bach의 Wiggle은 막대 회전이 아닌 발 도형을 평행사변형으로 바꾼 변형)
    % feetHeight & footOffsetY: 발 두께·간격이 가시성을 바꾸며, 두 발 사이 중앙을 바라볼수록 착시가 강해짐
    % blue / yellow 명도: 흑·백 막대와의 명도 대비가 착시의 핵심 (둘 다 중간 회색으로 두거나 강한 테두리를 주면 착시 소멸)
    % speed: 값이 클수록 빨라지고, 낮출수록 번갈아 내딛는 지각이 더 또렷해짐

    % 12주차 구현 참고

    %% 배경 구현
    pixelsPerPeriod = 2 * barWidth; % 1주기를 검은막대 1개 + 흰막대 1개, 총 20px
    x = 1 : screenWidth; % 화면 왼쪽끝부터 오른쪽끝까지
    gratingMatrix = sind(360 * x / pixelsPerPeriod); % 20px마다 한 주기를 가진다. 
    gratingImg = white * (gratingMatrix < 0) + black * (gratingMatrix >= 0);
    % 주기에서 음수이면 흰색, 양수이면 검정으로 색을 넣는다. 
    gratingTexture = Screen('MakeTexture', window, gratingImg); % GPU 텍스처로 등록을 한다. 

    %% 두 발 구현
    baseFoot = SetRect(0, 0, feetWidth, feetHeight); % 가로 60, 세로 24 사각형을 만든다. 
    footOffsetY = 80; % 화면 가운데에서 위, 아래로 80픽셀씩 떨어뜨리겠다. 
    topFoot = CenterRectOnPointd(baseFoot, feetWidth / 2, centerY - footOffsetY);
    % basefoot 사각형 중심을 발 너비의 절반만큼, 가운데에서 80px 위로 오게
    bottomFoot = CenterRectOnPointd(baseFoot, feetWidth / 2, centerY + footOffsetY);
    % basefoot 사각형 중심을 발 너비의 절반만큼, 가운데에서 80px 아래로 오게
    topY1 = centerY - footOffsetY - feetHeight / 2;
    topY2 = centerY - footOffsetY + feetHeight / 2;
    bottomY1 = centerY + footOffsetY - feetHeight / 2;
    bottomY2 = centerY + footOffsetY + feetHeight / 2;

    feetX = 0; % 왼쪽 끝에서 출발
    moveDirection = 1; % 이동 방향에 대한 부호. +1이면 오른쪽 이동, -1이면 왼쪽 이동
    useWiggle = false;
    spaceWasDown = false;

    while true
        Screen('DrawTexture', window, gratingTexture, [], windowRect, 0, 0); % 배경 그리기
        if useWiggle
            topFootPoints = [feetX + slant, topY1; feetX + slant + feetWidth, topY1; feetX + feetWidth, topY2; feetX, topY2];
            bottomFootPoints = [feetX + slant, bottomY1; feetX + slant + feetWidth, bottomY1; feetX + feetWidth, bottomY2; feetX, bottomY2];
            Screen('FillPoly', window, blue, topFootPoints);
            Screen('FillPoly', window, yellow, bottomFootPoints);
        else
            Screen('FillRect', window, blue, OffsetRect(topFoot, feetX, 0)); % 파란 발을 feetX만큼 옮겨서 칠한다.
            Screen('FillRect', window, yellow, OffsetRect(bottomFoot, feetX, 0)); % 노란 발을 feetX만큼 옮겨서 칠한다.
        end
        Screen('Flip', window);

        feetX = feetX + moveDirection * speed;
        if feetX <= 0
            moveDirection = 1; % 0보다 작아지면 다시 오른쪽으로 간다
        elseif feetX + feetWidth >= screenWidth % 오른쪽에 박으면 왼쪽으로 방향을 튼다. 
            moveDirection = -1;
        end

        % 키 검사 
        [~, ~, keyCode] = KbCheck; 
        if keyCode(escKey)
            break;
        end
        if keyCode(spaceKey) && ~spaceWasDown
            useWiggle = ~useWiggle;
        end
        spaceWasDown = keyCode(spaceKey);
    end

    RestrictKeysForKbCheck([]); 
    ShowCursor; 
    sca;
catch info
    RestrictKeysForKbCheck([]); 
    ShowCursor; 
    sca;
    rethrow(info);
end
