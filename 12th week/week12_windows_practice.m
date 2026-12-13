clear;
clc;
close all;
sca;

rng('shuffle');
Screen('Preference', 'SkipSyncTests', 0);
PsychDefaultSetup(1);

try
    % 화면 및 기본 색상 설정
    screens = Screen('Screens');
    screenNumber = max(screens);
    white = WhiteIndex(screenNumber);
    black = BlackIndex(screenNumber);
    gray = white / 2;

    [window, windowRect] = Screen('OpenWindow', screenNumber, gray);
    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');
    Screen('TextSize', window, 24);
    HideCursor;
    Priority(MaxPriority(window));

    screenWidth = windowRect(3);
    screenHeight = windowRect(4);
    [centerX, centerY] = RectCenter(windowRect);

    % 키보드 설정
    spaceKey = KbName('space');
    escKey = KbName('ESCAPE');
    KbReleaseWait;

    
    %% 정사각형 좌표판
    gridSize = 400; % 정사각형 한 변의 길이. 숫자를 200으로 작은 사각형, 600은 큰 사각형이 된다. 
    halfSizeOfGrid = gridSize / 2; % 나중 원형 그리드 반지름 미리 만들어둔다. 
    widthArray = (-halfSizeOfGrid : halfSizeOfGrid); % -200부터 +200까지 1씩 커지는 벡터이다. 대칭이라 0이 중앙에 온다. 0 포함 총 칸 수는 401칸이다. 
    [x, y] = meshgrid(widthArray, widthArray); % 401x401 
    % 야 감자야 이거 내가 이게 이해가 잘 안된다. 이거 주석을 떡칠하는게 아니라 내가 한것처럼 한줄로 옆에 두세문장 안에 설명 끝낼수 있게 하려는거거든 그걸 위해 이해를 돕기 위해 가르쳐주셈. 

    pixelsPerPeriod = 33; % 흰줄 1개 + 검은줄 1개가 차지하는 가로 픽셀. 숫자가 낮으면 촘촘하고 가늘어지고, 숫자가 굵으면 듬성듬성해진다. 즉 이 숫자가 낮으면 높은 SF, 높으면 낮은 SF이다. 
    gratingMatrix = sin(2 * pi * x / pixelsPerPeriod); % 가로 좌표 x만 이용해 세로 방향을 계산한다. y를 쓰면 가로 줄무늬가 된다. 
    % 이 수식 이해 안됨. 감자야. 큰일났다. 
    grayVal = 128; % 이미지 행렬 계산에 쓸 회색 스칼라이다.
    grayscaleImageMatrix = grayVal + 127 * gratingMatrix; % 이것도 이해안됨 감자야. 큰일났다. 나 설득해라. 이해안됨.

    %% 사각 격자 출력 파트 
    angle = 20; % 0이면 수직 줄무늬, 20은 오른쪽으로 20도 기울어짐, 90은 가로 방향으로 누웠고 -20은 왼쪽으로 20도 기울어진다.
    gratingtexture = Screen('MakeTexture', window, grayscaleImageMatrix); % 2차원 밝기 행렬을 GPU에 텍스쳐 이미지로 등록한다. MakeTexture + DrawTexture 조합은 원하는 각도로 회전할 수 있다. 

    dstRect = CenterRectOnPointd([0,0, gridSize, gridSize], centerX, centerY); % 정사각형 틀을 화면 정중앙에 맞춘다. 목표 사각형의 [left, top, right, bottom]을 계산한다. 
    % 감자야. 변수명 다른걸로 내가 이해할수 있게 제시해라. 뭐하려는건지 알겠다. 

    Screen('DrawTexture', window, gratingtexture, [], dstRect, angle); % window에 gratingtexture를 그리는데 []를 통해 전체를 사용하고 dstRect가 화면 정중앙 목표 위치와 크기이고 angle만큼 회전시킨다.

    % 하단 안내 문구 출력 및 화면 갱신 
    DrawFormattedText(window, 'Press SPACE for next stimulus / ESC to exit', 'center', screenHeight * 0.85, white);
    Screen('Flip', window);

    % 키보드 대기 (SPACE -> 다음 자극 / ESC -> 중단) 
    RestrictKeysForKbCheck([spaceKey, escKey]);
    while true
        [~, ~, keyCode] = KbCheck;
        if keyCode(escKey)
            error('사용자에 의해 중단되었습니다.');
        end
        if keyCode(spaceKey)
            KbReleaseWait;
            break;
        end
    end
    RestrictKeysForKbCheck([]);

    circleImg = grayscaleImageMatrix; % 원본을 복사했다. 
    outsideMask = x.^2 + y.^2 > halfSizeOfGrid^2; % 원 밖의 픽셀을 찾는 논리 행렬을 만든다. 원의 중심에서 특정 거리까지 반지름보다 큰 영역을 true로 골라낸다. "<="를 사용하면 원 안 회색이 지워진다. 
    circleImg(outsideMask) = grayVal; % 원 밖인 칸만 골라 배경 회색으로 칠했다.  
    circleTexture = Screen('MakeTexture', window, circleImg); % GPU 텍스처로 원형으로 잘린 행렬을 등록한다. 
    Screen('DrawTexture', window, circleTexture, [], dstRect, angle); % 1번 사각형과 같은 위치, 같은 각도로 백버퍼에 그렸다. 
    DrawFormattedText(window, 'Press SPACE or ESC to exit', 'center', screenHeight * 0.85, white); % 하단 종료 안내 문구 출력 

    Screen('Flip', window);

    % 종료 대기 
    RestrictKeysForKbCheck([spaceKey, escKey]);
    while true
        [~, ~, keyCode] = KbCheck;
        if keyCode(spaceKey) || keyCode(escKey)
            KbReleaseWait;
            break;
        end
    end

    % 정상 종료 
    RestrictKeysForKbCheck([]);
    Priority(0);
    fclose('all');
    sca;
    ShowCursor;
catch info
    RestrictKeysForKbCheck([]);
    Priority(0);
    fclose('all');
    sca;
    ShowCursor;
    rethrow(info);
end
