% [PsychMetal v0.12.0 프리뷰용 변환본]
% 원본 week_8.m은 PTB-3(Screen) 기준으로 그대로 두고, Apple Silicon(M칩) 맥북(macOS 27, ARM64 MATLAB R2026a)에서
% PsychMetal 0.12.0으로 빠르게 미리보기 위한 별도 복사본이다.
% 변환: Screen(...) 등 → PsychMetal(...), 부분 창 rect 제거(전체 화면만 지원), RectCenter/CenterRectOnPointd/IsInRect → 사칙연산,
%       DrawFormattedText → DrawText, RestrictKeysForKbCheck 제거, KbReleaseWait → KbWait(true), try/catch 안전 종료.
% 실기(M칩 맥북) GUI 실행은 미검증.

clear;
clc;
close all;
% sca; % PsychMetal에서는 PsychMetal('Close', window)로 닫는다 (열린 창이 없을 때 먼저 호출하지 않는다).

window = [];
try

    screens = PsychMetal('Screens');
    screenNumber = max(screens);

    white = 255;
    black = 0;
    gray = white / 2;

    % useWindowedMode: PsychMetal OpenWindow는 전체 화면만 지원한다(부분 창 rect 미지원).
    % 원본의 [0, 0, 1280, 800] 부분 창 분기는 제거하고 전체 화면으로만 연다.

    [window, windowRect] = PsychMetal('OpenWindow', screenNumber, gray);

    PsychMetal('BlendFunction', window, 'alpha');
    textSize = 24; % 원본 Screen('TextSize', window, 24) 대체, DrawText는 픽셀 단위

    screenWidth = windowRect(3);  % 3번째 값(Right) = 화면 전체 가로 길이
    screenHeight = windowRect(4); % 4번째 값(Bottom) = 화면 전체 세로 길이

    % RectCenter(windowRect) 대체
    centerX = (windowRect(1) + windowRect(3)) / 2;
    centerY = (windowRect(2) + windowRect(4)) / 2;

    totalTrials = 10;
    restTrials = floor(totalTrials / 2);

    leftKey = PsychMetal('KbName', 'LeftArrow');
    rightKey = PsychMetal('KbName', 'RightArrow');
    upKey = PsychMetal('KbName', 'UpArrow');
    downKey = PsychMetal('KbName', 'DownArrow');
    spaceKey = PsychMetal('KbName', 'space');
    escKey = 41; % ESC (HID usage 41)

    TriSize = 60; % 삼각형 전체 가로/세로 폭
    TrimoveSpeed = 50; % 이동하는 거리
    TriColor = [255, 255, 255];

    targetFillColor = [0, 220, 120, 80];    % 반투명 초록색 채우기
    targetBorderColor = [0, 220, 120, 255]; % 선명한 초록색 테두리
    targetWidth = 180;
    targetHeight = 180;

    results = cell(totalTrials, 8);

    PsychMetal('KbWait', true); % KbReleaseWait 대체

    PsychMetal('DrawText', window, 'Press SPACE to start', [], [], white, textSize);
    PsychMetal('Flip', window);

    % RestrictKeysForKbCheck([spaceKey, escKey]) 대신 두 키만 검사한다.
    while true
        [keyIsDown, ~, keyCode] = PsychMetal('KbCheck');
        if keyCode(escKey)
            error('사용자에 의해 중단되었습니다');
        end
        if keyCode(spaceKey)
            PsychMetal('KbWait', true); % 스페이스에서 손을 떼어야 다음으로 넘어감 (KbReleaseWait 대체)
            break;
        end
    end

    for trial = 1:totalTrials
        % 시행 시작 시 이전 시행의 키 눌림이 있을 가능성을 방지
        PsychMetal('KbWait', true); % KbReleaseWait 대체

        triX = 150;     % 삼각형은 매 시행 왼쪽(X=150)에서 출발
        triY = centerY; % Y좌표는 화면 세로 정중앙에서 출발

        targetX = randi([round(centerX), screenWidth - 150]);
        targetY = randi([150, screenHeight - 150]);

        % CenterRectOnPointd([0, 0, targetWidth, targetHeight], targetX, targetY) 대체
        targetRect = round([targetX - targetWidth/2, targetY - targetHeight/2, targetX + targetWidth/2, targetY + targetHeight/2]);

        while true
            triPoints = [triX - TriSize/2, triY - TriSize/2; % 왼쪽 위 꼭짓점
                         triX - TriSize/2, triY + TriSize/2; % 왼쪽 아래 꼭짓점
                         triX + TriSize/2, triY];            % 오른쪽 끝 꼭짓점

            PsychMetal('FillRect', window, gray);
            PsychMetal('FillRect', window, targetFillColor, targetRect);
            PsychMetal('FrameRect', window, targetBorderColor, targetRect, 3);
            PsychMetal('FillPoly', window, TriColor, triPoints);
            PsychMetal('DrawText', window, sprintf('Trial %d/%d', trial, totalTrials), 40, 40, white, textSize);

            PsychMetal('Flip', window);

            [keyIsDown, ~, keyCode] = PsychMetal('KbCheck');

            % 오른쪽 화살표 키가 눌렸다면(1이면) 오른쪽으로 좌표 이동
            if keyCode(rightKey)
                triX = min(screenWidth - TriSize/2, triX + TrimoveSpeed);
                PsychMetal('KbWait', true); % KbReleaseWait 대체
            end

            if keyCode(leftKey)
                triX = max(TriSize/2, triX - TrimoveSpeed);
                PsychMetal('KbWait', true);
            end

            if keyCode(upKey)
                triY = max(TriSize/2, triY - TrimoveSpeed);
                PsychMetal('KbWait', true);
            end

            if keyCode(downKey)
                triY = min(screenHeight - TriSize/2, triY + TrimoveSpeed);
                PsychMetal('KbWait', true);
            end

            if keyCode(spaceKey)
                PsychMetal('KbWait', true);
                break;
            end

            % ESC 키를 누르면 에러를 발생시켜 catch 블록으로 이동
            if keyCode(escKey)
                error('사용자에 의해 중단되었습니다');
            end
        end


        % 중심점 기준 (기본): 삼각형 중심(triX, triY)만 들어가면 correct
        % isInside = IsInRect(triX, triY, targetRect);
        % 하지만 각 그런 방식보다 각 꼭짓점 3개 중 1개라도 타겟에 들어오면 정답으로 처리함
        isInside = inRect(triX - TriSize/2, triY - TriSize/2, targetRect) || ... % 왼쪽 위 꼭짓점
                   inRect(triX - TriSize/2, triY + TriSize/2, targetRect) || ... % 왼쪽 아래 꼭짓점
                   inRect(triX + TriSize/2, triY,             targetRect);       % 오른쪽 끝 꼭짓점

        if isInside
            resultColor = [0, 255, 100];
            resultText = 'correct';
        else
            resultColor = [255, 80, 80];
            resultText = 'wrong';
        end

        triPoints = [triX - TriSize/2, triY - TriSize/2;
                     triX - TriSize/2, triY + TriSize/2;
                     triX + TriSize/2, triY];

        % 배경 + 타겟 상자 + 최종 삼각형 다시 그리기
        PsychMetal('FillRect', window, gray);
        PsychMetal('FillRect', window, targetFillColor, targetRect);
        PsychMetal('FrameRect', window, targetBorderColor, targetRect, 3);
        PsychMetal('FillPoly', window, TriColor, triPoints);

        % 도형 위에 결과 문구('correct'=초록 / 'wrong'=빨강) 그리기
        PsychMetal('DrawText', window, resultText, [], [], resultColor, textSize);

        % while 전 Flip
        PsychMetal('Flip', window);

        % RestrictKeysForKbCheck([spaceKey, escKey]) 대신 두 키만 검사한다.
        while true
            [keyIsDown, ~, keyCode] = PsychMetal('KbCheck');
            if keyCode(escKey)
                error('사용자에 의해 중단되었습니다');
            end
            if keyCode(spaceKey)
                PsychMetal('KbWait', true);
                break; % 루프 나가서 기록 부분으로 나간다.
            end
        end


        % trial번째 행의 모든 열에 8가지 정보(시행번호, 최종좌표X/Y, 타겟 왼/오/위/아래 좌표, 정답여부)
        results(trial, :) = {trial, triX, triY, targetRect(1), targetRect(2), targetRect(3), targetRect(4), resultText};

        % 절반 시행이 지났을 때 휴식 시간 부여
        % 현재 시행이 restTrials(5)이고 마지막 시행이 아닐 때 실행.
        if trial == restTrials && trial < totalTrials
            PsychMetal('DrawText', window, 'Break Time!!! Press SPACE to continue', [], [], white, textSize);
            PsychMetal('Flip', window);

            while true
                [keyIsDown, ~, keyCode] = PsychMetal('KbCheck');
                if keyCode(escKey)
                    error('사용자에 의해 중단되었습니다');
                end
                if keyCode(spaceKey)
                    PsychMetal('KbWait', true);
                    break; % 휴식 대기 종료
                end
            end
        end
    end


    colNames = {'Trial', 'FinalTriX', 'FinalTriY', 'TargetL', 'TargetT', 'TargetR', 'TargetB', 'Result'};
    % Target의 왼쪽 X좌표, Target의 Y좌표, Target의 오른쪽 좌표, Target의 아래쪽 좌표, correct인지 wrong인지
    resultTable = cell2table(results, 'VariableNames', colNames);
    timeStr = string(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
    fileName = sprintf('week8_result_%s.csv', timeStr);
    writetable(resultTable, fileName);


    PsychMetal('ShowCursor'); % 숨겨졌을 수 있는 마우스 커서 다시 표시
    PsychMetal('Close', window); % 열린 화면 창 닫기
    window = [];
    disp('Experiment successfully finished');

catch info
    fclose('all');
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

function inside = inRect(x, y, r)
% IsInRect 대체: 점 (x, y)가 rect [left top right bottom] 안(경계 포함)에 있는지 검사한다.
inside = x >= r(1) && x <= r(3) && y >= r(2) && y <= r(4);
end
