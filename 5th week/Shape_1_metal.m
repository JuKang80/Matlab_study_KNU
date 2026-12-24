% [PsychMetal v0.12.0 프리뷰용 변환본]
% 원본 Shape_1.m은 PTB-3(Screen) 기준으로 그대로 두고, Apple Silicon(M칩) 맥북(macOS 27, ARM64 MATLAB R2026a)에서
% PsychMetal 0.12.0으로 빠르게 미리보기 위한 별도 복사본이다.
% 변환: Screen(...) 등 → PsychMetal(...), DrawFormattedText → DrawText, ESC(HID usage 41) 종료, try/catch 안전 종료.
% 실기(M칩 맥북) GUI 실행은 미검증.

%% 1. 5초마다 색, 크기, 위치가 랜덤하게 변하는 10개의 도형을 그리세요.
% 전환 횟수는 최소 5회이며 타이머가 보이도록 설정해보세요. 도형의 모양은 자유입니다.

%% 문제 분해
% 1) 색, 크기, 위치가 랜덤
% 2) 그 적용 대상은 도형이다. 제일 밖의 for문을 통해 색, 크기, 위치 랜덤을 설정하고 안의 for
% 문에서 숫자 카운트다운(타이머가 돌아가도록)을 넣으면 될 것 같다.
% 3) 도형의 모양은 크게 설정된것이 없다. 원으로 시도해보자.


% 기본설정 1
clear;
clc;
close all;
% sca; % PsychMetal에서는 PsychMetal('Close', window)로 닫는다 (열린 창이 없을 때 먼저 호출하지 않는다).

% 기본설정 2 (SkipSyncTests, PsychDefaultSetup은 PsychMetal에서 제거)

window = [];
try
    screens = PsychMetal('Screens');
    screenNumber = max(screens);
    white = 255;
    black = 0;
    gray = white / 2;
    % 색 지정 및 바탕화면 색 지정

    [window, windowRect] = PsychMetal('OpenWindow', screenNumber, gray);
    PsychMetal('BlendFunction', window, 'alpha');
    PsychMetal('Flip', window);

    escKey = 41; % ESC (HID usage 41)
    escPressed = false;

    for trial = 1:5 % 디버깅 시 5로 바꾸어 확인

        cx = double(randi([100, windowRect(3)-100], 1, 10)); % 도형 중심 x좌표 한번에 만들기
        cy = double(randi([100, windowRect(4)-100], 1, 10)); % 도형 중심 y좌표 한번에 만들기
        sz = double(randi([50, 150], 1, 10)); % 10개 도형 크기 한번에 만들기

        shapes = [cx-sz/2; cy-sz/2; cx + sz/2; cy + sz/2]; % 도형이 나타날 위치 저장을 위한 4행 10열 설정
        colors = randi([0 255], 3, 10); % 색상은 루프 필요 없이 랜덤 색 미리 생성

        for timer = 5:-1:1
            PsychMetal('FillOval', window, colors, shapes);

            infoText = sprintf('Trial:  %d\nTime Left: %ds', trial, timer); % DrawText는 실제 개행 문자만 줄바꿈으로 인식한다
            PsychMetal('DrawText', window, infoText, 50, 50, white);

            PsychMetal('Flip', window);

            PsychMetal('WaitSecs', 1);

            [~, ~, keyCode] = PsychMetal('KbCheck');
            if keyCode(escKey)
                escPressed = true;
                break;
            end
        end

        if escPressed
            break;
        end
    end

    PsychMetal('ShowCursor');
    PsychMetal('Close', window);
    window = [];
    disp('Experiment successfully finished');

catch info
    try
        if ~isempty(window)
            PsychMetal('Close', window);
        end
    catch
    end
    try
        PsychMetal('ShowCursor');
    catch
    end
    rethrow(info);
end
