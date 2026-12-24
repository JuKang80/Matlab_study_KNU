% [PsychMetal v0.12.0 프리뷰용 변환본]
% 원본 Line_2.m은 PTB-3(Screen) 기준으로 그대로 두고, Apple Silicon(M칩) 맥북(macOS 27, ARM64 MATLAB R2026a)에서
% PsychMetal 0.12.0으로 빠르게 미리보기 위한 별도 복사본이다.
% 변환: Screen(...) 등 → PsychMetal(...), GetImage용 OpenWindow options(readback=true), ESC(HID usage 41) 종료, try/catch 안전 종료.
% 실기(M칩 맥북) GUI 실행은 미검증.

clear;
clc;
close all;
% sca; % PsychMetal에서는 PsychMetal('Close', window)로 닫는다 (열린 창이 없을 때 먼저 호출하지 않는다).

window = [];
try
    screens = PsychMetal('Screens');
    screenNumber = min(screens);
    white = 255;
    black = 0;
    gray = white / 2;
    escKey = 41; % ESC (HID usage 41)

    % GetImage는 readback=true로 연 창에서만 동작한다 → options struct로 OpenWindow (부분 창 rect 미지원)
    options = struct('screen', screenNumber, 'backgroundColor', gray, 'readback', true);
    [window, windowRect] = PsychMetal('OpenWindow', options);
    PsychMetal('BlendFunction', window, 'alpha');
    PsychMetal('Flip', window);

    %% 선분의 위치를 지정하기 위한 좌표 생성
    xPositions = linspace(100, windowRect(3)-100, 10);
    yPositions = linspace(100, windowRect(4)-100, 10);
    % linspace를 사용하여 화면의 가로, 세로 방향에 일정한 간격의 좌표를 만든다.
    % 화면 가장자리에서 100픽셀 안쪽부터 좌표를 생성한다.

    %% Task 1. 랜덤 선분 20개 그리기
    numLines = 20;

    for screenIdx = 1:6

        xy_mat = zeros(2, numLines * 2);
        color_mat = zeros(3, numLines * 2);

        for i = 1:numLines

            cx = xPositions(randi(length(xPositions)));
            cy = yPositions(randi(length(yPositions)));
            % randi를 사용하여 좌표 목록에서 무작위 위치를 선택한다.

            % 선분의 길이, 방위, 색상 랜덤 설정
            angle = rand * 360;
            lineLen = 50 + rand * 50;
            RandColor = rand(1, 3) * 255;

            idx = (i-1)*2 + 1;

            %% 방식 1. 기존 좌표 계산 방식
            % xy_mat(1, idx) = cx - (lineLen/2) * sind(angle);
            % xy_mat(2, idx) = cy - (lineLen/2) * cosd(angle);
            % xy_mat(1, idx+1) = cx + (lineLen/2) * sind(angle);
            % xy_mat(2, idx+1) = cy + (lineLen/2) * cosd(angle);

            %% 방식 2. 극좌표를 직교좌표로 변환
            % [dx, dy] = pol2cart(deg2rad(90-angle), lineLen/2);
            % xy_mat(:, idx)   = [cx-dx; cy-dy];
            % xy_mat(:, idx+1) = [cx+dx; cy+dy];

            %% 방식 3. x, y 방향 이동량으로 양 끝점 계산
            dx = (lineLen/2) * sind(angle);
            dy = (lineLen/2) * cosd(angle);

            xy_mat(:, idx)   = [cx-dx; cy-dy];
            xy_mat(:, idx+1) = [cx+dx; cy+dy];

            % 선분 색상 지정
            color_mat(:, idx) = RandColor';
            color_mat(:, idx+1) = RandColor';

        end

        PsychMetal('FillRect', window, gray);
        PsychMetal('DrawLines', window, xy_mat, 2, color_mat, [0 0], 0);
        PsychMetal('Flip', window);

        %% Task 2. 화면 이미지 저장
        Screenshot = PsychMetal('GetImage', window);
        fileName = sprintf('pic%d.png', screenIdx);
        imwrite(Screenshot, fileName);

        % KbStrokeWait 대체: 키를 누르면 다음 화면으로, ESC면 종료한다.
        while true
            [keyIsDown, ~, keyCode] = PsychMetal('KbCheck');
            if keyIsDown
                break;
            end
            PsychMetal('WaitSecs', 0.01);
        end
        if keyCode(escKey)
            break;
        end
        PsychMetal('KbWait', true); % 키를 뗄 때까지 대기 (KbReleaseWait 대체)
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
