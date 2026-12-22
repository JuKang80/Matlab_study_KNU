% 13주차 Stepping feet 착시 - 상세 학습 주석본 (Intel Mac / Windows 겸용)
% - 실행 코드는 week13_stepping_feet_ptb_style.m과 1:1 완전히 동일합니다.
% - 12주차(12th week/week_12_jukang.m)의 sind + MakeTexture/DrawTexture 격자 방식을
%   흑백 사각파(square-wave) 배경으로 재활용하고, 발 이동과 타이밍은 PTB-3 내장 헬퍼로 구성했습니다.
% - 참고 공식 PsychDemos:
%   edit DriftDemo2 (MakeTexture + VBL 기반 Flip 루프)
%   PsychDemos/PsychTutorials/DriftingMaskedGratingTutorial.m (OffsetRect)
%   PsychDemos/ProceduralGarboriumDemo.m (CenterRectOnPointd)

%% 0. 작업 공간 초기화 및 OS별 PTB-3 환경 설정
clear; clc; close all; sca;

if ismac
    % Intel Mac 로컬 테스트 시 VBL 동기화 오류·OpenGL 호환성 문제를 피하기 위한 4종 기본 설정
    Screen('Preference', 'SkipSyncTests', 2);
    Screen('Preference', 'TextRenderer', 0);
    Screen('Preference', 'VisualDebugLevel', 1);
    Screen('Preference', 'ConserveVRAM', 64);
    openWindowRect = [0, 0, 1280, 800]; % Mac에서는 작업 화면을 가리지 않도록 창 모드 사용
else
    % Windows 실험실/제출 환경에서는 최소 동기화 생략 + 전체 화면([]) 사용
    Screen('Preference', 'SkipSyncTests', 1);
    openWindowRect = [];
end
% PsychDefaultSetup(1): OS 간 키 이름(KbName('ESCAPE') 등)만 통일하고 색상은 익숙한 0~255 체계 유지
PsychDefaultSetup(1);

