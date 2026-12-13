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


    % =========================================================================
    % [12주차 구현 가이드 — 5단계 순서대로 직접 채워 보기]
    %   * 각 단계 아래에 본인 코드를 채워 넣으세요. (현재는 안내 주석만 들어 있습니다)
    %   * 데모 줄번호는 한글 주석판(ptb3-demos-ko/PsychDemos/) 기준입니다.
    % =========================================================================

    % -------------------------------------------------------------------------
    % 1. 도화지 좌표판 만들기
    % -------------------------------------------------------------------------
    % [어디서 뭘 가져올지]
    %   - GratingDemo.m (L49-51: 도화지 크기·좌표 목록, L96: meshgrid 2D 좌표판)
    gridSize = 400; 
    halSizeofGrid = gridSize / 2;
    widthArray = (-halSizeofGrid) : halSizeofGrid; % meshgrid를 만들때 사용하는 좌표 배열 
    % 이 배열 이해안감. 감자봇아 이거 보면 좀 디테일한 설명해주셈. -붙이는것도 모르겠고 :을 하면 왜 배열이 되는지도 모르겠음. 
    [x y] = meshgrid(widthArray, widthArray); % 401X401 좌표판
    %   - 본인 코드 11th week/jukang_11.m (L90: meshgrid로 2D 표 만든 방식)
    %   - 무시할 것: GratingDemo.m L42-46(가우시안용 변수), DriftDemo2.m L142(세로 1줄짜리 움직이는 방식)
    %
    % [각 변수 의미 & 쉽게 바꿔도 되는 이름]
    %   - widthOfGrid (-> gridSize): 정사각형 도화지 한 변 길이(픽셀, 예: 400)
    %   - halfWidthOfGrid (-> halfSize 또는 radius): 중심에서 끝까지 절반 길이(= gridSize / 2, 예: 200)
    %   - widthArray (-> coords): -halfSize : halfSize 로 만든 1줄 눈금표(-200 ~ +200, 총 401칸)
    %   - x, y: meshgrid가 만든 2차원 가로·세로 좌표판(401x401). 칸 하나가 도화지 픽셀 하나
    %
    % [그래서 이게 의미하는 바]
    %   - 정가운데가 (0, 0)인 모눈종이(도화지)를 만드는 단계입니다.
    %   - 중심을 0으로 두어야 2단계 줄무늬가 대칭으로 나오고, 5단계 원형 거리 계산도 x.^2 + y.^2 만으로 끝납니다.

    % (기존에 써 둔 줄 — 바로 실행해도 오류가 안 나도록 잠시 주석 처리해 두었습니다)
    %   * 오타 주의: widthArrary(r이 3개) -> widthArray 로 고치고,
    %     위에서 widthArray(예: -200:200)를 먼저 만든 뒤 아래 줄 주석을 풀어 쓰세요!
    % [x y] = meshgrid(widthArrary, widthArrary);


    % -------------------------------------------------------------------------
    % 2. 줄무늬 파도 만들기
    % -------------------------------------------------------------------------
    % [어디서 뭘 가져올지]
    %   - GratingDemo.m (L34-36: 줄무늬 간격 -> 1픽셀당 각도, L107: sin 줄무늬 행렬)
    %   - (비교 참고) DriftDemo2.m (L129-132: 주기·각도 계산, L145: cos(fr*x) 부분)
    %   - 무시할 것: GratingDemo.m L30-31, L101-102(파도 자체를 기울이는 tilt/a/b 계산 — 3단계에서
    %     네모 통째로 20도 돌릴 것이므로 여기선 x만 써서 곧은 세로 줄무늬만 만들면 훨씬 간단합니다)
    %   - 무시할 것: GratingDemo.m L115-120(가장자리가 흐린 가우시안 마스크)
    pixelsPerPeriod = 33; % 한 주기(흰줄 + 검은줄)가 차지하는 픽셀 수 
    spatialFrequency = 1 / pixelsPerPeriod; % 1픽셀 당 몇 주기가 들어가는지 
    radiansPerPixel = spatialFrequency * (2 * pi); % 이건 이해 안감. 감자야 이거보면 자세한 해설좀 해주라. 
    
    gratingMatrix = sin(a*x+b*y); % -1에서 1사이 숫자가 반복되는 2차원 행렬
    %
    % [각 변수 의미 & 쉽게 바꿔도 되는 이름]
    %   - pixelsPerPeriod (-> stripeWidth 또는 periodPx): 흰줄 1개 + 검은줄 1개(1주기)의 폭(픽셀, 예: 33~40)
    %   - spatialFrequency (-> freq): 1픽셀당 들어가는 주기 수(= 1 / periodPx)
    %   - radiansPerPixel (-> radPerPx): 1픽셀 옆으로 갈 때 변하는 각도(= freq * 2 * pi, 1주기마다 딱 한 바퀴)
    %   - gratingMatrix (-> wave): -1 ~ +1 사이 숫자가 반복되는 2차원 줄무늬 파도 행렬
    %
    % [그래서 이게 의미하는 바]
    %   - x 좌표를 sin 또는 cos에 넣어 -1(어두움) ~ 0(중간) ~ +1(밝음)로 부드럽게 물결치는 줄무늬
    %     설계도를 만드는 단계입니다. 아직 화면 출력용 0~255 밝기 숫자는 아닙니다.

    grayVal = 128; % 위에서 정의한 gray는 1x3이라 스칼라를 만들었다. 
    absoluteDifferenceBetweenWhiteAndGray = abs(white - gray);
    grayscaleImageMatrix = gray + absoluteDifferenceBetweenWhiteAndGray * imageMatrix; % 감자야 이것도 이해 안간다. 좀 설명해주라. 

    % -------------------------------------------------------------------------
    % 3. 0~255 밝기 변환 & 20도 회전 출력
    % -------------------------------------------------------------------------
    % [어디서 뭘 가져올지]
    %   - 밝기 변환: GratingDemo.m (L88, L125) 또는 DriftDemo2.m (L116, L145)
    %   - 텍스처 등록 & 회전 그리기: DriftDemo2.m (L81: angle, L148: MakeTexture, L209: DrawTexture 6번째 인자 angle)
    %   - 본인 코드 10th week/week10_Jukang.m (L59: MakeTexture, L95: 정중앙 사각형, L106: DrawTexture)
    %   - 무시할 것: GratingDemo.m L134(PutImage는 회전 불가), DriftDemo2.m L172-224(움직이는 while 루프·프레임 계산)
    
    %
    % [각 변수 의미 & 쉽게 바꿔도 되는 이름]
    %   - grayVal = 128 (숫자 1개! 중요): 위 L22의 gray = [128 128 128]은 1x3 RGB 묶음이라
    %     401x401 2차원 행렬(wave)에 더하면 크기가 안 맞아 오류가 납니다. 2차원 밝기 행렬 계산에는
    %     반드시 숫자 1개인 스칼라 grayVal = 128(또는 gray(1))을 따로 써야 합니다.
    %   - absoluteDifferenceBetweenWhiteAndGray / inc (-> amp): 회색(128)에서 흰색/검정까지 밝기 폭(숫자 1개, 예: 127)
    %   - grayscaleImageMatrix (-> squareImg): grayVal + amp * wave 로 바꾼 0~255 밝기 2차원 행렬
    %   - gratingtex (-> squareTex): Screen('MakeTexture', window, squareImg) 로 GPU에 올린 텍스처 번호
    %   - dstRect (-> stimRect): CenterRectOnPoint([0 0 gridSize gridSize], centerX, centerY) 로 잡은 정중앙 위치
    %   - angle (-> tiltAngle): 회전 각도(도, 예: 20). DrawTexture 4번째 인자는 [](전체)로 비우고 6번째에 angle 입력
    %
    % [그래서 이게 의미하는 바]
    %   - -1~+1 파도를 실제 흑백 밝기(1~255, 중심 128 회색)로 바꾼 뒤, 텍스처로 올려 20도 기울여
    %     화면 정중앙에 1번 사각형 격자를 띄우는 단계입니다(Flip 호출).
    %   - 참고: 위 L43-45의 초기 안내 화면은 1번 자극을 Flip하면 자연스럽게 덮입니다.


    % -------------------------------------------------------------------------
    % 4. SPACE로 다음 / ESC로 종료 전환
    % -------------------------------------------------------------------------
    % [어디서 뭘 가져올지]
    %   - 본인 코드 10th week/week10_Jukang.m (L148-161: waitForSpace — ESC는 error로 즉시 종료, SPACE는 다음 진행)
    %   - 이 파일 아래쪽 '% 키 입력 코드' 블록 (while true + KbCheck + KbReleaseWait 기본 대기 구조)
    %   - 무시할 것: GratingDemo.m L146(KbWait는 아무 키나 통과), DriftDemo2.m L221(단순 KbCheck 중단)
    function pressTime = waitForSpace(spaceKey, escKey)
    RestrictKeysForKbCheck([spaceKey, escKey]);
    while true
        [~, pressTime, keyCode] = KbCheck;
        if keyCode(escKey)
            error('사용자에 의해 중단되었습니다.');
        end
        if keyCode(spaceKey)
            KbReleaseWait;
            break;
        end
    end
    RestrictKeysForKbCheck([]);
    end
    %
    % [각 변수 의미 & 쉽게 바꿔도 되는 이름]
    %   - spaceKey, escKey: 위 L39-40에 이미 만들어 둔 SPACE·ESC 키 번호
    %   - keyCode: KbCheck가 돌려주는 눌린 키 표시 벡터(눌린 키 자리만 1)
    %   - RestrictKeysForKbCheck([spaceKey, escKey]): SPACE와 ESC만 받도록 제한(종료 시 []로 해제)
    %   - KbReleaseWait: SPACE를 누른 뒤 손을 뗄 때까지 대기(빼먹으면 2번 화면까지 한 번에 넘어가 종료됨)
    %
    % [그래서 이게 의미하는 바]
    %   - 1번 사각형 격자를 띄운 상태에서 기다리다가, SPACE를 누르면 2번 원형 격자로 넘어가고
    %     ESC를 누르면 error('...')로 아래 catch 블록으로 빠져나가 안전하게 화면을 닫는 전환 관문입니다.


    % -------------------------------------------------------------------------
    % 5. 원형 격자 만들기
    % -------------------------------------------------------------------------
    % [어디서 뭘 가져올지]
    %   - 본인 코드 11th week/jukang_11.m (L101: 거리 제곱 원 판별식, L131: 조건에 맞는 칸만 색 덮어쓰기)
    %   - 3단계의 사각형 밝기 행렬(squareImg)과 MakeTexture -> DrawTexture(..., [], stimRect, angle) -> Flip 그대로 재사용
    %   - 무시할 것: GratingDemo.m L115-120, DriftDemo2.m L154-157(가장자리가 흐린 가우시안 원 — 과제는 뚜렷한 원!)
    %
    % [각 변수 의미 & 쉽게 바꿔도 되는 이름]
    %   - circleImg: 3단계에서 만든 squareImg를 그대로 복사한 새 2차원 밝기 행렬(원본 사각형 보존용)
    %   - outsideCircle (-> outMask): x.^2 + y.^2 > halfSize^2 로 만든 원 바깥 표시판(바깥=1, 안쪽=0).
    %     11주차와 달리 x, y 중심이 이미 (0, 0)이라 centerX/centerY를 뺄 필요가 없고, .^ 로 칸마다 제곱
    %   - grayVal = 128 (숫자 1개!): 원 바깥을 덮을 때도 1x3 gray 대신 숫자 1개인 grayVal을 대입
    %   - circleTex: 원 바깥을 회색으로 덮은 circleImg를 MakeTexture로 등록한 2번 자극 텍스처 번호
    %
    % [그래서 이게 의미하는 바]
    %   - 사각형 격자에서 원 바깥 픽셀만 배경과 똑같은 회색(128)으로 덮어 버리면, 20도 회전해도
    %     네모 모서리가 안 보이고 경계가 또렷한 동그란 격자만 남습니다.
    %   - 2번 원형 격자를 DrawTexture + Flip으로 띄워 두면, 아래쪽 기존 '% 키 입력 코드' 블록이
    %     최종 SPACE/ESC 종료 대기를 그대로 처리해 줍니다.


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