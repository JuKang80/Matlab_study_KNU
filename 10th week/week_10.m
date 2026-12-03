% 1. 본인이 원하는 사진 5장을 준비해주세요.
% 2. 첫 화면에 사진 목록 5장을 보여주세요.
% 3. 키보드를 누르면 1장씩 랜덤한 순서로 보여주세요.

% 기본설정 
clear;
clc;
close all;
sca;

% 참가자 번호 기록
subjectID   = 'S01';
Screen('Preference', 'SkipSyncTests', 1);

rng('shuffle'); % 매트랩은 종료 후 시작시 같은 난수번호를 가진다. 그것에 의해 동일하게 랜덤하지만 같은 순서를 가질 수 있다. 섞어서 그것을 방지한다. 
seedInfo = rng; % 혹시 재현을 위해서 필요할까 섞어진 난수번호를 저장한다. 

PsychDefaultSetup(1);

try
    % 스크린 번호와 색 지정
    screens      = Screen('Screens');
    screenNumber = max(screens);
    white        = WhiteIndex(screenNumber);
    gray         = white / 2;

    % 기타 설정
    [window, windowRect] = Screen('OpenWindow', screenNumber, gray);
    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');
    Screen('TextSize', window, 24);
    HideCursor; % 커서 없앰

    % 모니터에 대한 정보 가져옴 
    screenWidth  = windowRect(3);
    screenHeight = windowRect(4);
    [centerX, centerY] = RectCenter(windowRect);
    frameTime = Screen('GetFlipInterval', window); % 1프레임당 시간 가져옴

    % 파일 경로 관련 
    imageFolder = 'images'; % 사진이 들어있는 폴더 경로 
    saveFolder  = 'data'; % 데이터가 들어있는 폴더 경로 
    if ~isfolder(saveFolder) % data 폴더가 없으면 새로 만들기 
        mkdir(saveFolder);
    end

    imageFiles = [dir(fullfile(imageFolder, '*.png')); dir(fullfile(imageFolder, '*.jpg')); dir(fullfile(imageFolder, '*.jpeg'))];
    % 이미지 파일 3가지 확장자 전부 스캔하여 저장한다. 
    if isempty(imageFiles) 
        error('images 폴더에 사진이 없습니다: %s', imageFolder); % 만약 사진이 없다면 error로 알린다. 
    end

    [~, sortOrder] = sort({imageFiles.name});  % 파일명을 알파벳/숫자순 정렬
    imageFiles = imageFiles(sortOrder); % 정렬된 순서대로 목록 재배치한다. 
    imageCount = length(imageFiles); % 불러온 사진의 개수를 저장한다. 

    for i = 1:imageCount % 이미지 개수만큼 미리 GPU에 올린다. 
        imageNames{i} = imageFiles(i).name; % csv 기록용 파일명 저장 
        imageData     = imread(fullfile(imageFolder, imageFiles(i).name)); % i번째 순서에서 i번째 파일 이름을 이미지 행렬로 읽음
        [origHeight, origWidth, ~] = size(imageData); % imageData의 세로 길이(높이)와 가로 길이(너비)를 구해서 각각 변수에 저장하는 코드. 마지막 RGB값은 필요없음
        minSide   = min(origHeight, origWidth); % 가로·세로 중 짧은 변을 기준으로 삼는다.
        startY    = floor((origHeight - minSide) / 2) + 1; % 정중앙 크롭 시작 Y좌표
        startX    = floor((origWidth  - minSide) / 2) + 1; % 정중앙 크롭 시작 X좌표
        imageData = imageData(startY : startY + minSide - 1, startX : startX + minSide - 1, :);
        imageTextures(i) = Screen('MakeTexture', window, imageData); % GPU가 일하기 쉽게 imageData를 변환해주는 코드이다. 
    end 

    randomOrder   = randperm(imageCount); % 랜덤하게 하는데 randperm으로 중복없이. 
    spaceKey      = KbName('space'); % 키보드 입력 
    escKey        = KbName('ESCAPE'); % 키보드 입력 
    fixationCross = [-15, 15, 0, 0; 0, 0, -15, 15]; % 고정점 미리 만들기
    trialResults  = struct([]); % struct([])는 크기가 0x0인 행렬을 만든다. 여기에 차곡차곡 쌓을 것이다. 

    KbReleaseWait; % 혹시 모를 키보드 입력 방지 

    %% [Part 3] 첫 화면: 원형 배치(Visual Search)
    Screen('FillRect', window, gray); % 백버퍼에 화면 회색으로 채운다. 

    circleRadius = min(screenWidth, screenHeight) * 0.28; % 화면의 짧은 변으로 반지름을 설정한다. (밖으로 사진 안삐져나가게 하기위함) 
    spacePerImage = (2 * pi * circleRadius) / imageCount; % 원의 전체 둘레를 이미지 개수(imageCount)로 나누어, 이미지 1개당 할당된 길이(공간)를 구한다. 
    thumbSize = min(floor(min(screenWidth, screenHeight) * 0.18), floor(spacePerImage * 0.65));
    % 둘 중 작은것을 선택해야 하는데, 첫번째는 화면 높이의 18%보다 높아지지 않게 하고, 
    % 두번째는 spacePerImage의 65%만 쓰라는 것으로, spacePerImage는 한 이미지 당 할당된 공간이다. 
    % 사진을 많이 넣게 되었을때 겹치지 않게 하기 위함이다. 
    % 사진이 적으면 적당히 크기가 유지되게 하고, 사진이 많으면 겹쳐지는 것을 막기 위함이다. 

    angles = linspace(0, 360, imageCount + 1); % 0도부터 한 바퀴인 360도까지 똑같은 간격으로 나눈다. 
    angles(end) = []; % 0도와 360도는 같기 때문에 배열의 제일 마지막 부분은 없앤다. 
    imageX = centerX + circleRadius * cosd(angles); 
    % circleRadius * cosd(angles)는 중심에서 가로(오른쪽/왼쪽)로 얼마나 떨어져 있는지 계산한다. 
    % cosd는 도(Degree) 단위를 바로 계산해 준다. 
    imageY  = centerY + circleRadius * sind(angles);
    % circleRadius * sind(angles)는 중심에서 세로(위쪽/아래쪽)로 얼마나 떨어져 있는지 계산한다. 


    for i = 1:imageCount
        targetBox = CenterRectOnPoint([0, 0, thumbSize, thumbSize], imageX(i), imageY(i));
        % 가로, 세로 크기가 thumbSize인 정사각형 틀([0, 0, thumbSize, thumbSize])을 만들어서, 
        % 그 정중앙이 (imageX(i), imageY(i)) 위치에 딱 오도록 사각형 좌표([왼쪽, 위, 오른쪽, 아래])를 계산해 targetBox에 담는다. 

        Screen('DrawTexture', window, imageTextures(i), [], targetBox);
        % 미리 만들어 둔 i번째 이미지(imageTextures(i))를 방금 계산한 targetBox 위치와 크기에 맞춰 그린다. 
        % (중간의 []는 원본 이미지 전체를 자르지 않고 다 쓰겠다는 뜻이다.)
        % [] (sourceRect): 원본 이미지에서 잘라낼 영역을 지정한다. 빈 대괄호([])를 넣으면 원본 이미지 전체를 사용하겠다는 의미이다.
    end

    DrawFormattedText(window, 'Press SPACE to start (ESC to exit)', 'center', round(screenHeight * 0.93), white);
    % 화면 아래쪽에다가 (93% 정도) 글자를 그려보았다. 
    Screen('Flip', window);
    % flip하여 제시한다. 

    waitForSpace(spaceKey, escKey);
    % 코드가 너무 길어지는 것 같아서 로컬 함수로 제일 밑에 반복되는 부분을 처리했다. 

    % 랜덤하게 한장씩 제시
    singleSize = round(min(screenWidth, screenHeight) * 0.60); % 화면의 가로 세로 중 짧은것을 구하여 60%만 사용한다. 
    % round로 반올림하여 정수를 사용한다. 
    singleBox  = CenterRectOnPoint([0, 0, singleSize, singleSize], centerX, centerY); 
    % 가로 세로가 singleSize인 박스를 만들어 이 박스의 정중앙이 화면의 중앙에 오게 만든다(centerX, centerY). 

    for trial = 1:imageCount
        KbReleaseWait; % 이전에 스페이스바 꾹 누르는거 방지했다. 
        currentImageIdx = randomOrder(trial);
        % 미리 섞어둔 무작위 순서 배열(randomOrder)에서 현재 trial 번째에 보여줄 이미지 번호를 꺼낸다. 
        Screen('FillRect', window, gray);
        % 화면 회색으로 채운다. 
        Screen('DrawLines', window, fixationCross, 3, white, [centerX, centerY]);
        % 고정점을 그린다. 선의 굵기는 3px로 설정했다. 
        fixStartTime = Screen('Flip', window);
        % 응시점이 화면에 나타난 시각을 기록한다. 

        Screen('FillRect', window, gray);
        % 다시 회색으로 채운다. 
        Screen('DrawTexture', window, imageTextures(currentImageIdx), [], singleBox);
        % 무작위 순서로 뽑힌 이번 차례의 이미지를 화면 정중앙(singleBox 위치, 크기)에 그린다. []처리한 것은 원본에서 얼마나 자를지이다. 안잘랐다. 
        DrawFormattedText(window, sprintf('%d / %d - Press SPACE for next (ESC to exit)', trial, imageCount), 'center', round(screenHeight * 0.90), white);
        % 화면 하단(세로 90% 위치) 가운데에 현재 진행 상황(예: 1 / 20)과 안내 문구를 흰색으로 적는다.
        imageStartTime = Screen('Flip', window, fixStartTime + 0.5 - 0.5 * frameTime);
        % 응시점이 뜬 시각(fixStartTime)으로부터 0.5초 뒤에 위에서 그린 그림과 글씨를 모니터에 띄우고, 실제 표시된 시각을 기록한다.

        keyPressTime = waitForSpace(spaceKey, escKey);
        % 참가자가 스페이스바(다음) 또는 ESC(종료)를 누를 때까지 기다렸다가, 키를 누른 정확한 시각을 기록한다.
        reactionTime = keyPressTime - imageStartTime;
        % RT는 키를 누른 시간에서 이미지가 시작된 시간을 빼서 계산했다. 

        trialResults(trial).subjectID    = string(subjectID); % 현재 시행(trial) 결과 칸에 참가자 고유 ID를 저장한다.
        trialResults(trial).randSeed     = seedInfo.Seed; % 나중에 무작위 순서를 똑같이 재현할 수 있도록 난수 시드 번호를 저장한다.
        trialResults(trial).trialNum     = trial; % 몇 번째 시행인지(진행 순서 번호)를 저장한다.
        trialResults(trial).imageNum     = currentImageIdx; % 이번에 제시된 이미지의 원래 인덱스(고유 번호)를 저장한다.
        trialResults(trial).imageName    = string(imageNames{currentImageIdx}); % 이번에 제시된 이미지의 파일 이름을 문자열로 저장한다.
        trialResults(trial).reactionTime = reactionTime; % 위에서 계산한 참가자의 반응시간(RT)을 저장한다.
    end

    Screen('FillRect', window, gray); % 화면을 회색으로 채운다. 
    DrawFormattedText(window, 'Experiment Finished! Thank you.', 'center', 'center', white); % 실험 종료를 알린다. 
    Screen('Flip', window); % 그려진걸 프론트버퍼로 보낸다. 
    WaitSecs(1.5); % ifi를 쓰지 않은 이유는 여기부턴 시간측정을 안하기 때문이다. 그래서 rough하게 1.5초 동안 나타나게 했다. 

    saveCsv(trialResults, saveFolder, subjectID, '');
    % trialResults는 계속 루프를 돌며 저장이 된 배열이다. 
    % saveFolder는 데이터를 저장할 파일 경로이다. 
    % subjectID는 참가자 번호이다. 
    % 기본 파일 명으로 저장하기 위해 ''를 넣었다. 

    RestrictKeysForKbCheck([]); % 키 제한한 것을 해제했다. 
    fclose('all'); % 열려있는 모든 파일을 닫는다. 
    sca; % 열려 있는 Psychtoolbox 전체 화면 창과 텍스처 메모리를 모두 닫는다.
    ShowCursor; % 실험 중 숨겨두었던 마우스 커서를 화면에 다시 보이게 한다.

