% 13주차 PTB-3 관용 참고본 - Stepping feet 착시 (Intel Mac / Windows 겸용)
% 참고 공식 PsychDemos: edit DriftDemo2 (VBL Flip 루프), PsychDemos/PsychTutorials/DriftingMaskedGratingTutorial.m (OffsetRect), PsychDemos/ProceduralGarboriumDemo.m (CenterRectOnPointd)

clear; clc; close all; sca;

if ismac
    Screen('Preference', 'SkipSyncTests', 2);       % Intel Mac 동기화 검사 생략
    Screen('Preference', 'TextRenderer', 0);
    Screen('Preference', 'VisualDebugLevel', 1);
    Screen('Preference', 'ConserveVRAM', 64);
    openWindowRect = [0, 0, 1280, 800];             % Mac 테스트용 창 크기
else
    Screen('Preference', 'SkipSyncTests', 1);       % Windows 최소 동기화 생략
    openWindowRect = [];                            % Windows 전체 화면
end
PsychDefaultSetup(1);                               % 키 이름 통일(색상은 0~255 유지)

try
    screenNumber = max(Screen('Screens'));          % 외부 모니터 우선 선택
    white = WhiteIndex(screenNumber);
    black = BlackIndex(screenNumber);
    [window, windowRect] = Screen('OpenWindow', screenNumber, white, openWindowRect); % 흰 배경 창 (Flip마다 흰 바탕 유지)
    HideCursor;

    [screenWidth, screenHeight] = Screen('WindowSize', window); % 창 가로·세로 크기(px)
    [~, centerY] = RectCenter(windowRect);          % 화면 세로 중심 y 좌표
    escKey = KbName('ESCAPE');                      % ESC 키 코드
    KbReleaseWait;
    RestrictKeysForKbCheck(escKey);                 % ESC 키만 감지하도록 제한

    barWidth = 10;                                  % 세로 막대 폭(px)
    feetWidth = 60;                                 % 발 가로 폭(px, 막대 폭의 짝수 배)
    feetHeight = 24;                                % 발 세로 높이(px)
    speed = 30;                                     % 이동 속도(px/s)
    blue = [0, 0, 166];                             % 위쪽 어두운 발 색(RGB)
    yellow = [255, 255, 0];                         % 아래쪽 밝은 발 색(RGB)

    barX = 0 : 2 * barWidth : screenWidth - 1;      % 검은 막대 왼쪽 x 좌표들 (흰 막대 1칸씩 건너뜀)
    barRects = [barX; zeros(size(barX)); barX + barWidth; repmat(screenHeight, size(barX))]; % 4xN 행렬 [L; T; R; B] (열 하나 = 검은 막대 하나)

    baseFoot = SetRect(0, 0, feetWidth, feetHeight); % 원점 기준 발 크기 사각형 [0, 0, w, h]
    footOffsetY = 80 - feetHeight / 2;              % 화면 중심에서 각 발 중심까지의 세로 거리
    topFoot = CenterRectOnPointd(baseFoot, feetWidth / 2, centerY - footOffsetY);    % 위쪽 발 초기 사각형 (x=0 시작)
    bottomFoot = CenterRectOnPointd(baseFoot, feetWidth / 2, centerY + footOffsetY); % 아래쪽 발 초기 사각형 (x=0 시작)
    footColors = [blue; yellow]';                   % 3x2 색상 행렬 (1열 파랑, 2열 노랑)

    feetX = 0;                                      % 두 발의 공통 이동 거리 x(px)
    moveDirection = 1;                              % 이동 방향 (+1 오른쪽, -1 왼쪽)
    vbl = Screen('Flip', window);                   % 루프 시작 전 첫 VBL 시각 기록

    while true
        Screen('FillRect', window, black, barRects); % 검은 막대 전체를 1회 호출로 그리기
        footRects = [OffsetRect(topFoot, feetX, 0); OffsetRect(bottomFoot, feetX, 0)]'; % 두 발을 feetX만큼 이동해 4x2 행렬로 합침
        Screen('FillRect', window, footColors, footRects); % 파랑·노랑 두 발을 1회 호출로 그리기

        nextVbl = Screen('Flip', window);           % 화면 갱신 후 새 VBL 시각 받기
        dt = nextVbl - vbl;                         % 이전 프레임과의 경과 시간(초)
        vbl = nextVbl;                              % 다음 프레임 계산용 VBL 갱신

        feetX = feetX + moveDirection * speed * dt; % 방향·속도·dt만큼 이동
        if feetX <= 0                               % 왼쪽 벽 도달 시
            if moveDirection == -1, break; end % TEMP DEBUG: 1회 왕복 후 자동 종료
            moveDirection = 1;                      % 오른쪽(+1)으로 방향 반전
        elseif feetX + feetWidth >= screenWidth     % 오른쪽 벽 도달 시
            moveDirection = -1;                     % 왼쪽(-1)으로 방향 반전
        end

        [~, ~, keyCode] = KbCheck;                  % 현재 눌린 키 확인
        if keyCode(escKey)                          % ESC 누르면 즉시 종료
            break;
        end
    end

    RestrictKeysForKbCheck([]); ShowCursor; sca;    % 키 제한·커서·창 정상 복구
catch info
    RestrictKeysForKbCheck([]); ShowCursor; sca;    % 오류 시에도 안전 복구
    rethrow(info);
end
