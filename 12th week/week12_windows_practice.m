% =========================================================================
% 12주차 과제 실습용 - Windows 전용 (격자 자극 빈칸 연습판)
%
% [구성 안내]
%   - Windows 기본 환경 설정, 안내 문구 출력, 키보드 대기(4단계·종료),
%     안전 종료(try/catch) 코드는 미리 채워져 있습니다.
%   - 1단계, 2단계, 3단계 상단, 5단계 상단의 빈칸을 week12_intelmac.m의
%     단계별 흐름과 1:1로 맞춰 직접 채워 보세요.
%   - 빈칸을 채우기 전에도 안내 문구와 키 전환/종료 흐름은 그대로 실행됩니다.
% =========================================================================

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

    % =====================================================================
    % [1단계] 격자 도화지 좌표판 만들기 (직접 작성)
    %   1) gridSize       : 정사각형 격자 도화지 한 변 길이(픽셀, 기본 400)
    %   2) halfSizeOfGrid : 도화지 절반 길이 (5단계 원형 반지름으로도 사용)
    %   3) widthArray     : -halfSizeOfGrid ~ +halfSizeOfGrid 눈금 벡터
    %   4) [x, y]         : meshgrid로 중심이 (0, 0)인 2차원 좌표판 생성
    % =====================================================================




    % =====================================================================
    % [2단계] 사인파 줄무늬 만들기 & 0~255 밝기 변환 (직접 작성)
    %   1) pixelsPerPeriod      : 흰 줄+검은 줄 1주기 폭(픽셀, 기본 33)
    %   2) gratingMatrix        : 가로 좌표 x로 -1 ~ +1 사인파 줄무늬 계산
    %   3) grayVal              : 2차원 행렬 계산용 중간 회색 스칼라(128)
    %   4) grayscaleImageMatrix : 0~255 밝기 행렬로 변환 (grayVal, 대비 127)
    % =====================================================================




    % =====================================================================
    % [3단계] 1번 사각형 격자를 20도 회전해 화면 중앙에 출력하기
    %   [직접 작성]
    %   1) angle      : 시계 방향 회전 각도 설정(기본 20도)
    %   2) gratingtex : Screen('MakeTexture', ...)로 밝기 행렬을 텍스처로 등록
    %   3) dstRect    : CenterRectOnPoint로 [0, 0, gridSize, gridSize] 중앙 배치
    %   4) DrawTexture: gratingtex를 dstRect 위치에 angle만큼 회전해 그리기
    % =====================================================================




    % 하단 안내 문구 출력 및 화면 갱신 (제공 코드)
    DrawFormattedText(window, 'Press SPACE for next stimulus / ESC to exit', 'center', screenHeight * 0.85, white);
    Screen('Flip', window);

    % =====================================================================
    % [4단계] 키보드 대기 (SPACE -> 다음 자극 / ESC -> 중단) (제공 코드)
    % =====================================================================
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

    % =====================================================================
    % [5단계] 2번 원형 격자 만들기 및 20도 회전 출력하기
    %   [직접 작성]
    %   1) circleImg   : 1번 사각형 행렬(grayscaleImageMatrix)을 그대로 복사
    %   2) outsideMask : x.^2 + y.^2 > halfSizeOfGrid^2 로 원 바깥 마스크 생성
    %   3) 마스킹 적용 : circleImg(outsideMask) = grayVal 로 원 바깥을 회색 처리
    %   4) circleTex   : Screen('MakeTexture', ...)로 circleImg를 텍스처로 등록
    %   5) DrawTexture : circleTex를 같은 위치(dstRect)·각도(angle)로 그리기
    % =====================================================================




    % 하단 종료 안내 문구 출력 및 화면 갱신 (제공 코드)
    DrawFormattedText(window, 'Press SPACE or ESC to exit', 'center', screenHeight * 0.85, white);
    Screen('Flip', window);

    % =====================================================================
    % [종료 대기 및 정상 자원 해제] (제공 코드)
    % =====================================================================
    RestrictKeysForKbCheck([spaceKey, escKey]);
    while true
        [~, ~, keyCode] = KbCheck;
        if keyCode(spaceKey) || keyCode(escKey)
            KbReleaseWait;
            break;
        end
    end

    % 정상 종료 및 자원 해제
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