catch errInfo % 실험 실행 중 에러가 나거나 ESC 키로 중단되면 이곳으로 즉시 점프한다. (에러 정보는 errInfo에 담김)
    RestrictKeysForKbCheck([]); % 키보드 키 제한을 해제한다.
    fclose('all'); % 열려 있던 모든 파일을 안전하게 닫는다.
    sca; % Psychtoolbox 전체 화면 창을 닫고 원래 화면으로 돌아간다.
    ShowCursor; % 실험 중 숨겨두었던 마우스 커서를 화면에 다시 보이게 한다.

    if exist('trialResults', 'var') % 에러 발생 시점까지 기록된 결과 변수('trialResults')가 메모리(작업 공간)에 있는지 확인한다. 
        saveCsv(trialResults, saveFolder, subjectID, '_aborted');
        % 그때까지 누적된 데이터를 saveCsv를 통해 CSV 파일로 저장한다. 
        % 정상적으로 완료된 데이터와의 구분을 위해 파일명 끝에 '_aborted'(중단됨) 꼬리표를 붙여 구분한다. 
    end

    rethrow(errInfo); % 매트랩 명령창에 에러를 출력한다. 
end

% [로컬 함수] 중복 키 대기 & CSV 저장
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
    if isempty(trialResults) % 만약 기록된 시행 결과가 하나도 없다면(비어 있다면) 빈 파일을 만들지 않고 함수를 즉시 종료한다. 에러 방지 위함이다. 
        return;
    end
    resultTable = struct2table(trialResults, 'AsArray', true); % 구조체 배열을 표(table)로 변환한다. ('AsArray', true는 1행이어도 표 형태 유지)
    resultTable.Properties.VariableNames = {'피험자ID', '난수시드', '시행번호', '사진번호', '사진파일명', '반응시간_초'};
    % CSV 파일 맨 윗줄에 들어갈 각 열의 이름을 한글로 지정했다.

    timeText    = string(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
    % 파일명이 겹쳐서 덮어써지는 것을 막기 위해 '년월일_시분초' 형태의 타임스탬프를 만든다.

    csvFilePath = fullfile(saveFolder, sprintf('%s_result_%s%s.csv', subjectID, timeText, suffix));
    % 폴더 경로(saveFolder)와 조합된 파일명을 OS에 맞춰 합친다.
    
    writetable(resultTable, csvFilePath, 'Encoding', 'UTF-8');
    % 엑셀에서 한글이 깨지지 않도록 파일 맨 앞에 UTF-8 BOM(3바이트) 추가
    fid = fopen(csvFilePath, 'r');
    rawBytes = fread(fid, '*uint8');
    fclose(fid);
    fid = fopen(csvFilePath, 'w');
    fwrite(fid, [239, 187, 191], 'uint8');
    fwrite(fid, rawBytes, 'uint8');
    fclose(fid);
end