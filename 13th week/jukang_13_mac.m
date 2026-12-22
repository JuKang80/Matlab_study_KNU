clear; 
clc; 
close all; 
sca;

rng('shuffle');
Screen('Preference', 'SkipSyncTests', 2);
Screen('Preference', 'TextRenderer', 0);
Screen('Preference', 'VisualDebugLevel', 1);
Screen('Preference', 'ConserveVRAM', 64);
PsychDefaultSetup(1);

try
    % 화면, 색 설정
    screenNumber = max(Screen('Screens'));
    white = WhiteIndex(screenNumber); 
    black = BlackIndex(screenNumber);
    gray = white / 2;
    [window, windowRect] = Screen('OpenWindow', screenNumber, gray, [0, 0, 1280, 800]);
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
    barWidth = 20; % 세로 줄무늬 막대 1칸의 가로 길이
    feetWidth = 80; % 발(움직이는것) 가로 폭. 짝수
    feetHeight = 24; % 발의 세로 높이
    speed = 4; % 발이 한번에 움직이는 속도
    blue = [0, 0, 166]; % 위쪽 어두운 발 
    yellow = [255, 255, 0]; % 아래쪽 밝은 발
    tilt = 50; %
    wiggleWidth = 20;
    wiggleHeight = 80;

    % 12주차 구현 참고

    %% 배경 구현
    pixelsPerPeriod = 2 * barWidth; % 1주기를 검은막대 1개 + 흰막대 1개, 총 40px
    x = 1 : screenWidth; % 화면 왼쪽끝부터 오른쪽끝까지
    gratingMatrix = sind(360 * x / pixelsPerPeriod); % 40px마다 한 주기를 가진다.
    gratingImg = white * (gratingMatrix < 0) + black * (gratingMatrix >= 0);
    % 주기에서 음수이면 흰색, 양수이면 검정으로 색을 넣는다. 
    gratingTexture = Screen('MakeTexture', window, gratingImg); % GPU 텍스처로 등록을 한다. 

    %% 두 발 구현
    baseFoot = SetRect(0, 0, feetWidth, feetHeight); % 가로 80, 세로 24 사각형을 만든다.
    footOffsetY = 80; % 화면 가운데에서 위, 아래로 80픽셀씩 떨어뜨리겠다. 
    topFoot = CenterRectOnPointd(baseFoot, feetWidth / 2, centerY - footOffsetY);
    % basefoot 사각형 중심을 발 너비의 절반만큼, 가운데에서 80px 위로 오게
    bottomFoot = CenterRectOnPointd(baseFoot, feetWidth / 2, centerY + footOffsetY);
    % basefoot 사각형 중심을 발 너비의 절반만큼, 가운데에서 80px 아래로 오게

    feetX = 0; % 왼쪽 끝에서 출발
    moveDirection = 1; % 이동 방향에 대한 부호. +1이면 오른쪽 이동, -1이면 왼쪽 이동
    useWiggle = false; % 스페이스를 누르면 ~를 통해 wiggle 사용이 된다.
    spaceWasDown = false; % 스페이스바 눌렸는지 기억하게 해서 딱 한번 눌린것만 입력받는다.

    while true
        Screen('DrawTexture', window, gratingTexture, [], windowRect, 0, 0); % 배경 그리기
        if useWiggle
            topY1 = centerY - footOffsetY - wiggleHeight / 2;
            topY2 = centerY - footOffsetY + wiggleHeight / 2;
            bottomY1 = centerY + footOffsetY - wiggleHeight / 2;
            bottomY2 = centerY + footOffsetY + wiggleHeight / 2;
            topFootPoints = [feetX + tilt, topY1; feetX + tilt + wiggleWidth, topY1; feetX + wiggleWidth, topY2; feetX, topY2];
            % 위의 발 평행사변형 꼭짓점 4개(위쪽 두점만 tilt만큼 이동)
            bottomFootPoints = [feetX + tilt, bottomY1; feetX + tilt + wiggleWidth, bottomY1; feetX + wiggleWidth, bottomY2; feetX, bottomY2];
            % 아래 발 평행사변형 꼭짓점 4개(위쪽 두점만 tilt만큼 이동)
            Screen('FillPoly', window, blue, topFootPoints);
            % 파란 발을 그린다
            Screen('FillPoly', window, yellow, bottomFootPoints);
            % 노란 발을 그린다
        else
            Screen('FillRect', window, blue, OffsetRect(topFoot, feetX, 0)); % 파란 발을 feetX만큼 옮겨서 칠한다.
            % OffsetRect(원본사각형, x이동량, y이동량)
            Screen('FillRect', window, yellow, OffsetRect(bottomFoot, feetX, 0)); % 노란 발을 feetX만큼 옮겨서 칠한다.
        end
        Screen('Flip', window);

        feetX = feetX + moveDirection * speed; % 이동방향과 얼마나 움직이는지 결정한다.
        if useWiggle, activeWidth = wiggleWidth + tilt; else, activeWidth = feetWidth; end
        if feetX <= 0
            moveDirection = 1; % 0보다 작아지면 다시 오른쪽으로 간다
        elseif feetX + activeWidth >= screenWidth % 오른쪽에 박으면 왼쪽으로 방향을 튼다.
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
