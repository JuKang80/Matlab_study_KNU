% =========================================================================
% 12주차 과제 스타터 - Cross-OS (Intel Mac / Windows 겸용) (마감: 2026-12-15 화)
% (기반 템플릿: boilerplate/Boilerplate_CrossOS.m)
%
% [과제 요구사항]
%   1. 사각형 격자 자극: 약 20도 기울어진 정사각형 사인파 격자 구현
%   2. 원형 격자 자극: 약 20도 기울어진 원형 사인파 격자(하드 엣지 원형) 구현
%
% [참고 공식 PsychDemos] (MATLAB 명령창에서 열기)
%   - edit DriftDemo2
%   - edit GratingDemo
%   - edit AlphaImageTutorial (알파 마스크 대안 참고 시)
%   - 핵심 3줄: cos로 줄무늬 행렬 생성 -> MakeTexture -> DrawTexture 6번째 인자(angle)로 회전
%
% [1번 -> 2번 원형 자르기 초간단 아이디어]
%   - 원 바깥쪽 픽셀만 gray로 덮어쓰는 1줄 추가:
%     gratingCircle(x.^2 + y.^2 > halfSize^2) = gray;
%   - 이후 1번과 동일하게 DrawTexture(..., angle)로 회전 제시
% =========================================================================

clear;
clc;
close all;
sca;

rng('shuffle');

% OS별 환경 설정 (Intel Mac / Windows / 기타 OS)
if ismac && strcmp(computer('arch'), 'maci64')
    % Intel Mac 설정 (4종 호환 세팅 + 창 모드)
    Screen('Preference', 'SkipSyncTests', 2);
    Screen('Preference', 'TextRenderer', 0);
    Screen('Preference', 'VisualDebugLevel', 1);
    Screen('Preference', 'ConserveVRAM', 64);
    openWindowRect = [0, 0, 1280, 800]; % 창 모드 크기 [좌, 상, 우, 하]
elseif ispc
    % Windows 설정 (전체 화면)
    Screen('Preference', 'SkipSyncTests', 1);
    openWindowRect = [];                % 창 크기 지정 ([] = 전체 화면)
else
    % 기타 OS(Apple Silicon Mac, Linux 등) 설정
    Screen('Preference', 'SkipSyncTests', 1);
    openWindowRect = [];                % 창 크기 지정 ([] = 전체 화면)
end

PsychDefaultSetup(1);

try
    % 화면 및 기본 색상 설정
    screens      = Screen('Screens');         % 연결된 모니터 번호 목록
    screenNumber = max(screens);              % 사용할 모니터 번호 (보통 보조/주 모니터)
    white        = WhiteIndex(screenNumber);  % 흰색 밝기 값 (보통 255)
    black        = BlackIndex(screenNumber);  % 검정 밝기 값 (보통 0)
    gray         = white / 2;                 % 배경용 중간 회색 값 (보통 127.5)

    [window, windowRect] = Screen('OpenWindow', screenNumber, gray, openWindowRect); % window: 열린 창 핸들, windowRect: 창 좌표 [좌, 상, 우, 하]
    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');
    Screen('TextSize', window, 24);
    HideCursor;
    Priority(MaxPriority(window));

    screenWidth  = windowRect(3);             % 창 가로 폭 (px)
    screenHeight = windowRect(4);             % 창 세로 높이 (px)
    [centerX, centerY] = RectCenter(windowRect); % 화면 정중앙의 X, Y 좌표 (px)

    % 키보드 설정
    spaceKey = KbName('space');               % SPACE 키 번호
    escKey   = KbName('ESCAPE');              % ESC 키 번호
    KbReleaseWait;

    % ---------------------------------------------------------------------
    % TODO: 12주차 격자 자극 구현 (week12_self_implementation_guide.md 참고)
    % ---------------------------------------------------------------------
    Screen('FillRect', window, gray);
    DrawFormattedText(window, 'Week 12 Starter (Cross-OS) | Press SPACE or ESC to exit', 'center', 'center', white);
    Screen('Flip', window);

    % SPACE 또는 ESC 키로 종료 대기
    RestrictKeysForKbCheck([spaceKey, escKey]);
    while true
        [~, ~, keyCode] = KbCheck;            % keyCode: 눌린 키 위치가 1로 표시되는 논리 벡터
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
