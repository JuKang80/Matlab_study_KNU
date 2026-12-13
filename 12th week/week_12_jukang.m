% 1. 사각형 격자 자극을 구현해보세요.

% 2. 원형 격자 자극을 구현해보세요

% 기본설정 1
clear;
clc;
close all;
sca; 

rng('shuffle');
Screen('Preference', 'SkipSyncTests', 1); 
PsychDefaultSetup(1);

try
    % 기본 설정 2
    screens = Screen('Screens');
    screenNumber = max(screens); 
    % 색에 대한 처리는, 색 지각이나 휘도 관련 통제 요소가 필요한 것이 아니라면 RGB값으로 관리하는게 직관적이라 판단했다. 
    white = [255 255 255];
    black = [0 0 0];
    gray = [128 128 128];
    % 인덱스 방식을 사용하면 색상 테이블에서 값을 가져오는데 그게 우리가 아는 RGB값이 아닐 가능성이 있다. 
    % 잘 없을 것 같긴 하지만, 일단 연습 및 휘도/색 관련 통제가 엄격하지 않아도 되면 RGB number 방식이 나은것 같다. 
    
    % 기본 설정 3
    [window, windowRect] = Screen('OpenWindow', screenNumber, gray); 
    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');
    Screen('TextSize', window, 24);
    HideCursor;
    Priority(MaxPriority(window));

    % 가로, 세로, 중심 정보
    screenWidth = windowRect(3);
    screenHeight = windowRect(4);
    [centerX, centerY] = RectCenter(windowRect);

    % 키 맵핑
    spaceKey = KbName('space');
    escKey = KbName('ESCAPE');
    KbReleaseWait; 

    Screen('FillRect', window, gray);
    DrawFormattedText(window, 'Press SPACE or ESC to exit', 'center', 'center', white);
    Screen('Flip', window);


    % 여기에 12주차 구현
    % 1. 사각형 격자 자극을 구현해보세요.
    % [참고 1] edit GratingDemo (L29-35, L49-51, L101, L116, L143)
    %   - 배울 것: 2D 좌표 격자(meshgrid) + cos/sin 줄무늬 행렬 + gray + inc*... (0~255 밝기 변환)
    % [참고 2] edit DriftDemo2 + 본인 코드 10th week/week10_Jukang.m (L58-59, L84-85, L106)
    %   - 배울 것: MakeTexture -> CenterRectOnPoint -> DrawTexture 6번째 인자(angle)로 사각형 전체 ~20도 회전
    %   - 주의: DriftDemo2의 움직이는 애니메이션 while 루프는 무시하고, 텍스처 생성·회전 그리기만 가져오기

    [x y] = meshgrid(widthArrary, widthArrary);
    

    % [1번 -> 2번 화면 전환 (SPACE로 다음, ESC로 즉시 종료)]
    %   - 흐름: 1번 자극 Flip -> SPACE 대기(누르면 2번으로 이동, ESC면 error로 catch 안전 종료 또는 break) -> 2번 자극 Flip -> 아래 최종 SPACE/ESC 대기 후 종료
    %   - 방법: 아래쪽 '키 입력 코드'(while true + KbCheck + KbReleaseWait) 패턴을 그대로 재사용 (10th week/week10_Jukang.m L148-161 참고)
    %   - 주의: SPACE 입력 후 반드시 KbReleaseWait를 호출해야 키를 떼기 전에 2번 화면이 바로 넘어가 버리는 현상을 막을 수 있음

    % 2. 원형 격자 자극을 구현해보세요
    % [참고] 1번 격자 행렬 재사용 + 본인 코드 11th week/jukang_11.m (L101 원형 거리 조건)
    %   - 배울 것: 중심 기준 원 바깥(x.^2 + y.^2 > r^2) 픽셀만 1줄로 gray 덮어쓰기 -> MakeTexture + DrawTexture(..., angle)
    %   - 주의: GratingDemo L128은 가장자리가 흐린 가우시안(Gaussian)이지만, 이번 과제는 경계가 뚜렷한 원(하드 엣지)


    % 키 입력 코드
    RestrictKeysForKbCheck([spaceKey, escKey]);
        while true
            [~, ~, keyCode] = KbCheck;            % keyCode: 눌린 키 위치가 1로 표시되는 논리 벡터
            if keyCode(spaceKey) || keyCode(escKey)
                KbReleaseWait;
                break;
            end
        end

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