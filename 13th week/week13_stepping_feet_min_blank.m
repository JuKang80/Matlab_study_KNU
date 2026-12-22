% 13주차 최소 구현 연습본 (빈칸 채우기) - 원본: week13_stepping_feet_min.m
% 규칙: __ 는 변수명, ___ 는 값·수식·함수 인자 (참고: 7th week/Week_7th.m)

clear; clc; close all; sca;

% OS별 최소 환경 설정 (Intel Mac 창 모드 / Windows 전체 화면)
if ismac
    Screen('Preference', 'SkipSyncTests', 2);
    Screen('Preference', 'TextRenderer', 0);
    Screen('Preference', 'VisualDebugLevel', 1);
    Screen('Preference', 'ConserveVRAM', 64);
    openWindowRect = [0, 0, 1280, 800];
else
    Screen('Preference', 'SkipSyncTests', 1);
    openWindowRect = [];
end
PsychDefaultSetup(1);

try
    %% 1. 화면 및 키보드 설정
    screenNumber = max(Screen('Screen'));                       % [화면 번호] Screen('Screens') 목록 중 최대 번호
    white = WhiteIndex(screenNumber);                       % [흰색 밝기] 해당 화면의 최대 밝기 인덱스 (WhiteIndex)
    black = BlackIndex(screenNumber);                       % [검은색 밝기] 해당 화면의 최소 밝기 인덱스 (BlackIndex)
    gray = white / 2 ;                       % [배경 회색] 흰색의 절반 밝기
    [window, windowRect] = Screen('OpenWindow', screenNumber, gray, openWindowRect); % [창 핸들, 창 영역] 배경색으로 창 열기
    HideCursor;

    screenWidth = windowRect(3);                       % [화면 가로 폭(px)] 창 영역 벡터의 3번째 값
    screenHeight = windowRect(4);                    % [화면 세로 높이(px)] 창 영역 벡터의 4번째 값
    [~, centerY] = RectCenter(windowRect);             % [화면 세로 중심 y(px)] 창 영역 중심 좌표 함수 (RectCenter)
    escKey = KbName('ESCAPE');               % [종료 키 코드] ESC 키 이름 문자열
    KbReleaseWait;
    RestrictKeysForKbCheck(escKey);    % [허용 키 제한] 종료 키만 감지하도록 등록

    %% 2. 자극 파라미터 설정 (발 폭은 막대 폭의 짝수 배)
    barWidth = 10;                       % [세로 막대 폭(px)] 한 줄무늬의 가로 폭 (작은 양의 정수)
    feetWidth = 60;                       % [발 가로 폭(px)] 막대 폭의 짝수 배 (홀수 배면 벌레처럼 보임)
    feetHeight = 24;                       % [발 세로 높이(px)] 직사각형 발의 두께 (가로보다 작음)
    speed = 30;                       % [이동 속도(px/s)] 초당 이동 거리 (착시가 잘 보이는 느린 속도)
    blue = [0, 0, 166];           % [어두운 발(파랑) 색] RGB 0~255, R·G=0이고 B는 중간 이상
    yellow = [255, 255, 0];           % [밝은 발(노랑) 색] RGB 0~255, R·G 최대이고 B=0
    topY = centerY - 80;                       % [위쪽 발 top y(px)] 세로 중심보다 위로 일정 간격 띄움
    bottomY = centerY + 80 - feetHeight;                      % [아래쪽 발 top y(px)] 세로 중심 아래쪽 대칭 위치 (발 높이 반영)
    feetX = 0;                     % [두 발의 공통 왼쪽 x(px)] 화면 왼쪽 끝에서 시작
    moveDirection = 1;                       % [이동 방향 부호] 오른쪽(+1) / 왼쪽(-1), 초기값은 오른쪽
    lastT = GetSecs;                       % [이전 프레임 시각(초)] PTB 시간 함수(GetSecs)로 초기화

    %% 3. 애니메이션 루프 (ESC로 종료)
    while true
        nowTime = GetSecs;                   % [현재 시각(초)] GetSecs로 현재 프레임 시각 읽기
        dt = nowTime - lastTime; 
        lastTime = nowTime% [경과 시간 dt(초)] 현재 시각과 이전 시각의 차
        feetX = feetX + moveDir * speed * dt;                   % [이전 시각 갱신] 다음 프레임 계산용으로 현재 시각 저장
        if feetX <= 0                      % [왼쪽 벽 조건] 발 왼쪽 끝이 0 이하인지 확인
            moveDirection = 1;               % [방향 전환] 오른쪽(+1)으로 반전
        elseif feetX + feetWidth >= screenWidth                  % [오른쪽 벽 조건] 발 오른쪽 끝이 화면 폭 이상인지 확인
            moveDirection = -1            % [방향 전환] 왼쪽(-1)으로 반전
        end

        % 흑백 세로 줄무늬 그리기
        isBlack = true;                   % [검은 막대 여부] 논리값(true/false) 초기화
        for x = 0 : barWidth : screenWidth    % [막대 왼쪽 x(px)] 0부터 화면 가로 끝까지 막대 폭 간격 반복
            if isBlack                  % [검은 막대 차례인지 확인]
                barColor = black;           % [막대 색] 검은색 지정
            else
                barColor = white;        % [막대 색] 흰색 지정
            end
            Screen('FillRect', window, barColor, [x, 0, x + barWidth, screenHeight]); % [세로 막대] [L, T, R, B] (화면 세로 전체)
            isBlack = ~isBlack;               % [색상 교대 토글] 논리 부정(~)으로 다음 막대 색 전환
        end

        % 두 발 그리기 (항상 같은 x 좌표로 이동)
        Screen('FillRect', window, blue, [feetX, topY, feetX + feetWidth, topY + feetHeight]);
        Screen('FillRect', window, yellow, [feetX, botY, feetX + feetWidth, botY + feetHeight]);
        Screen('Flip', window);

        [~, ~, keycode] = KbCheck;       % [키 상태 배열] 현재 눌린 키 감지
        if keycode(esckey)                     % [ESC 입력 확인] 종료 키가 눌렸는지 검사
            break;
        end
    end

    %% 4. 정상 종료
    RestrictKeysForKbCheck([]); ShowCursor; sca;
catch info
    RestrictKeysForKbCheck([]); ShowCursor; sca;
    rethrow(info);
end
