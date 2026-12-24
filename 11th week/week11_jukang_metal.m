% [PsychMetal v0.12.0 프리뷰용 변환본]
% 원본 week11_jukang.m은 PTB-3(Screen) 기준으로 그대로 두고, Apple Silicon(M칩) 맥북(macOS 27, ARM64 MATLAB R2026a)에서
% PsychMetal 0.12.0으로 빠르게 미리보기 위한 별도 복사본이다.
% 변환: Screen(...) 등 → PsychMetal(...), GetImage용 OpenWindow options(readback=true), RectCenter → 사칙연산,
%       DrawFormattedText → DrawText, Priority/RestrictKeysForKbCheck 제거, Flip의 dontclear 인자 제거(미지원), try/catch 안전 종료.
% 저장 폴더는 실행 위치와 무관하게 이 스크립트 폴더 기준(images/)으로 잡는다.
% 실기(M칩 맥북) GUI 실행은 미검증.

clear;
clc;
close all;
% sca; % PsychMetal에서는 PsychMetal('Close', window)로 닫는다 (열린 창이 없을 때 먼저 호출하지 않는다).

rng('shuffle');
seedInfo = rng;

% Screen('Preference', 'SkipSyncTests', 1), PsychDefaultSetup(1)은 PsychMetal에서 제거

window = [];
try
    screens = PsychMetal('Screens');
    screenNumber = max(screens);
    white = 255;
    black = 0;
    gray = white / 2;
    escKey = 41; % ESC (HID usage 41)
    textSize = 24; % 원본 Screen('TextSize', window, 24) 대체, DrawText는 픽셀 단위

    % GetImage는 readback=true로 연 창에서만 동작한다 → options struct로 OpenWindow (부분 창 rect 미지원)
    options = struct('screen', screenNumber, 'backgroundColor', gray, 'readback', true);
    [window, windowRect] = PsychMetal('OpenWindow', options);
    PsychMetal('BlendFunction', window, 'alpha');
    PsychMetal('HideCursor');

    screenHeight = windowRect(4);
    screenWidth = windowRect(3);
    % RectCenter(windowRect) 대체
    centerX = round((windowRect(1) + windowRect(3)) / 2);
    centerY = round((windowRect(2) + windowRect(4)) / 2);

    stimulusSize = 400;
    cellSize = 8;
    blackProbability = 0.5;

    numCells = round(stimulusSize / cellSize);
    actualSize = numCells * cellSize;
    radius = actualSize / 2;

    gridLeft = centerX - radius;
    gridTop = centerY - radius;

    % 원본은 fullfile(pwd, 'images')였다. 어디서 실행해도 같은 폴더에 저장되게 스크립트 폴더 기준으로 잡는다.
    saveFolder = fullfile(fileparts(mfilename('fullpath')), 'images');
    if ~isfolder(saveFolder)
        mkdir(saveFolder);
    end

    spaceKey = PsychMetal('KbName', 'space');
    PsychMetal('KbWait', true); % KbReleaseWait 대체

    PsychMetal('FillRect', window, gray);

    [cellCols, cellRows] = meshgrid(1:numCells, 1:numCells);
    x1 = gridLeft + (cellCols - 1) * cellSize;
    y1 = gridTop + (cellRows - 1) * cellSize;

    cellCenterX = x1 + cellSize / 2;
    cellCenterY = y1 + cellSize / 2;
    insideMask = (cellCenterX - centerX).^2 + (cellCenterY - centerY).^2 <= radius^2;

    cellX1 = x1(insideMask);
    cellY1 = y1(insideMask);
    rects = [cellX1(:)'; cellY1(:)'; cellX1(:)' + cellSize; cellY1(:)' + cellSize];

    cellColors = white * ones(numCells);
    blackMask = insideMask & (rand(numCells) < blackProbability);
    cellColors(blackMask) = black;
    colors = repmat(cellColors(insideMask)', 3, 1);

    PsychMetal('FillRect', window, colors, rects);
    PsychMetal('Flip', window); % 원본 Flip(..., [], 1)의 dontclear 인자는 PsychMetal에서 미지원이라 제거 (매 프레임 배경색부터 시작)

    imgArray = PsychMetal('GetImage', window);

    timeStamp = char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
    fileName = sprintf('masking_stim_%s.png', timeStamp);
    savePath = fullfile(saveFolder, fileName);
    imwrite(imgArray, savePath);

    metaFileName = sprintf('masking_stim_%s.mat', timeStamp);
    metaSavePath = fullfile(saveFolder, metaFileName);
    save(metaSavePath, 'seedInfo', 'stimulusSize', 'actualSize', 'cellSize', 'numCells', 'blackProbability', 'fileName');

    infoText = sprintf('Saved: %s | Press SPACE or ESC to exit', fileName);
    textY = screenHeight - 40;
    PsychMetal('DrawText', window, infoText, [], textY, white, textSize);
    PsychMetal('Flip', window);

    while true
        [~, ~, keyCode] = PsychMetal('KbCheck');
        if keyCode(spaceKey) || keyCode(escKey)
            PsychMetal('KbWait', true); % KbReleaseWait 대체
            break;
        end
    end

    PsychMetal('ShowCursor');
    PsychMetal('Close', window);
    window = [];
    fprintf('Masking 자극(PNG) 및 메타데이터(.mat) 저장 완료\n');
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
