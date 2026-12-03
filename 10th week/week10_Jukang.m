 % 1. 본인이 원하는 사진 5장을 준비해주세요.
% 2. 첫 화면에 사진 목록 5장을 보여주세요.
% 3. 키보드를 누르면 1장씩 랜덤한 순서로 보여주세요.

%% 1. 초기 설정
clear;
clc;
close all;
sca;

subjectID = 'S01';

rng('shuffle');
seedInfo = rng;

Screen('Preference', 'SkipSyncTests', 1);

PsychDefaultSetup(1);

try
    screens = Screen('Screens');
    screenNumber = max(screens);
    white = WhiteIndex(screenNumber);
    gray = white / 2;

    [window, windowRect] = Screen('OpenWindow', screenNumber, gray);

    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');
    Screen('TextSize', window, 24);
    HideCursor;

    screenWidth = windowRect(3);
    screenHeight = windowRect(4);
    [centerX, centerY] = RectCenter(windowRect);
    frameTime = Screen('GetFlipInterval', window);

    %% 2. 사진 불러오기 및 정중앙 자를 영역 계산
    imageFolder = 'images';
    saveFolder = 'data';
    if ~isfolder(saveFolder)
        mkdir(saveFolder);
    end

    imageFiles = [dir(fullfile(imageFolder, '*.png')); dir(fullfile(imageFolder, '*.jpg')); dir(fullfile(imageFolder, '*.jpeg'))];
    if isempty(imageFiles)
        error('images 폴더에 사진이 없습니다: %s', imageFolder);
    end

    [~, sortOrder] = sort({imageFiles.name}); % 오름차순 정리
    imageFiles = imageFiles(sortOrder); % 정렬된 순서대로 목록 재배치
    imageCount = length(imageFiles); % 불러온 사진 총 개수

    for i = 1:imageCount
        imageNames{i} = imageFiles(i).name; % 이름 저장
        imageData = imread(fullfile(imageFolder, imageFiles(i).name)); % 루프 밖 이미지 읽기
        [origHeight, origWidth, ~] = size(imageData); % 세로, 가로 저장. 색은 저장안함
        minSide = min(origHeight, origWidth); % 가로와 세로 중 더 짧은걸 사용
        cropBox(i, :) = CenterRectOnPoint([0, 0, minSide, minSide], origWidth / 2, origHeight / 2); % 정사각형 만들고 사진을 지정한 좌표로 오게 만들었다. 
        imageTextures(i) = Screen('MakeTexture', window, imageData); % GPU가 인식 가능한 것으로 변경하여 올린다. 
    end

    randomOrder = randperm(imageCount); % 중복없이 무작위 섞기
    spaceKey = KbName('space');
    escKey = KbName('ESCAPE');
    fixationCross = [-15, 15, 0, 0; 0, 0, -15, 15];
    trialResults = struct([]); % 결과 기록용

    KbReleaseWait;

    %% 3. 첫 화면: 원형 목록 제시 및 키 입력 대기
    Screen('FillRect', window, gray);

    circleRadius = min(screenWidth, screenHeight) * 0.28; % 짧은 변의 28%를 반지름 (사진이 배치될 가상 원)
    spacePerImage = (2 * pi * circleRadius) / imageCount; % 원 둘레를 사진수로 나눈 1장당 할당된 공간
    thumbSize = min(floor(min(screenWidth, screenHeight) * 0.18), floor(spacePerImage * 0.65));
    % 모든 사진이 쓸 정사각형 한 변의 크기

    angles = linspace(0, 360, imageCount + 1); % 동일한 간격으로 등분하기 위해 양끝점을 포함시킴/ 
    angles(end) = []; % 0과 360도는 같기 때문에 마지막을 버림 
    imageX = centerX + circleRadius * cosd(angles); % cosd를 통해 가로축 방향으로 얼마나 떨어져 있는지 비율 나타낸다. 
    imageY = centerY + circleRadius * sind(angles); % sind를 통해 세로축 방향으로 얼마나 떨어져 있는지 비율 나타낸다. 

    for i = 1:imageCount
        targetBox = CenterRectOnPoint([0, 0, thumbSize, thumbSize], imageX(i), imageY(i));
        Screen('DrawTexture', window, imageTextures(i), cropBox(i, :), targetBox);
    end

    DrawFormattedText(window, 'Press SPACE to start (ESC to exit)', 'center', round(screenHeight * 0.93), white);
    Screen('Flip', window);

    waitForSpace(spaceKey, escKey);

    %% 4. 랜덤 순서로 1장씩 제시 및 반응시간 기록
    singleSize = round(min(screenWidth, screenHeight) * 0.60); % 단독 제시에 사용할 크기. 짧은 화면 크기의 60%만 사용
    singleBox = CenterRectOnPoint([0, 0, singleSize, singleSize], centerX, centerY); % 정중앙에 고정을 했다. 

    for trial = 1:imageCount
        KbReleaseWait;
        currentImageIdx = randomOrder(trial); % 이번에 보여줄 사진 인덱스

        Screen('FillRect', window, gray);
        Screen('DrawLines', window, fixationCross, 3, white, [centerX, centerY]);
        fixStartTime = Screen('Flip', window);  % 고정점 제시 시각 기록 (기준시간)

        Screen('FillRect', window, gray);
        Screen('DrawTexture', window, imageTextures(currentImageIdx), cropBox(currentImageIdx, :), singleBox);
        DrawFormattedText(window, sprintf('%d / %d - Press SPACE for next (ESC to exit)', trial, imageCount), 'center', round(screenHeight * 0.90), white);
        imageStartTime = Screen('Flip', window, fixStartTime + 0.5 - 0.5 * frameTime); % 고정점 제시 이후 0.5초에 제시

        keyPressTime = waitForSpace(spaceKey, escKey); % 키를 누른 시간 측정
        reactionTime = keyPressTime - imageStartTime; % RT 계산식

        trialResults(trial).subjectID = string(subjectID); % 이번 시행 결과를 저장
        trialResults(trial).randSeed = seedInfo.Seed;
        trialResults(trial).trialNum = trial;
        trialResults(trial).imageNum = currentImageIdx;
        trialResults(trial).imageName = string(imageNames{currentImageIdx});
        trialResults(trial).reactionTime = reactionTime;
    end

    %% 5. 종료 및 CSV 저장
    Screen('FillRect', window, gray);
    DrawFormattedText(window, 'Experiment Finished! Thank you.', 'center', 'center', white);
    Screen('Flip', window);
    WaitSecs(1.5); % 굳이 ifi 방식 사용 안했다. 

    saveCsv(trialResults, saveFolder, subjectID, ''); % 로컬 함수로 아래에 정의한 것을 사용했다. 

    RestrictKeysForKbCheck([]);
    fclose('all');
    sca;
    ShowCursor;

catch errInfo
    RestrictKeysForKbCheck([]);
    fclose('all');
    sca;
    ShowCursor;

    if exist('trialResults', 'var') % esc를 눌러도 데이터가 기록되게 했는데, 이름을 aborted를 붙였다. 
        saveCsv(trialResults, saveFolder, subjectID, '_aborted');
    end

    rethrow(errInfo);
end

%% 로컬 함수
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
    % AsArray, true는 1행만 있어도 안전하게 표로 전환 가능하다. 
    timeText = string(datetime('now', 'Format', 'yyyyMMdd_HHmmss')); % 실행 시각을 파일 명에 넣는다. 
    csvFilePath = fullfile(saveFolder, sprintf('%s_result_%s%s.csv', subjectID, timeText, suffix));
    % 참가자 번호, 시간, suffix를 조합하여 파일 이름을 만든다. Suffix가 ''이면 텍스트가없음
    writetable(resultTable, csvFilePath);
    % csvFilePath 위치에 csv로 저장한다. 
    % resultTable의 열 이름이 csv의 첫번째 줄이 됨 
    % 한글 깨짐 현상 때문에 영어로 열 이름 지정함
end
