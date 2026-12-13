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
    gridSize = 400; % 정사각형 한 변의 길이
    halfSizeOfGrid = gridSize / 2; % 나중 원형 그리드 반지름 미리 만들어둔다
    widthArray = (-halfSizeOfGrid : halfSizeOfGrid); % -200~+200 대칭 벡터 (0 포함 401칸)
    [x, y] = meshgrid(widthArray, widthArray); % 배열 두 개를 엮어 2차원 (x, y) 좌표판 생성

    pixelsPerPeriod = 33; % 흰줄 1개 + 검은줄 1개 가로 픽셀 (낮을수록 높은 SF)
    gratingMatrix = sind(360 * x / pixelsPerPeriod); % x로 세로 줄무늬 계산 (33픽셀마다 사인파 1세트)
    grayVal = 128; % 이미지 행렬 계산에 쓸 회색 스칼라
    grayscaleImageMatrix = grayVal + 127 * gratingMatrix; % -1~+1을 1~255(검정~흰색) 밝기 범위로 변환

    %% 사각 격자 출력 파트
    angle = 20; % 0은 수직, 20은 오른쪽 20도 기울어짐
    gratingtexture = Screen('MakeTexture', window, grayscaleImageMatrix); % 2차원 밝기 행렬을 GPU 텍스처로 등록
    stimulusRect = CenterRectOnPoint([0, 0, gridSize, gridSize], centerX, centerY); % 정사각형 틀을 화면 정중앙에 맞춤
    Screen('DrawTexture', window, gratingtexture, [], stimulusRect, angle); % 전체 텍스처를 정중앙에 angle만큼 회전해 그림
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

    %% 원형 격자 출력 파트
    circleImg = grayscaleImageMatrix; % 원본 복사
    outsideMask = x.^2 + y.^2 > halfSizeOfGrid^2; % 반지름보다 바깥쪽 픽셀을 true로 골라냄
    circleImg(outsideMask) = grayVal; % 원 밖인 칸만 배경 회색으로 칠함
    circleTexture = Screen('MakeTexture', window, circleImg); % 원형으로 잘린 행렬을 GPU 텍스처로 등록
    Screen('DrawTexture', window, circleTexture, [], stimulusRect, angle); % 사각 격자와 같은 위치·각도로 백버퍼에 그림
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

%% Priority를 사용하는 것이 좋을까 
% CPU가 일하는 방식은 한번에 하나의 명령만 처리 가능하다. 
% 하지만 우리 눈에는 동영상도 동시에 보여지고 노래도 틀고 매트랩 코드도 보여주고 슬랙도 동시에 사용 가능하다. 
% 이것을 가능하게 해주는 것이 OS 스케줄링이다. 
% OS 스케줄링을 다르게 말하면 CPU 같은 자원을 어떤 프로세스나 스레드에게 어느 순서와 시간만큼 할당할지 결정하는 과정이다(구글에 OS 스케줄링 검색하여 나온 AI 답변의 첫줄).
% 이 스케줄링을 Priority를 통해 매트랩이 제일 첫번째가 되게 할 수 있다. 
% 이렇게 했을 때 장점은 프레임 타이밍을 혹시나, 정말 혹시나 우연치않게 갑자기 메신저 알림이 오는 등의 이유로 밀릴 수 있는 것을 방지할 수 있다. 
% 하지만 제일 베스트는 실험할 때는 다른 프로그램 다 종료하고 실험에 관련된 것만 키는 것이 좋을 것 같다. 
% 사용하는 방법 중 하나는 AI 답변으로, RT가 중요한 실험(미세한 RT를 신경써야하는 케이스)에서 자극 제시 블록 전 매트랩의 우선순위를 높이고, 그 블록이 끝나면 다시 내리는 방식을 제시했다. 
% 각자 자신의 needs에 맞게 파일럿을 통해 타이밍이 밀리거나 이상하다면 고려해볼 수 있는 옵션 같다.  
