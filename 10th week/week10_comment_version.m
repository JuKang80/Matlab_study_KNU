%% =========================================================================
% [10주차 과제 완성본 + 학습용 상세 해설]
% 1. images/ 폴더에 원하는 사진 5장(또는 그 이상) 준비
% 2. 첫 화면에 사진 목록을 Visual Search처럼 원형으로 제시 (개수/해상도 무관)
% 3. SPACE 키를 누르면 랜덤한 순서로 1장씩 제시 (+ 응시점, 반응시간, CSV 저장)
% =========================================================================

%% [Part 1] 기본 세팅 및 Windows 초기화
% [역할] 이전 실행에서 남은 변수, 창, PTB 화면을 모두 비우고 시작합니다.
% [Why] 이전 창/변수가 남아 있으면 메모리 충돌이나 화면 먹통이 생길 수 있습니다.
clear;
clc;
close all;
sca;

subjectID   = 'S01'; % [Why] 피험자마다 결과 CSV 파일명이 덮어씌워지지 않도록 구분
isDebugMode = true;  % [Why] 개발 중엔 Sync 검사 완화(true), 본 실험만 엄격 검사(false)

% [역할] 난수 생성기를 현재 시각으로 섞은 뒤, 그 시드 정보(seedInfo)를 저장합니다.
% [Why] MATLAB은 재실행마다 난수가 0번 시드로 고정됩니다.
%       주의: seedInfo = rng('shuffle')는 셔플 '이전' 상태를 반환하므로 반드시 두 줄로 나눕니다.
%       나중에 CSV에 기록된 seedInfo.Seed로 rng(시드값)을 호출하면 같은 순서를 100% 재현할 수 있습니다.
rng('shuffle');
seedInfo = rng;

% [역할] Windows 환경에서 디버그/본 실험 Sync 검사 강도 설정
if isDebugMode
    Screen('Preference', 'SkipSyncTests', 1); % 프레임 동기화 경고 완화 (테스트용)
else
    Screen('Preference', 'SkipSyncTests', 0); % 정밀 타이밍 검증 (본 실험용)
end

% [역할] 키보드 이름 통일(UnifyKeyNames) + 익숙한 0~255 색상 체계 유지
% [Why] PsychDefaultSetup(2)는 색상이 0~1 소수로 바뀌므로 1을 사용합니다.
PsychDefaultSetup(1);

