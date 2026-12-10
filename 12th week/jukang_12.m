clear;
clc;
close all;
sca;

rng('shuffle');

% OS별 환경 설정 (Intel Mac / Windows / 기타 OS)
if ismac && strcmp(computer('arch'), 'maci64')
    % Intel Mac 설정
    Screen('Preference', 'SkipSyncTests', 2);
    Screen('Preference', 'TextRenderer', 0);
    Screen('Preference', 'VisualDebugLevel', 1);
    Screen('Preference', 'ConserveVRAM', 64);
    openWindowRect = [0, 0, 1280, 800];
elseif ispc
    % Windows 설정 (전체 화면)
    Screen('Preference', 'SkipSyncTests', 1);
    openWindowRect = [];
else
    % 기타 OS(Apple Silicon Mac, Linux 등) 설정
    Screen('Preference', 'SkipSyncTests', 1);
    openWindowRect = [];
end

PsychDefaultSetup(1);

try
    % 화면 및 기본 색상 설정
    screens      = Screen('Screens');
    screenNumber = max(screens);
    white        = WhiteIndex(screenNumber);
    black        = BlackIndex(screenNumber);
    gray         = white / 2;

    [window, windowRect] = Screen('OpenWindow', screenNumber, gray, openWindowRect);
    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');
    Screen('TextSize', window, 24);
    HideCursor;
    Priority(MaxPriority(window));

    screenWidth  = windowRect(3);
    screenHeight = windowRect(4);
    [centerX, centerY] = RectCenter(windowRect);

    % 키보드 설정
    spaceKey = KbName('space');
    escKey   = KbName('ESCAPE');
    KbReleaseWait;

    % ---------------------------------------------------------------------
    % TODO: 12주차 자극 및 실험 과제 로직을 여기에 작성
    % ---------------------------------------------------------------------
    Screen('FillRect', window, gray);
    DrawFormattedText(window, 'Week 12 Starter | Press SPACE or ESC to exit', 'center', 'center', white);
    Screen('Flip', window);

    % SPACE 또는 ESC 키로 종료 대기
    RestrictKeysForKbCheck([spaceKey, escKey]);
    while true
        [~, ~, keyCode] = KbCheck;
        if keyCode(spaceKey) || keyCode(escKey)
            KbReleaseWait;
            break;
        end
    end
    RestrictKeysForKbCheck([]);

    % 정상 종료 및 자원 해제
    Priority(0);
    RestrictKeysForKbCheck([]);
    ShowCursor;
    sca;
catch info
    Priority(0);
    RestrictKeysForKbCheck([]);
    ShowCursor;
    sca;
    rethrow(info);
end
