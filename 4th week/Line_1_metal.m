% [PsychMetal v0.12.0 프리뷰용 변환본]
% 원본 Line_1.m은 PTB-3(Screen) 기준으로 그대로 두고, Apple Silicon(M칩) 맥북(macOS 27, ARM64 MATLAB R2026a)에서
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
    screenNumber = max(screens);
    white = 255;
    black = 0;
    gray = white / 2;
    escKey = 41; % ESC (HID usage 41)

    % GetImage는 readback=true로 연 창에서만 동작한다 → options struct로 OpenWindow (부분 창 rect 미지원)
    options = struct('screen', screenNumber, 'backgroundColor', gray, 'readback', true);
    [window, windowRect] = PsychMetal('OpenWindow', options);
    PsychMetal('BlendFunction', window, 'alpha');
    PsychMetal('Flip', window);

    %% Task 1
    numLines1 = 100;
    lineLen1 = 100;

    xy_mat1 = zeros(2, numLines1 * 2);

    for i = 1:numLines1
        cx1 = rand * windowRect(3);
        cy1 = rand * windowRect(4);
        angle = rand * 360;

        idx = (i-1)*2 + 1;

        xy_mat1(1, idx) = cx1 - (lineLen1/2) * sind(angle);
        xy_mat1(2, idx) = cy1 - (lineLen1/2) * cosd(angle);
        xy_mat1(1, idx+1) = cx1 + (lineLen1/2) * sind(angle);
        xy_mat1(2, idx+1) = cy1 + (lineLen1/2) * cosd(angle);
    end

    PsychMetal('FillRect', window, gray);
    PsychMetal('DrawLines', window, xy_mat1, 2, [0 0 0], [0 0], 2);
    PsychMetal('Flip', window);

    % Save screenshot
    Screenshot = PsychMetal('GetImage', window);
    imwrite(Screenshot, 'stimulus_output_1.png');

    waitKeyOrEsc(escKey); % KbStrokeWait 대체


    %% Task 2 방위 45도 선분은 빨간색, 방위 60도 선분은 초록색, 방위 90도 선분은 파란색인 100픽셀짜리 선분을 10개씩 그리세요. 총 30개 선부 그리기
    numLines2 = 30;
    lineLen2 = 100;

    xy_mat2 = zeros(2, numLines2 * 2);
    color_mat2 = zeros(3, numLines2 * 2);

    angle2 = [45 60 90];
    color2 = [255 0 0;
        0 255 0;
        0 0 255];

    lineIdx = 1;

    for i = 1:3
        currentAngle = angle2(i);
        currentColor = color2(i, :);

        for k = 1:10
            cx = rand * windowRect(3);
            cy = rand * windowRect(4);

            idx = (lineIdx-1)*2 + 1;

            xy_mat2(1, idx) = cx - (lineLen2/2) * sind(currentAngle);
            xy_mat2(2, idx) = cy - (lineLen2/2) * cosd(currentAngle);
            xy_mat2(1, idx+1) = cx + (lineLen2/2) * sind(currentAngle);
            xy_mat2(2, idx+1) = cy + (lineLen2/2) * cosd(currentAngle);

            color_mat2(:, idx) = currentColor';
            color_mat2(:, idx+1) = currentColor';

            lineIdx = lineIdx + 1;
        end
    end

    PsychMetal('FillRect', window, gray);
    PsychMetal('DrawLines', window, xy_mat2, 2, color_mat2, [0 0], 0);
    PsychMetal('Flip', window);

    % Save screenshot
    Screenshot = PsychMetal('GetImage', window);
    imwrite(Screenshot, 'stimulus_output_2.png');


    waitKeyOrEsc(escKey); % KbStrokeWait 대체

    %% Task 3
    numLines3 = 10;
    xy_mat3 = zeros(2, 30*2);
    color_mat3 = zeros(3, 30*2);
    angles = [45, 60, 90]; % 각도를 미리 저장해두었다.

    xMargin = 100; % 화면 가로 여백
    yMargin = 100; % 화면 세로 여백


    sectorWidth = (windowRect(3) - (xMargin * 2)) / 3;

    yList = linspace(yMargin, windowRect(4) - yMargin, numLines3); % yMargin에서 시작함. 그리고 windowRect(4)-yMargin이 끝이다. 그리고 그 구역을 10개로 나눈다.
    lineIdx = 1;
    padList = [200, 25, 0]; % 이전 코드와 다른 점으로, 굳이 if문 사용할 필요 없이 인덱스로 참조하게 하였다. 각각 왼쪽 구역의 패딩, 중앙구역 패딩, 오른쪽 구역 패딩이다.

    for i = 1:3
        minX = (i-1) * sectorWidth;
        maxX = i * sectorWidth;
        currentAngle = angles(i);
        pad = padList(i);


        for k = 1:10
            cx = (minX + pad) + rand * ((maxX - pad) - (minX + pad)); % 최소값에 100 더하고, 최대값에 -100을 하여 끝 부분 100px 안쪽에서만 나타난다.
            cy = yList(k) + (rand * 30 - 15); % 나눈 구역 중 각 숫자의 해당하는 구역이 선택된다. 구역을 나누니 너무 반듯하게 나와 약간의 jitter를 주었다.

            randLen = 40 + rand * 40; % 선 길이 조정함. 40~80픽셀 사이로 나옴.
            randColor = rand(1, 3) * 255;

            idx = (lineIdx-1)*2 + 1;

            xy_mat3(1, idx) = cx - (randLen/2) * sind(currentAngle);
            xy_mat3(2, idx) = cy - (randLen/2) * cosd(currentAngle);
            xy_mat3(1, idx+1) = cx + (randLen/2) * sind(currentAngle);
            xy_mat3(2, idx+1) = cy + (randLen/2) * cosd(currentAngle);

            % color_mat3(:, idx) = randColor';
            % color_mat3(:, idx+1) = randColor';
            color_mat3(:, idx:idx+1) = repmat(randColor', 1,2);
            % 우변의 repmat은 배열을 원하는 개수 만큼 복사하여 붙여넣는 함수이다.
            % 원하는 배열이 randColor을 transpose한 것인데, 즉 1행 3열값을 3열 1행 값으로 바꾼다.
            % 그래서 동작하는 것은 3행 1열짜리 열벡터를 행 방향으로 1번(그대로), 열 방향으로 2번 복사하여 3행 2열 형태의 행렬로 만든다.
            % randColor'은 이미 3행 1열의 데이터이므로 행을 더 늘릴 필요 없기 때문에, 1번(그대로) 유지했다.
            lineIdx = lineIdx + 1;
        end
    end

    PsychMetal('FillRect', window, gray);
    PsychMetal('DrawLines', window, xy_mat3, 2, color_mat3, [0 0], 0);
    PsychMetal('Flip', window);

    waitKeyOrEsc(escKey); % KbStrokeWait 대체

    % Save screenshot
    Screenshot = PsychMetal('GetImage', window);
    imwrite(Screenshot, 'stimulus_output_3.png');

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

function waitKeyOrEsc(escKey)
% KbStrokeWait 대체: 아무 키나 누르면 다음으로 넘어가고, ESC를 누르면 종료한다.
while true
    [keyIsDown, ~, keyCode] = PsychMetal('KbCheck');
    if keyIsDown
        break;
    end
    PsychMetal('WaitSecs', 0.01);
end
if keyCode(escKey)
    error('사용자가 ESC를 눌러 종료했습니다.');
end
PsychMetal('KbWait', true); % 키를 뗄 때까지 대기 (KbReleaseWait 대체)
end