try
    % ---------------------------------------------------------------------
    % 1-1. 모니터 선택 및 기본 색상 정의
    % [Why] max(screens)는 보조 모니터가 연결된 경우 실험용 외부 모니터를 우선 선택합니다.
    %       배경을 회색(gray = white/2)으로 두면 흰색/검은색보다 눈부심과 잔상이 줄어듭니다.
    % ---------------------------------------------------------------------
    screens      = Screen('Screens');
    screenNumber = max(screens);
    white        = WhiteIndex(screenNumber);
    black        = BlackIndex(screenNumber);
    gray         = white / 2;

    % ---------------------------------------------------------------------
    % 1-2. 실험 창 열기 및 그래픽/커서 설정
    % [Why] 알파블렌딩(GL_SRC_ALPHA)을 켜야 PNG 투명 배경이나 선이 부드럽게 그려집니다.
    %       HideCursor로 실험 중 마우스 커서(시선 방해 요인)를 숨깁니다.
    % ---------------------------------------------------------------------
    [window, windowRect] = Screen('OpenWindow', screenNumber, gray);
    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');
    Screen('TextSize', window, 24);
    HideCursor;

    % ---------------------------------------------------------------------
    % 1-3. 화면 해상도, 중앙 좌표, 1프레임 시간(frameTime) 추출
    % [Why] 픽셀 숫자를 하드코딩하지 않고 windowRect에서 구해야 어떤 모니터에서도 정중앙이 맞습니다.
    %       frameTime(예: 60Hz면 약 0.0167초)은 예약 Flip 타이밍 오차를 반 프레임 줄이는 데 씁니다.
    % ---------------------------------------------------------------------
    screenWidth  = windowRect(3);
    screenHeight = windowRect(4);
    [centerX, centerY] = RectCenter(windowRect);
    frameTime = Screen('GetFlipInterval', window);

    %% [Part 2] 경로 설정 -> 사진 사전 로딩 -> 실험/기록 변수 준비
    % ---------------------------------------------------------------------
    % 2-1. 스크립트 기준 경로 설정 및 data 폴더 생성
    % [Why] mfilename('fullpath')로 현재 .m 파일이 있는 폴더를 찾으면
    %       MATLAB의 현재 작업 폴더(pwd)가 다른 곳이어도 images/data 폴더를 정확히 찾습니다.
    %       실행 블록(F9)으로만 실행할 때는 빈 문자열이 나오므로 pwd로 보완합니다.
    % ---------------------------------------------------------------------
    scriptFolder = fileparts(mfilename('fullpath'));
    if isempty(scriptFolder)
        scriptFolder = pwd;
    end
    imageFolder = fullfile(scriptFolder, 'images');
    saveFolder  = fullfile(scriptFolder, 'data');
    if ~isfolder(saveFolder)
        mkdir(saveFolder);
    end

    % ---------------------------------------------------------------------
    % 2-2. 사진 폴더 스캔 및 GPU 텍스처 사전 로딩 (Pre-load)
    % [Why] 1) dir()는 세로 열 벡터를 반환하므로 세미콜론(;)으로 세로 결합해야 합니다.
    %          (쉼표 , 로 가로 결합하면 확장자별 파일 수가 다를 때 에러가 납니다)
    %       2) 루프 안에서 매번 imread()로 디스크를 읽으면 프레임이 밀리므로,
    %          실험 시작 전 모든 사진을 한 번에 Screen('MakeTexture')로 올려둡니다.
    % ---------------------------------------------------------------------
    imageFiles = [dir(fullfile(imageFolder, '*.png')); ...
                  dir(fullfile(imageFolder, '*.jpg')); ...
                  dir(fullfile(imageFolder, '*.jpeg'))];
    if isempty(imageFiles)
        error('images 폴더에 사진이 없습니다: %s', imageFolder);
    end

    [~, sortOrder] = sort({imageFiles.name}); % OS마다 파일 순서가 달라도 이름순으로 고정
    imageFiles = imageFiles(sortOrder);
    imageCount = length(imageFiles);

    imageTextures = zeros(1, imageCount);
    imageSizes    = zeros(imageCount, 2); % 각 사진의 원본 [높이, 너비] 저장 (비율 계산용)
    imageNames    = cell(1, imageCount);  % CSV 기록용 파일명 저장
    for i = 1:imageCount
        imageNames{i}    = imageFiles(i).name;
        imageData        = imread(fullfile(imageFolder, imageFiles(i).name));
        imageSizes(i, :) = [size(imageData, 1), size(imageData, 2)];
        imageTextures(i) = Screen('MakeTexture', window, imageData);
    end

    % ---------------------------------------------------------------------
    % 2-3. 랜덤 제시 순서, 키 이름, 응시점, 결과 구조체 준비
    % [Why] randperm(imageCount)는 1~imageCount를 중복 없이 섞어주므로 모든 사진이 1번씩 나옵니다.
    %       trialResults = struct([])는 이름표가 붙은 빈 표로, 열 순서 실수를 방지합니다.
    % ---------------------------------------------------------------------
    totalTrials   = imageCount;
    randomOrder   = randperm(imageCount);
    spaceKey      = KbName('space');
    escKey        = KbName('ESCAPE');
    fixationCross = [-15, 15, 0, 0; 0, 0, -15, 15]; % 중앙(+) 십자선 좌표
    trialResults  = struct([]);

    % 실험 시작 전 눌려 있던 키 잔여 입력 방지
    KbReleaseWait;

    %% [Part 3] 첫 화면: Visual Search 원형 배치 & 키 입력 대기
    % [역할] 사진 개수가 몇 장이든 화면 안에 겹치지 않게 원형으로 배치해 보여줍니다.
    % [Why]
    %   1) circleRadius = min(screenWidth, screenHeight) * 0.28
    %      -> 화면 짧은 변의 28%로 반지름을 잡으면 6시 방향 사진도 아래 안내 문구와 안 겹칩니다.
    %   2) spacePerImage = (2 * pi * circleRadius) / imageCount
    %      -> 원 둘레를 사진 개수로 나눈 간격의 65% 이하로 최대 썸네일 크기(maxThumbSize)를 제한해
    %         사진이 5장이든 20장이든 서로 겹치지 않게 합니다. (적은 장수일 때는 화면 18% 상한)
    %   3) angleRad = (i - 1) * (2 * pi / imageCount) - pi / 2
    %      -> -pi/2(12시 방향)부터 시계방향으로 균등 각도를 배치합니다.
    %   4) scaleRatio = min(maxThumbSize / origWidth, maxThumbSize / origHeight)
    %      -> 가로/세로 배율 중 '더 작은 쪽'을 곱해야 어떤 해상도/비율 사진도 찌그러지지 않습니다.
    Screen('FillRect', window, gray);

    circleRadius  = min(screenWidth, screenHeight) * 0.28;
    spacePerImage = (2 * pi * circleRadius) / imageCount;
    maxThumbSize  = min(floor(min(screenWidth, screenHeight) * 0.18), floor(spacePerImage * 0.65));

    for i = 1:imageCount
        angleRad = (i - 1) * (2 * pi / imageCount) - pi / 2;
        imageX   = centerX + circleRadius * cos(angleRad);
        imageY   = centerY + circleRadius * sin(angleRad);

        origHeight = imageSizes(i, 1);
        origWidth  = imageSizes(i, 2);
        scaleRatio = min(maxThumbSize / origWidth, maxThumbSize / origHeight);
        targetBox  = CenterRectOnPoint([0, 0, origWidth * scaleRatio, origHeight * scaleRatio], imageX, imageY);
        Screen('DrawTexture', window, imageTextures(i), [], targetBox);
    end

    DrawFormattedText(window, 'Press SPACE to start (ESC to exit)', ...
        'center', round(screenHeight * 0.93), white);
    Screen('Flip', window); % 모든 사진을 그린 뒤 한 번에 화면 출력

    % SPACE / ESC만 허용하고 키가 눌릴 때까지 대기
    RestrictKeysForKbCheck([spaceKey, escKey]);
    while true
        [~, ~, keyCode] = KbCheck;
        if keyCode(escKey)
            error('사용자에 의해 중단되었습니다.');
        end
        if keyCode(spaceKey)
            KbReleaseWait; % 손을 뗄 때까지 기다려 다음 시행으로 입력이 넘어가지 않게 함
            break;
        end
    end
    RestrictKeysForKbCheck([]);

    %% [Part 4] 메인 실험 루프: 랜덤 순서로 1장씩 제시 & 반응시간 기록
    % [역할] 응시점(0.5초) -> 랜덤 순서 사진 1장 제시 -> SPACE 입력 시 다음 사진으로 전환
    maxSingleWidth  = screenWidth * 0.65;
    maxSingleHeight = screenHeight * 0.65;

    for trial = 1:totalTrials
        KbReleaseWait;
        currentImageIdx = randomOrder(trial); % 미리 섞어둔 순서표에서 이번 시행의 사진 번호 추출

        % 1. 응시점(+) 제시 (0.5초)
        % [Why] 다음 사진이 나오기 전 시선을 중앙으로 모아주는 인지실험 표준 절차입니다.
        Screen('FillRect', window, gray);
        Screen('DrawLines', window, fixationCross, 3, white, [centerX, centerY]);
        fixStartTime = Screen('Flip', window);

        % 2. 사진 1장 중앙 제시 및 예약 Flip
        % [Why] fixStartTime + 0.5 - 0.5*frameTime으로 예약하면 정확히 0.5초 후 다음 화면 갱신에 딱 맞춰 뜹니다.
        %       imageStartTime은 실제로 화면에 사진이 뜬 정확한 시각입니다.
        origHeight = imageSizes(currentImageIdx, 1);
        origWidth  = imageSizes(currentImageIdx, 2);
        scaleRatio = min(maxSingleWidth / origWidth, maxSingleHeight / origHeight);
        targetBox  = CenterRectOnPoint([0, 0, origWidth * scaleRatio, origHeight * scaleRatio], centerX, centerY);

        Screen('FillRect', window, gray);
        Screen('DrawTexture', window, imageTextures(currentImageIdx), [], targetBox);
        DrawFormattedText(window, sprintf('%d / %d - Press SPACE for next (ESC to exit)', trial, totalTrials), ...
            'center', round(screenHeight * 0.90), white);
        imageStartTime = Screen('Flip', window, fixStartTime + 0.5 - 0.5 * frameTime);

        % 3. 키 입력 대기 및 반응시간(reactionTime) 측정
        % [Why] 이 루프 안에 WaitSecs를 넣으면 키 입력 감지가 늦어져 반응시간이 부정확해지므로 넣지 않습니다.
        RestrictKeysForKbCheck([spaceKey, escKey]);
        while true
            [~, keyPressTime, keyCode] = KbCheck;
            if keyCode(escKey)
                error('사용자에 의해 중단되었습니다.');
            end
            if keyCode(spaceKey)
                reactionTime = keyPressTime - imageStartTime; % 반응시간 = 키가 눌린 시각 - 사진이 실제로 뜬 시각
                KbReleaseWait;
                break;
            end
        end
        RestrictKeysForKbCheck([]);

        % 4. 시행 결과 1행 기록 (한글 필드명 = CSV 열 이름)
        trialResults(trial).피험자ID   = string(subjectID);
        trialResults(trial).난수시드   = seedInfo.Seed;
        trialResults(trial).시행번호   = trial;
        trialResults(trial).사진번호   = currentImageIdx;
        trialResults(trial).사진파일명 = string(imageNames{currentImageIdx});
        trialResults(trial).반응시간_초 = reactionTime;
    end

    %% [Part 5] 종료 안내 화면 & 정상 결과 저장 & 자원 해제
    % [역할] 2초간 종료 안내를 보여준 뒤, 기록한 결과를 UTF-8 CSV로 저장하고 창을 닫습니다.
    Screen('FillRect', window, gray);
    DrawFormattedText(window, 'Experiment Finished! Thank you.', 'center', 'center', white);
    endScreenTime = Screen('Flip', window);
    Screen('FillRect', window, gray);
    Screen('Flip', window, endScreenTime + 2.0 - 0.5 * frameTime);

    if ~isempty(trialResults)
        % [Why] 'AsArray', true를 넣어야 1시행만 기록되어도 table 변환 에러가 나지 않습니다.
        %       'Encoding', 'UTF-8'은 엑셀 등에서 한글 열 이름이 깨지지 않게 합니다.
        resultTable = struct2table(trialResults, 'AsArray', true);
        timeText    = string(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
        csvFilePath = fullfile(saveFolder, sprintf('%s_result_%s.csv', subjectID, timeText));
        writetable(resultTable, csvFilePath, 'Encoding', 'UTF-8');
    end

    % 키 잠금, 파일 핸들, PTB 창, 마우스 커서 원복
    RestrictKeysForKbCheck([]);
    fclose('all');
    sca;
    ShowCursor;

catch errInfo
    % [Why] 에러가 나거나 ESC로 중단되면 저장보다 먼저 화면/커서/키 잠금을 복구해야
    %       화면이 까만 채로 멈추지 않고 MATLAB 명령 창을 바로 쓸 수 있습니다.
    RestrictKeysForKbCheck([]);
    fclose('all');
    sca;
    ShowCursor;

    % [Why] 실험 도중 ESC로 끊더라도 그때까지 모은 데이터(trialResults)가 유실되지 않게
    %       '_aborted.csv' 이름으로 안전하게 저장합니다.
    if exist('trialResults', 'var') && ~isempty(trialResults)
        resultTable = struct2table(trialResults, 'AsArray', true);
        timeText    = string(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
        csvFilePath = fullfile(saveFolder, sprintf('%s_result_%s_aborted.csv', subjectID, timeText));
        writetable(resultTable, csvFilePath, 'Encoding', 'UTF-8');
    end

    rethrow(errInfo);
end
