%% 10주차 과제 (Windows / Intel Mac 겸용 최소 주석 실행본)
clear;
clc;
close all;
sca;

subjectID   = 'S01';
isDebugMode = true;

rng('shuffle');
seedInfo = rng;

if ismac
    if isDebugMode
        Screen('Preference', 'SkipSyncTests', 2);
    else
        Screen('Preference', 'SkipSyncTests', 0);
    end
    Screen('Preference', 'VisualDebugLevel', 1);
    % Intel Mac 텍스트 크래시 발생 시 아래 주석 해제
    % Screen('Preference', 'TextRenderer', 0);
else
    if isDebugMode
        Screen('Preference', 'SkipSyncTests', 1);
    else
        Screen('Preference', 'SkipSyncTests', 0);
    end
end

PsychDefaultSetup(1);

try
    %% [Part 1] 화면 초기화
    screens      = Screen('Screens');
    screenNumber = max(screens);
    white        = WhiteIndex(screenNumber);
    black        = BlackIndex(screenNumber);
    gray         = white / 2;

    if ismac && isDebugMode
        [window, windowRect] = Screen('OpenWindow', screenNumber, gray, [0, 0, 1280, 800]);
    else
        [window, windowRect] = Screen('OpenWindow', screenNumber, gray);
    end

    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');
    Screen('TextSize', window, 24);
    HideCursor;

    screenWidth  = windowRect(3);
    screenHeight = windowRect(4);
    [centerX, centerY] = RectCenter(windowRect);
    frameTime = Screen('GetFlipInterval', window);

    %% [Part 2] 경로, 사진 사전 로딩, 실험 변수
    scriptFolder = fileparts(mfilename('fullpath'));
    if isempty(scriptFolder)
        scriptFolder = pwd;
    end
    imageFolder = fullfile(scriptFolder, 'images');
    saveFolder  = fullfile(scriptFolder, 'data');
    if ~isfolder(saveFolder)
        mkdir(saveFolder);
    end

    imageFiles = [dir(fullfile(imageFolder, '*.png')); ...
                  dir(fullfile(imageFolder, '*.jpg')); ...
                  dir(fullfile(imageFolder, '*.jpeg'))];
    if isempty(imageFiles)
        error('images 폴더에 사진이 없습니다: %s', imageFolder);
    end

    [~, sortOrder] = sort({imageFiles.name});
    imageFiles = imageFiles(sortOrder);
    imageCount = length(imageFiles);

    imageTextures = zeros(1, imageCount);
    imageSizes    = zeros(imageCount, 2);
    imageNames    = cell(1, imageCount);
    for i = 1:imageCount
        imageNames{i}    = imageFiles(i).name;
        imageData        = imread(fullfile(imageFolder, imageFiles(i).name));
        imageSizes(i, :) = [size(imageData, 1), size(imageData, 2)];
        imageTextures(i) = Screen('MakeTexture', window, imageData);
    end

    totalTrials   = imageCount;
    randomOrder   = randperm(imageCount);
    spaceKey      = KbName('space');
    escKey        = KbName('ESCAPE');
    fixationCross = [-15, 15, 0, 0; 0, 0, -15, 15];
    trialResults  = struct([]);

    KbReleaseWait;

    %% [Part 3] 첫 화면: 원형 배치(Visual Search)
    Screen('FillRect', window, gray);

    circleRadius    = min(screenWidth, screenHeight) * 0.28;
    spacePerImage   = (2 * pi * circleRadius) / imageCount;
    maxThumbSize    = min(floor(min(screenWidth, screenHeight) * 0.18), floor(spacePerImage * 0.65));
    targetThumbArea = (maxThumbSize * 0.85)^2;

    angles      = linspace(0, 360, imageCount + 1);
    angles(end) = [];
    imageX     = centerX + circleRadius * cosd(angles);
    imageY     = centerY + circleRadius * sind(angles);

    for i = 1:imageCount
        origHeight = imageSizes(i, 1);
        origWidth  = imageSizes(i, 2);
        scaleRatio = min(sqrt(targetThumbArea / (origWidth * origHeight)), ...
                         min(maxThumbSize / origWidth, maxThumbSize / origHeight));
        targetBox  = CenterRectOnPoint([0, 0, origWidth * scaleRatio, origHeight * scaleRatio], imageX(i), imageY(i));
        Screen('DrawTexture', window, imageTextures(i), [], targetBox);
    end

    DrawFormattedText(window, 'Press SPACE to start (ESC to exit)', ...
        'center', round(screenHeight * 0.93), white);
    Screen('Flip', window);

    RestrictKeysForKbCheck([spaceKey, escKey]);
    while true
        [~, ~, keyCode] = KbCheck;
        if keyCode(escKey)
            error('사용자에 의해 중단되었습니다.');
        end
        if keyCode(spaceKey)
            KbReleaseWait;
            break;
        end
    end
    RestrictKeysForKbCheck([]);

    %% [Part 4] 메인 루프: 랜덤 1장씩 제시
    maxSingleSize    = min(screenWidth, screenHeight) * 0.65;
    targetSingleArea = (maxSingleSize * 0.85)^2;

    for trial = 1:totalTrials
        KbReleaseWait;
        currentImageIdx = randomOrder(trial);

        Screen('FillRect', window, gray);
        Screen('DrawLines', window, fixationCross, 3, white, [centerX, centerY]);
        fixStartTime = Screen('Flip', window);

        origHeight = imageSizes(currentImageIdx, 1);
        origWidth  = imageSizes(currentImageIdx, 2);
        scaleRatio = min(sqrt(targetSingleArea / (origWidth * origHeight)), ...
                         min(maxSingleSize / origWidth, maxSingleSize / origHeight));
        targetBox  = CenterRectOnPoint([0, 0, origWidth * scaleRatio, origHeight * scaleRatio], centerX, centerY);

        Screen('FillRect', window, gray);
        Screen('DrawTexture', window, imageTextures(currentImageIdx), [], targetBox);
        DrawFormattedText(window, sprintf('%d / %d - Press SPACE for next (ESC to exit)', trial, totalTrials), ...
            'center', round(screenHeight * 0.90), white);
        imageStartTime = Screen('Flip', window, fixStartTime + 0.5 - 0.5 * frameTime);

        RestrictKeysForKbCheck([spaceKey, escKey]);
        while true
            [~, keyPressTime, keyCode] = KbCheck;
            if keyCode(escKey)
                error('사용자에 의해 중단되었습니다.');
            end
            if keyCode(spaceKey)
                reactionTime = keyPressTime - imageStartTime;
                KbReleaseWait;
                break;
            end
        end
        RestrictKeysForKbCheck([]);

        trialResults(trial).subjectID    = string(subjectID);
        trialResults(trial).randSeed     = seedInfo.Seed;
        trialResults(trial).trialNum     = trial;
        trialResults(trial).imageNum     = currentImageIdx;
        trialResults(trial).imageName    = string(imageNames{currentImageIdx});
        trialResults(trial).reactionTime = reactionTime;
    end

    %% [Part 5] 종료 및 결과 저장
    Screen('FillRect', window, gray);
    DrawFormattedText(window, 'Experiment Finished! Thank you.', 'center', 'center', white);
    endScreenTime = Screen('Flip', window);
    Screen('FillRect', window, gray);
    Screen('Flip', window, endScreenTime + 2.0 - 0.5 * frameTime);

    if ~isempty(trialResults)
        resultTable = struct2table(trialResults, 'AsArray', true);
        resultTable.Properties.VariableNames = {'피험자ID', '난수시드', '시행번호', '사진번호', '사진파일명', '반응시간_초'};
        timeText    = string(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
        csvFilePath = fullfile(saveFolder, sprintf('%s_result_%s.csv', subjectID, timeText));
        writetable(resultTable, csvFilePath, 'Encoding', 'UTF-8');
    end

    RestrictKeysForKbCheck([]);
    fclose('all');
    sca;
    ShowCursor;

catch errInfo
    RestrictKeysForKbCheck([]);
    fclose('all');
    sca;
    ShowCursor;

    if exist('trialResults', 'var') && ~isempty(trialResults)
        resultTable = struct2table(trialResults, 'AsArray', true);
        resultTable.Properties.VariableNames = {'피험자ID', '난수시드', '시행번호', '사진번호', '사진파일명', '반응시간_초'};
        timeText    = string(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
        csvFilePath = fullfile(saveFolder, sprintf('%s_result_%s_aborted.csv', subjectID, timeText));
        writetable(resultTable, csvFilePath, 'Encoding', 'UTF-8');
    end

    rethrow(errInfo);
end
