%% =========================================================================
% [10주차 과제 - Windows 전용 최소 구현]
% 1. images/ 폴더의 사진 5장을 첫 화면에 목록으로 제시
% 2. SPACE 입력 시 랜덤 순서로 1장씩 제시 (+ 응시점, RT, 난수시드 CSV 저장)
% =========================================================================

%% [Part 1] 기본 환경 초기화 및 Windows 설정
clear;
clc;
close all;
sca;

% -------------------------------------------------------------------------
% ★ [실험 실행 전 확인 항목]
% -------------------------------------------------------------------------
subjectID   = 'S01'; % 피험자 ID (CSV 파일명 및 데이터 열에 자동 기록)
isDebugMode = true;  % true: 디버깅(Sync 생략) / false: 본 실험(Sync 검사)

% [난수 시드 초기화] 셔플 후 현재 시드/상태(s)를 저장해야 추후 동일 순서 재현 가능
% (주의: s = rng('shuffle')는 셔플 '이전' 상태를 반환하므로 두 줄로 나누어 저장)
rng('shuffle');
s = rng;

% [Windows 설정]
if isDebugMode
    Screen('Preference', 'SkipSyncTests', 1);
else
    Screen('Preference', 'SkipSyncTests', 0);
end

% PTB 기본 환경 초기화 (키보드 명칭 통일, 0~255 색상 체계 유지)
PsychDefaultSetup(1);

