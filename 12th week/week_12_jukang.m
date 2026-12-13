% 1. 사각형 격자 자극을 구현해보세요.

% 2. 원형 격자 자극을 구현해보세요

% 기본설정 1
claer;
clc;
close all;
sca; 

rng(shuffle); 
Screen('Preference', 'SkipSyncTests', 1); 
PsychDefaultSetup(1);

try
    % 기본 설정 2
    screens = Screen('Screens');
    screenNumber = max(screens); 
    white = WhiteIndex(screenNumber);
    black = BlackIndex(screenNumber);
    gray = white / 2;
    
    % 기본 설정 3
    [window, windowRect] = Screen('OpenWindow', screenNumber, gray); 
    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');
    Screen('TextSize', window, 24);
    HideCursor;
    Priority(MaxPriority(window));

    % 가로, 세로, 중심 정보
    screenWidth = windowRect(3);
    screenHeight = windowRect(4);
    [cneterX, centerY] = RectCenter(windowRect); 

    % 키 맵핑
    spaceKey = KbName('space');
    escKey = KbName(ESCAPE);
    KbReleaseWait; 

    Screen('FillRect', window, gray);
    DrawFormattedText(window, 'Press SPACE or ESC to exit', 'cneter', 'center', white); 
    Screen('Flip', window);

    % 여기에 12주차 구현 
    % 1. 사각형 격자 자극을 구현해보세요.
    

    
    % 2. 원형 격자 자극을 구현해보세요


    % 키 입력 코드
    RestrictKeysForKbCheck([spaceKey, escKey]);
        while true
            [~, ~, keyCode] = KbCheck;            % keyCode: 눌린 키 위치가 1로 표시되는 논리 벡터
            if keyCode(spaceKey) || keyCode(escKey)
                KbReleaseWait;
                break;
            end
        end
catch info
    RestrictKeysForKbCheck([]);
    Priority(0);
    fclose('all');
    sca;
    ShowCursor;
    rethrow(info);
end 