try
    %% 1. 화면 창 열기 및 키보드(ESC) 설정
    screenNumber = max(Screen('Screens'));          % 듀얼 모니터일 때 외부(피험자용) 화면 우선 선택
    white = WhiteIndex(screenNumber);               % 현재 화면의 최대 밝기 인덱스 (8비트 기준 255)
    black = BlackIndex(screenNumber);               % 현재 화면의 최소 밝기 인덱스 (보통 0)
    gray = white / 2;                               % 창 초기 배경용 중간 회색 (약 127.5)
    [window, windowRect] = Screen('OpenWindow', screenNumber, gray, openWindowRect);
    HideCursor;                                     % 자극 제시 중 마우스 커서 숨김

    [screenWidth, ~] = Screen('WindowSize', window); % windowRect(3) 인덱싱 대신 PTB 내장 함수로 창 가로 폭(px) 조회
    [~, centerY] = RectCenter(windowRect);          % 두 발을 위·아래 대칭 배치하기 위한 화면 세로 중심 y(px)
    escKey = KbName('ESCAPE');                      % 중단용 ESC 키 코드 조회
    KbReleaseWait;                                  % 실행 직전 이미 눌려 있던 키가 떼어질 때까지 대기
    RestrictKeysForKbCheck(escKey);                 % ESC 키만 감지하도록 제한 (오입력 방지)

    %% 2. 자극 파라미터 설정 (단위: px, px/s, RGB 0~255)
    barWidth = 10;                                  % 세로 줄무늬 막대 1칸의 가로 폭(px)
    feetWidth = 60;                                 % 발 가로 폭(px): 막대 폭의 짝수 배(6칸)여야 번갈아 내딛는 착시 발생 (홀수 배면 벌레처럼 보임)
    feetHeight = 24;                                % 발 세로 높이(px)
    speed = 30;                                     % 초당 이동 속도(px/s): 착시가 잘 보이는 느린 속도
    blue = [0, 0, 166];                             % 위쪽 어두운 발 RGB (검은 막대 위에서 대비가 낮아져 멈춘 듯 보임)
    yellow = [255, 255, 0];                         % 아래쪽 밝은 발 RGB (흰 막대 위에서 대비가 낮아져 어두운 발과 반대 위상으로 멈춘 듯 보임)

    %% 3. 배경 흑백 세로 줄무늬 생성 (12주차 week_12_jukang.m 격자 방식 재활용)
    % 12주차에서는 pixelsPerPeriod 주기의 sind(360 * x / pixelsPerPeriod)로 부드러운 사인파 격자를 만들었습니다.
    % 여기서는 검은 막대 1칸 + 흰 막대 1칸(= 2 * barWidth)을 1주기로 두고, 사인파의 부호만으로 흑/백을 갈라
    % 날카로운 사각파(square-wave) 세로 줄무늬 텍스처를 한 번만 만들어 GPU에 올립니다.
    pixelsPerPeriod = 2 * barWidth;                 % 1주기 = 검은 막대(10px) + 흰 막대(10px) = 20px
    x = (0 : screenWidth - 1) + 0.5;                % 각 픽셀의 중심 좌표(+0.5): 정확히 0도·180도에 걸려 막대 폭이 11px/9px로 어긋나는 현상 방지
    gratingMatrix = sind(360 * x / pixelsPerPeriod); % 12주차와 동일한 수식: 첫 10px은 양수(+), 다음 10px은 음수(-) 반복
    gratingImg = white * (gratingMatrix < 0) + black * (gratingMatrix >= 0); % 양수 구간은 검정, 음수 구간은 흰색으로 이진화 (1 x screenWidth 행렬)
    gratingTexture = Screen('MakeTexture', window, gratingImg); % 1행짜리 격자 행렬을 GPU 텍스처로 등록 (메모리 절약 + 고속 출력)

    %% 4. 두 발의 기준 사각형 및 색상 행렬 준비 (PTB-3 Rect 헬퍼 + 배치 FillRect)
    % 매 프레임 [feetX, topY, feetX+feetWidth, topY+feetHeight]를 수동 계산하는 대신,
    % 시작 위치(x = 0)의 기준 사각형을 한 번 잡아 두고 루프에서는 OffsetRect로 x만큼만 평행이동합니다.
    baseFoot = SetRect(0, 0, feetWidth, feetHeight); % 원점 기준 발 크기 사각형 [0, 0, 60, 24]
    footOffsetY = 80 - feetHeight / 2;              % 화면 중심(centerY)에서 각 발의 세로 중심까지 띄울 거리(68px → 바깥쪽 끝이 ±80px 대칭)
    topFoot = CenterRectOnPointd(baseFoot, feetWidth / 2, centerY - footOffsetY);    % 위쪽 파란 발 초기 위치 (왼쪽 끝 x = 0)
    bottomFoot = CenterRectOnPointd(baseFoot, feetWidth / 2, centerY + footOffsetY); % 아래쪽 노란 발 초기 위치 (왼쪽 끝 x = 0)
    footColors = [blue; yellow]';                   % 3x2 색상 행렬: Screen('FillRect') 배치 호출 규칙(열마다 [R; G; B] 1개)

    %% 5. VBL 기준 애니메이션 루프 (ESC 즉시 종료 / 임시 1회 왕복 자동 종료)
    feetX = 0;                                      % 두 발이 항상 공유하는 수평 이동량(px): 물리적으로는 완전히 동시에 움직임
    moveDirection = 1;                              % 이동 방향 부호 (+1: 오른쪽 이동, -1: 왼쪽 복귀)
    vbl = Screen('Flip', window);                   % 루프 진입 직전 화면 수직동기화(VBL) 시각을 기준점으로 기록

    while true
        % 1행짜리 격자 텍스처를 windowRect 전체 높이로 늘려 1회 호출로 배경 그리기
        % (5번째 인자 0 = 0도 수직, 6번째 인자 0 = filterMode 0 최근접 보간으로 흑백 경계를 번짐 없이 선명하게 유지)
        Screen('DrawTexture', window, gratingTexture, [], windowRect, 0, 0);

        % 두 발의 기준 사각형을 동일하게 feetX만큼 오른쪽으로 밀고, 전치(')해 4x2 행렬([L; T; R; B] x 2열) 생성
        footRects = [OffsetRect(topFoot, feetX, 0); OffsetRect(bottomFoot, feetX, 0)]';
        Screen('FillRect', window, footColors, footRects); % 파란 발과 노란 발을 1회 GPU 호출로 동시 렌더링

        % Flip이 반환하는 실제 화면 갱신 시각(nextVbl)으로 이전 프레임과의 경과 시간(dt) 계산
        % -> 모니터 주사율(60Hz/120Hz 등)이 달라도 speed(px/s) * dt 덕분에 물리적 이동 속도가 일정하게 유지됨
        nextVbl = Screen('Flip', window);
        dt = nextVbl - vbl;
        vbl = nextVbl;

        % 위치 갱신 및 좌우 화면 경계 반전 판정
        feetX = feetX + moveDirection * speed * dt;
        if feetX <= 0
            % 오른쪽 벽에 닿아 왼쪽(-1)으로 돌아온 상태에서 시작점(x <= 0)에 다시 닿으면 1회 왕복 완료
            if moveDirection == -1, break; end % TEMP DEBUG: 1회 왕복 후 자동 종료
            moveDirection = 1;                      % 왼쪽 벽에서 오른쪽(+1)으로 방향 전환
        elseif feetX + feetWidth >= screenWidth
            moveDirection = -1;                     % 발 오른쪽 끝이 화면 폭에 닿으면 왼쪽(-1)으로 방향 전환
        end

        % ESC 입력 감지 시 즉시 루프 탈출
        [~, ~, keyCode] = KbCheck;
        if keyCode(escKey)
            break;
        end
    end

    %% 6. 정상 종료 및 오류 시 안전 복구
    RestrictKeysForKbCheck([]); ShowCursor; sca;    % 키 입력 제한 해제, 커서 복구, PTB 창·텍스처 일괄 정리
catch info
    RestrictKeysForKbCheck([]); ShowCursor; sca;    % 실행 중 예외가 발생해도 창·키보드 잠금이 남지 않도록 복구
    rethrow(info);                                  % 디버깅을 위해 원래 오류 메시지 출력
end