try
    % ---------------------------------------------------------------------
    % 1-1. 모니터 번호 및 기본 색상값 정의
    % ---------------------------------------------------------------------
    screens      = Screen('Screens');
    screenNumber = max(screens);
    white        = WhiteIndex(screenNumber);
    black        = BlackIndex(screenNumber);
    gray         = white / 2;

    % ---------------------------------------------------------------------
    % 1-2. 실험 화면 창 열기 (Windows 전체 화면)
    % ---------------------------------------------------------------------
    [window, windowRect] = Screen('OpenWindow', screenNumber, gray);

    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA'); % 알파블렌딩
    Screen('TextSize', window, 24); % 기본 폰트 크기 설정
    HideCursor;                     % 실험 중 마우스 커서 숨기기

    % 실험 타이밍 정밀도를 위해 프로세스 우선순위 상향 (종료 시 Priority(0)로 원복)
    Priority(MaxPriority(window));

    % ---------------------------------------------------------------------
    % 1-3. 화면 해상도, 중앙 좌표 및 모니터 1프레임 시간(ifi) 추출
    % ---------------------------------------------------------------------
    screenWidth  = windowRect(3);
    screenHeight = windowRect(4);
    [centerX, centerY] = RectCenter(windowRect);
    ifi = Screen('GetFlipInterval', window); % 1프레임 갱신 간격(초)

    %% [Part 2] 실험 설정, 사진 사전 로딩, 키보드 및 결과 기록 변수 정의
    % 실행 파일 기준 경로 사용 (현재 작업 폴더가 달라도 images/data 폴더를 정확히 찾음)
    baseDir = fileparts(mfilename('fullpath'));
    if isempty(baseDir)
        baseDir = pwd;
    end

    % 사진 폴더 스캔 (jpg, jpeg, png 지원)
    imgDir = fullfile(baseDir, 'images');
    imgFiles = [dir(fullfile(imgDir, '*.png')); ...
                dir(fullfile(imgDir, '*.jpg')); ...
                dir(fullfile(imgDir, '*.jpeg'))];
    if isempty(imgFiles)
        error('images 폴더에 사진 파일이 없습니다: %s', imgDir);
    end

    % 이름순 정렬 후 최대 5장(또는 폴더 내 전체) 사전 로딩
    [~, sortIdx] = sort({imgFiles.name});
    imgFiles = imgFiles(sortIdx);
    numImgs  = length(imgFiles);

    textures = zeros(1, numImgs);
    imgSizes = zeros(numImgs, 2); % [높이, 너비]
    imgNames = cell(1, numImgs);
    for i = 1:numImgs
        imgNames{i}   = imgFiles(i).name;
        imgData       = imread(fullfile(imgDir, imgFiles(i).name));
        imgSizes(i,:) = [size(imgData, 1), size(imgData, 2)];
        textures(i)   = Screen('MakeTexture', window, imgData);
    end

    % 랜덤 제시 순서 사전 생성 (중복 없이 1~numImgs 섞기)
    totalTrials = numImgs;
    trialOrder  = randperm(numImgs);

    % 자주 쓰는 키 이름 미리 정의
    spaceKey = KbName('space');
    escKey   = KbName('ESCAPE');

    % 중앙 응시점(+) 좌표 미리 정의
    fixCoords = [-15, 15, 0, 0; 0, 0, -15, 15];

    % [패턴 2: 결과 폴더(data/) 자동 생성 및 struct 기반 기록 준비]
    dataDir = fullfile(baseDir, 'data');
    if ~isfolder(dataDir)
        mkdir(dataDir);
    end
    logData = struct([]); % 이름표(필드명)로 기록하면 열 순서 실수를 방지할 수 있음

    % 실험 시작 전 눌려 있던 키 잔여 입력 방지
    KbReleaseWait;

    %% [Part 3] 첫 화면: 사진 목록 전체 제시 및 키 입력 대기
    Screen('FillRect', window, gray);

    % 화면 너비 85% 안에 사진들을 가로 1줄로 균등 배치 (원본 비율 유지)
    gap       = round(screenWidth * 0.02);
    slotMaxW  = floor((screenWidth * 0.85 - (numImgs - 1) * gap) / numImgs);
    slotMaxH  = floor(screenHeight * 0.45);
    totalRowW = numImgs * slotMaxW + (numImgs - 1) * gap;
    startX    = centerX - totalRowW / 2;

    for i = 1:numImgs
        h = imgSizes(i, 1);
        w = imgSizes(i, 2);
        scale = min(slotMaxW / w, slotMaxH / h);
        drawW = w * scale;
        drawH = h * scale;

        slotCenterX = startX + (i - 0.5) * slotMaxW + (i - 1) * gap;
        dstRect = CenterRectOnPoint([0, 0, drawW, drawH], slotCenterX, centerY);
        Screen('DrawTexture', window, textures(i), [], dstRect);
    end

    DrawFormattedText(window, 'Press SPACE to view each image in random order (ESC to exit)', ...
        'center', round(screenHeight * 0.82), white);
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

    %% [Part 4] 메인 실험 루프 (응시점 -> 랜덤 1장 제시 & 키 입력 대기 -> 기록)
    singleMaxW = screenWidth * 0.65;
    singleMaxH = screenHeight * 0.65;

    for trial = 1:totalTrials
        KbReleaseWait; % 이전 시행 키 잔여(Carryover) 방지
        imgIdx = trialOrder(trial);

        % 1. 응시점 제시 (0.5초)
        Screen('FillRect', window, gray);
        Screen('DrawLines', window, fixCoords, 3, white, [centerX, centerY]);
        t = Screen('Flip', window);

        % 2. 랜덤 순서 사진 1장 중앙 제시 및 예약 Flip
        h = imgSizes(imgIdx, 1);
        w = imgSizes(imgIdx, 2);
        scale = min(singleMaxW / w, singleMaxH / h);
        dstRect = CenterRectOnPoint([0, 0, w * scale, h * scale], centerX, centerY);

        Screen('FillRect', window, gray);
        Screen('DrawTexture', window, textures(imgIdx), [], dstRect);
        DrawFormattedText(window, sprintf('%d / %d - Press SPACE for next (ESC to exit)', trial, totalTrials), ...
            'center', round(screenHeight * 0.88), white);
        stimOnset = Screen('Flip', window, t + 0.5 - 0.5 * ifi);

        % 3. 키 입력 대기 루프 (RT 측정 루프 안에는 WaitSecs 금지)
        RestrictKeysForKbCheck([spaceKey, escKey]);
        while true
            [~, secs, keyCode] = KbCheck;
            if keyCode(escKey)
                error('사용자에 의해 중단되었습니다.');
            end
            if keyCode(spaceKey)
                rt = secs - stimOnset; % 반응시간 = 키 입력 시각 - 자극 실제 출력 시각
                KbReleaseWait;
                break;
            end
        end
        RestrictKeysForKbCheck([]);

        % 4. 시행 결과 1행 기록 (struct 필드명 = CSV 열 이름)
        logData(trial).피험자ID   = string(subjectID);
        logData(trial).난수시드   = s.Seed;
        logData(trial).시행번호   = trial;
        logData(trial).사진번호   = imgIdx;
        logData(trial).사진파일명 = string(imgNames{imgIdx});
        logData(trial).반응시간_초 = rt;
    end

    %% [Part 5] 종료 안내 화면 (예약 Flip으로 2.0초 유지)
    Screen('FillRect', window, gray);
    DrawFormattedText(window, 'Experiment Finished! Thank you.', 'center', 'center', white);
    tEnd = Screen('Flip', window);
    Screen('FillRect', window, gray);
    Screen('Flip', window, tEnd + 2.0 - 0.5 * ifi);

    %% [Part 6] 정상 결과 저장 (data/ 폴더 + UTF-8 + 타임스탬프 덮어쓰기 방지)
    if ~isempty(logData)
        % 'AsArray', true: 1시행만 기록되어도 안전하게 표(table)로 변환
        resultTable = struct2table(logData, 'AsArray', true);
        timeStr     = string(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
        fileName    = fullfile(dataDir, sprintf('%s_result_%s.csv', subjectID, timeStr));
        writetable(resultTable, fileName, 'Encoding', 'UTF-8');
    end

    %% [Part 7] 정상 종료 및 자원 해제
    % (참고: 추후 function 기반 본 실험 코드를 작성할 때는 onCleanup으로 자동화 가능)
    RestrictKeysForKbCheck([]);
    Priority(0);
    fclose('all');
    sca;
    ShowCursor;
    disp('Experiment successfully finished');

catch info
    % [패턴 3: 실패-안전 복구] 저장보다 화면·커서·키 잠금·우선순위 복구를 무조건 먼저 실행
    RestrictKeysForKbCheck([]);
    Priority(0);
    fclose('all');
    sca;
    ShowCursor;

    % ESC 중단 또는 에러 발생 시에도 그때까지 기록된 결과 안전 저장
    if exist('logData', 'var') && ~isempty(logData)
        resultTable = struct2table(logData, 'AsArray', true);
        timeStr     = string(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
        fileName    = fullfile(dataDir, sprintf('%s_result_%s_aborted.csv', subjectID, timeStr));
        writetable(resultTable, fileName, 'Encoding', 'UTF-8');
        fprintf('중단 전까지의 결과가 저장되었습니다: %s\n', fileName);
    end

    rethrow(info);
end
