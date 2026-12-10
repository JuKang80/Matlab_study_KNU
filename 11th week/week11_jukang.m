clear;
clc;
close all;
sca;

rng('shuffle');
seedInfo = rng;

if ismac && strcmp(computer('arch'), 'maci64')
    Screen('Preference', 'SkipSyncTests', 2);
    Screen('Preference', 'TextRenderer', 0);
    Screen('Preference', 'VisualDebugLevel', 1);
    Screen('Preference', 'ConserveVRAM', 64);
    openWindowRect = [0, 0, 1280, 800];
elseif ispc
    Screen('Preference', 'SkipSyncTests', 1);
    openWindowRect = [];
else
    Screen('Preference', 'SkipSyncTests', 1);
    openWindowRect = [];
end

PsychDefaultSetup(1);

try
    screens      = Screen('Screens');
    screenNumber = max(screens);
    white        = WhiteIndex(screenNumber);
    black        = BlackIndex(screenNumber);
    gray         = white / 2;

    [window, windowRect] = Screen('OpenWindow', screenNumber, gray, openWindowRect);
    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');
    Screen('TextSize', window, 24);
    HideCursor;

    screenHeight = windowRect(4);
    screenWidth  = windowRect(3);
    [centerX, centerY] = RectCenter(windowRect);
    centerX = round(centerX);
    centerY = round(centerY);

    stimulusSize     = 400;
    cellSize         = 8;
    blackProbability = 0.5;

    numCells   = round(stimulusSize / cellSize);
    actualSize = numCells * cellSize;
    radius     = actualSize / 2;

    gridLeft = centerX - radius;
    gridTop  = centerY - radius;

    saveFolder = fullfile(pwd, 'images');
    if ~isfolder(saveFolder)
        mkdir(saveFolder);
    end

    spaceKey = KbName('space');
    escKey   = KbName('ESCAPE');
    KbReleaseWait;

    Screen('FillRect', window, gray);

    [cellCols, cellRows] = meshgrid(1:numCells, 1:numCells);
    x1 = gridLeft + (cellCols - 1) * cellSize;
    y1 = gridTop + (cellRows - 1) * cellSize;

    cellCenterX = x1 + cellSize / 2;
    cellCenterY = y1 + cellSize / 2;
    insideMask  = (cellCenterX - centerX).^2 + (cellCenterY - centerY).^2 <= radius^2;

    cellX1 = x1(insideMask);
    cellY1 = y1(insideMask);
    rects  = [cellX1(:)'; cellY1(:)'; cellX1(:)' + cellSize; cellY1(:)' + cellSize];

    cellColors            = white * ones(numCells);
    blackMask             = insideMask & (rand(numCells) < blackProbability);
    cellColors(blackMask) = black;
    colors                = repmat(cellColors(insideMask)', 3, 1);

    Screen('FillRect', window, colors, rects);
    Screen('Flip', window, [], 1);

    imgArray = Screen('GetImage', window);

    timeStamp = char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
    fileName  = sprintf('masking_stim_%s.png', timeStamp);
    savePath  = fullfile(saveFolder, fileName);
    imwrite(imgArray, savePath);

    metaFileName = sprintf('masking_stim_%s.mat', timeStamp);
    metaSavePath = fullfile(saveFolder, metaFileName);
    save(metaSavePath, 'seedInfo', 'stimulusSize', 'actualSize', 'cellSize', 'numCells', 'blackProbability', 'fileName');

    infoText = sprintf('Saved: %s | Press SPACE or ESC to exit', fileName);
    textY    = screenHeight - 40;
    DrawFormattedText(window, infoText, 'center', textY, white);
    Screen('Flip', window);

    RestrictKeysForKbCheck([spaceKey, escKey]);
    while true
        [~, ~, keyCode] = KbCheck;
        if keyCode(spaceKey) || keyCode(escKey)
            KbReleaseWait;
            break;
        end
    end
    RestrictKeysForKbCheck([]);

    Priority(0);
    ShowCursor;
    sca;
    fprintf('Masking 자극(PNG) 및 메타데이터(.mat) 저장 완료\n');
catch info
    Priority(0);
    RestrictKeysForKbCheck([]);
    ShowCursor;
    sca;
    rethrow(info);
end
