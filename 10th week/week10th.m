% 1. 본인이 원하는 사진 5장을 준비해주세요.
% 2. 첫 화면에 사진 목록 5장을 보여주세요.
% 3. 키보드를 누르면 1장씩 랜덤한 순서로 보여주세요.

%% [Part 1] 기본 세팅 및 Windows / Intel Mac 호환 초기화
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
    screens      = Screen('Screens');
    screenNumber = max(screens);
    white        = WhiteIndex(screenNumber);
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

    %% [Part 2] 경로, 사진 정중앙 크롭 & 사전 로딩, 실험 변수
    imageFolder = 'images';
    saveFolder  = 'data';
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

    for i = 1:imageCount
        imageNames{i} = imageFiles(i).name;
        imageData     = imread(fullfile(imageFolder, imageFiles(i).name));
        [origHeight, origWidth, ~] = size(imageData);
        minSide   = min(origHeight, origWidth);
        startY    = floor((origHeight - minSide) / 2) + 1;
        startX    = floor((origWidth  - minSide) / 2) + 1;
        imageData = imageData(startY : startY + minSide - 1, startX : startX + minSide - 1, :);
        imageTextures(i) = Screen('MakeTexture', window, imageData);
    end

    randomOrder   = randperm(imageCount);
    spaceKey      = KbName('space');
    escKey        = KbName('ESCAPE');
    fixationCross = [-15, 15, 0, 0; 0, 0, -15, 15];
    trialResults  = struct([]);

    KbReleaseWait;

    %% [Part 3] 첫 화면: 원형 배치(Visual Search)
    Screen('FillRect', window, gray);

    circleRadius  = min(screenWidth, screenHeight) * 0.28;
    spacePerImage = (2 * pi * circleRadius) / imageCount;
    thumbSize     = min(floor(min(screenWidth, screenHeight) * 0.18), floor(spacePerImage * 0.65));

    angles      = linspace(0, 360, imageCount + 1);
    angles(end) = [];
    imageX      = centerX + circleRadius * cosd(angles);
    imageY      = centerY + circleRadius * sind(angles);

    for i = 1:imageCount
        targetBox = CenterRectOnPoint([0, 0, thumbSize, thumbSize], imageX(i), imageY(i));
        Screen('DrawTexture', window, imageTextures(i), [], targetBox);
    end

    DrawFormattedText(window, 'Press SPACE to start (ESC to exit)', ...
        'center', round(screenHeight * 0.93), white);
    Screen('Flip', window);

    waitForSpace(spaceKey, escKey);

    %% [Part 4] 메인 루프: 랜덤 1장씩 제시
    singleSize = round(min(screenWidth, screenHeight) * 0.60);
    singleBox  = CenterRectOnPoint([0, 0, singleSize, singleSize], centerX, centerY);

    for trial = 1:imageCount
        KbReleaseWait;
        currentImageIdx = randomOrder(trial);

        Screen('FillRect', window, gray);
        Screen('DrawLines', window, fixationCross, 3, white, [centerX, centerY]);
        fixStartTime = Screen('Flip', window);

        Screen('FillRect', window, gray);
        Screen('DrawTexture', window, imageTextures(currentImageIdx), [], singleBox);
        DrawFormattedText(window, sprintf('%d / %d - Press SPACE for next (ESC to exit)', trial, imageCount), ...
            'center', round(screenHeight * 0.90), white);
        imageStartTime = Screen('Flip', window, fixStartTime + 0.5 - 0.5 * frameTime);

        keyPressTime = waitForSpace(spaceKey, escKey);
        reactionTime = keyPressTime - imageStartTime;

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
    Screen('Flip', window);
    WaitSecs(1.5);

    saveCsv(trialResults, saveFolder, subjectID, '');

    RestrictKeysForKbCheck([]);
    fclose('all');
    sca;
    ShowCursor;

catch errInfo
    RestrictKeysForKbCheck([]);
    fclose('all');
    sca;
    ShowCursor;

    if exist('trialResults', 'var')
        saveCsv(trialResults, saveFolder, subjectID, '_aborted');
    end

    rethrow(errInfo);
end

%% [로컬 함수] 중복 키 대기 & CSV 저장
function pressTime = waitForSpace(spaceKey, escKey)
    RestrictKeysForKbCheck([spaceKey, escKey]);
    while true
        [~, pressTime, keyCode] = KbCheck;
        if keyCode(escKey)
            error('사용자에 의해 중단되었습니다.');
        end
        if keyCode(spaceKey)
            KbReleaseWait;
            break;
        end
    end
    RestrictKeysForKbCheck([]);
end

function saveCsv(trialResults, saveFolder, subjectID, suffix)
    if isempty(trialResults)
        return;
    end
    resultTable = struct2table(trialResults, 'AsArray', true);
    resultTable.Properties.VariableNames = {'피험자ID', '난수시드', '시행번호', '사진번호', '사진파일명', '반응시간_초'};
    timeText    = string(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
    csvFilePath = fullfile(saveFolder, sprintf('%s_result_%s%s.csv', subjectID, timeText, suffix));
    writetable(resultTable, csvFilePath, 'Encoding', 'UTF-8');
end
