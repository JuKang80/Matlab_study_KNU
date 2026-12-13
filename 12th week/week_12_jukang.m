% 1. 사각형 격자 자극을 구현해보세요.

% 2. 원형 격자 자극을 구현해보세요

% 기본설정 1
clear;                                                      % 작업 공간의 기존 변수 모두 삭제
clc;                                                        % 명령 창 출력 내용 지우기
close all;                                                  % 열려 있는 MATLAB 그래프 창 모두 닫기
sca;                                                        % 열려 있는 Psychtoolbox 화면 모두 닫기

rng('shuffle');                                             % 실행할 때마다 난수 시드를 현재 시각으로 초기화
Screen('Preference', 'SkipSyncTests', 1);                   % 화면 동기화 검사 건너뛰기(호환성용)
PsychDefaultSetup(1);                                       % Psychtoolbox 기본 설정 초기화(키 이름 통일 등)

try
    % 기본 설정 2
    screens = Screen('Screens');                            % 연결된 모니터 번호 목록 가져오기
    screenNumber = max(screens);                            % 가장 큰 번호의 모니터(보통 외부/보조 화면) 선택
    % 색에 대한 처리는, 색 지각이나 휘도 관련 통제 요소가 필요한 것이 아니라면 RGB값으로 관리하는게 직관적이라 판단했다.
    white = [255 255 255];                                  % 흰색 RGB 값
    black = [0 0 0];                                        % 검은색 RGB 값
    gray = [128 128 128];                                   % 배경용 중간 회색 RGB 값
    % 인덱스 방식을 사용하면 색상 테이블에서 값을 가져오는데 그게 우리가 아는 RGB값이 아닐 가능성이 있다.
    % 잘 없을 것 같긴 하지만, 일단 연습 및 휘도/색 관련 통제가 엄격하지 않아도 되면 RGB number 방식이 나은것 같다.

    % 기본 설정 3
    [window, windowRect] = Screen('OpenWindow', screenNumber, gray); % 회색 배경의 실험 창 열기 및 창 좌표 받기
    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA'); % 투명도(알파) 합성 방식 활성화
    Screen('TextSize', window, 24);                         % 화면에 출력할 글자 크기 설정
    HideCursor;                                             % 실험 중 마우스 커서 숨기기
    Priority(MaxPriority(window));                          % 타이밍 정확도를 위해 프로그램 실행 우선순위 최대화

    % 가로, 세로, 중심 정보
    screenWidth = windowRect(3);                            % 열린 창의 가로 길이(픽셀)
    screenHeight = windowRect(4);                           % 열린 창의 세로 길이(픽셀)
    [centerX, centerY] = RectCenter(windowRect);            % 열린 창의 정중앙 (x, y) 좌표 계산

    % 키 맵핑
    spaceKey = KbName('space');                             % SPACE 키의 키 코드 번호 가져오기
    escKey = KbName('ESCAPE');                              % ESC 키의 키 코드 번호 가져오기
    KbReleaseWait;                                          % 시작 전 눌려 있는 키가 모두 떼어질 때까지 대기

    Screen('FillRect', window, gray);                       % 화면 전체를 회색 배경으로 채우기
    DrawFormattedText(window, 'Press SPACE or ESC to exit', 'center', 'center', white); % 화면 중앙에 초기 안내 문구 그리기
    Screen('Flip', window);                                 % 그린 내용을 실제 모니터 화면에 표시


    % =========================================================================
    % [12주차 격자 자극 구현 — 1·2·4단계 작성 완료, 3·5단계 직접 채워 넣기]
    %   * 데모 줄번호는 한글 주석판(ptb3-demos-ko/PsychDemos/) 기준입니다.
    % =========================================================================

    % -------------------------------------------------------------------------
    % 1. 도화지 좌표판 만들기
    % -------------------------------------------------------------------------
    gridSize = 400;                                         % 정사각형 격자 도화지 한 변의 길이(픽셀)
    halfSizeOfGrid = gridSize / 2;                          % 중심(0)을 기준으로 좌우·상하로 뻗어 나갈 절반 길이(200픽셀)
    widthArray = (-halfSizeOfGrid) : halfSizeOfGrid;        % 콜론(:)으로 -200~+200까지 1씩 커지는 1줄 눈금 생성(양끝을 -/+로 두어 0이 정가운데에 옴, 총 401칸)
    [x, y] = meshgrid(widthArray, widthArray);              % 1줄 눈금을 가로(x)·세로(y) 401x401 2차원 좌표판으로 확장(정가운데가 (0, 0)이 되어 대칭·원 계산이 쉬워짐)


    % -------------------------------------------------------------------------
    % 2. 줄무늬 파도 만들기 및 0~255 밝기 변환
    % -------------------------------------------------------------------------
    pixelsPerPeriod = 33;                                   % 흰줄+검은줄 1주기(파도 1회 반복)가 차지하는 폭(33픽셀)
    spatialFrequency = 1 / pixelsPerPeriod;                 % 1픽셀 옆으로 갈 때 파도가 진행되는 주기 비율(1/33주기)
    radiansPerPixel = spatialFrequency * (2 * pi);          % 1픽셀당 sin 각도 변화량(sin은 2*pi 라디안마다 한 바퀴 반복되므로 주기 비율에 2*pi를 곱함)
    gratingMatrix = sin(radiansPerPixel * x);               % 가로 좌표 x에 픽셀당 각도를 곱해 sin에 넣어 -1~+1로 반복되는 세로 줄무늬 생성
    % (팁) 위 3줄(spatialFrequency~gratingMatrix)은 원하면 sin(2 * pi * x / pixelsPerPeriod) 한 줄로 줄여 쓸 수도 있음
    grayVal = 128;                                          % 2차원 행렬 계산용 회색 숫자 1개(1x3 RGB인 gray는 401x401 행렬과 크기가 안 맞아 스칼라로 따로 지정)
    grayscaleImageMatrix = grayVal + 127 * gratingMatrix;   % -1~+1 파도에 127을 곱해 -127~+127로 키우고 128을 더해 1~255 밝기 범위로 맞춤(128을 곱하면 최댓값이 256으로 초과됨)


    % -------------------------------------------------------------------------
    % 3. 1번 사각형 격자 20도 회전 출력 (직접 채워 넣기)
    % -------------------------------------------------------------------------
    % [참고 위치]
    %   - DriftDemo2.m (L81: angle, L148: MakeTexture, L209: DrawTexture 6번째 인자 angle)
    %   - 본인 코드 10th week/week10_Jukang.m (L59: MakeTexture, L95: 정중앙 사각형, L106: DrawTexture)
    %   - 무시할 것: GratingDemo.m L134(PutImage는 회전 불가), DriftDemo2.m L172-224(움직이는 루프)
    %
    % [채워 넣을 순서]
    %   1) MakeTexture: grayscaleImageMatrix를 Screen('MakeTexture', window, ...)로 텍스처에 등록
    %   2) CenterRectOnPoint: [0 0 gridSize gridSize]를 centerX, centerY 기준 정중앙 사각형 좌표로 계산
    %   3) DrawTexture: 4번째 인자는 [](전체), 5번째에 위치 사각형, 6번째에 회전 각도 20 입력
    %   4) Flip: Screen('Flip', window)로 1번 사각형 격자를 화면에 출력 (앞선 안내 화면을 덮음)


    % -------------------------------------------------------------------------
    % 4. SPACE로 다음 / ESC로 종료 전환
    % -------------------------------------------------------------------------
    RestrictKeysForKbCheck([spaceKey, escKey]);             % 다른 키 오입력을 막기 위해 SPACE와 ESC 키만 감지하도록 제한
    while true                                              % SPACE 또는 ESC가 눌릴 때까지 1번 사각형 격자를 유지하며 대기
        [~, ~, keyCode] = KbCheck;                          % 현재 키보드 상태를 읽어 눌린 키 자리가 1인 keyCode만 받음(안 쓰는 앞 2개 값은 ~로 무시)
        if keyCode(escKey)                                  % ESC 키가 눌렸는지 확인
            error('사용자에 의해 중단되었습니다.');           % 즉시 catch 블록으로 빠져나가 창과 키 잠금을 안전하게 해제하고 종료
        end
        if keyCode(spaceKey)                                % SPACE 키가 눌렸는지 확인
            KbReleaseWait;                                  % SPACE에서 손을 뗄 때까지 기다려 2번 화면까지 한 번에 넘어가는 중복 입력 방지
            break;                                          % 대기 루프를 빠져나가 5단계 원형 격자 출력으로 진행
        end
    end
    RestrictKeysForKbCheck([]);                             % 대기 종료 후 키 제한을 해제해 이후 키 입력이 정상 동작하도록 복구


    % -------------------------------------------------------------------------
    % 5. 2번 원형 격자 만들기 및 출력 (직접 채워 넣기)
    % -------------------------------------------------------------------------
    % [참고 위치]
    %   - 본인 코드 11th week/jukang_11.m (L101: 거리 제곱 원 판별식, L131: 조건에 맞는 칸만 색 덮어쓰기)
    %   - 3단계의 MakeTexture -> DrawTexture(..., [], 위치변수, 20) -> Flip 구조 그대로 재사용
    %   - 무시할 것: GratingDemo.m L115-120, DriftDemo2.m L154-157(흐린 가우시안 원 — 과제는 경계가 뚜렷한 원)
    %
    % [채워 넣을 순서]
    %   1) 행렬 복사: grayscaleImageMatrix를 새 변수(예: circleImg)에 복사해 원본 사각형 보존
    %   2) 원 바깥 마스크: x.^2 + y.^2 > halfSizeOfGrid^2 로 반지름 바깥 픽셀 찾기 (중심이 이미 0이라 뺄셈 불필요)
    %   3) 배경색 덮기: 원 바깥 칸에만 스칼라 회색값 grayVal 대입 (1x3 벡터인 gray 대신 숫자 1개 사용)
    %   4) 텍스처 출력: MakeTexture -> DrawTexture(..., [], 위치변수, 20) -> Flip으로 2번 원형 격자 표시
    %      (출력 후 아래쪽 키 입력 블록이 최종 SPACE/ESC 종료 대기를 처리함)


    % 키 입력 코드
    RestrictKeysForKbCheck([spaceKey, escKey]);             % 최종 종료 대기용으로 SPACE와 ESC 키만 허용
    while true                                              % SPACE 또는 ESC 키가 눌릴 때까지 대기
        [~, ~, keyCode] = KbCheck;                          % 눌린 키 위치가 1로 표시되는 논리 벡터 확인
        if keyCode(spaceKey) || keyCode(escKey)             % SPACE 또는 ESC 키가 눌렸는지 확인
            KbReleaseWait;                                  % 키에서 손을 뗄 때까지 대기
            break;                                          % 종료 대기 루프 탈출
        end
    end

    RestrictKeysForKbCheck([]);                             % 키 입력 제한 해제
    Priority(0);                                            % 프로그램 실행 우선순위를 기본값으로 복구
    fclose('all');                                          % 열려 있는 모든 파일 닫기
    sca;                                                    % Psychtoolbox 실험 창 닫기
    ShowCursor;                                             % 숨겼던 마우스 커서 다시 표시
catch info
    RestrictKeysForKbCheck([]);                             % 오류/중단 시 키 입력 제한 해제
    Priority(0);                                            % 오류/중단 시 실행 우선순위 기본값 복구
    fclose('all');                                          % 오류/중단 시 열린 파일 모두 닫기
    sca;                                                    % 오류/중단 시 실험 창 안전하게 닫기
    ShowCursor;                                             % 오류/중단 시 마우스 커서 다시 표시
    rethrow(info);                                          % 발생한 오류 정보를 명령 창에 다시 출력
end
