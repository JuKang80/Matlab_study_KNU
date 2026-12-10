clear; 
clc; 
close all; 
sca;

rng('shuffle');
seedInfo = rng; % 자극 재현성을 위해 난수 생성기 상태(시드) 기록

% OS별 환경 설정 (Intel Mac 개발용 / Windows 제출·실행용)
if ismac && strcmp(computer('arch'), 'maci64')
    % Intel Mac 전용 PTB 호환 설정 (창 모드 기본)
    Screen('Preference', 'SkipSyncTests', 2);
    Screen('Preference', 'TextRenderer', 0);
    Screen('Preference', 'VisualDebugLevel', 1);
    Screen('Preference', 'ConserveVRAM', 64);
    openWindowRect = [0, 0, 1280, 800]; % 전체 화면 테스트 시 []로 변경
    % 추가 Intel Mac 전용 설정은 여기에 작성
elseif ispc
    % Windows 전용 설정 (제출/실행 환경, 전체 화면 기본)
    Screen('Preference', 'SkipSyncTests', 1);
    openWindowRect = [];
    % 추가 Windows 전용 설정은 여기에 작성
else
    % 기타 OS(Apple Silicon Mac, Linux 등) 안전 폴백 설정
    Screen('Preference', 'SkipSyncTests', 1);
    openWindowRect = [];
end

PsychDefaultSetup(1); 

try 
    % 화면, 색 설정
    screens      = Screen('Screens');       
    screenNumber = max(screens);             
    white        = WhiteIndex(screenNumber); 
    black        = BlackIndex(screenNumber); 
    gray         = white / 2;   

    [window, windowRect] = Screen('OpenWindow', screenNumber, gray, openWindowRect); 
    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');
    Screen('TextSize', window, 24);
    HideCursor;

    screenHeight = windowRect(4); % 화면 세로 
    screenWidth = windowRect(3); % 화면 가로
    [centerX, centerY] = RectCenter(windowRect);
    centerX = round(centerX); % 정수 계산이 깔끔해 보여서 round를 통해 정수로 반올림했다. 
    centerY = round(centerY); % 정수로 반올림 

    % Masking 자극에 대한 값 설정

    stimulusSize = 400; % 목표 마스킹 원의 지름 길이
    cellSize = 8; % 개별 흑백 사각형 한 칸의 가로 길이. 4로 설정하면 더 촘촘하게 나온다.
    blackProbability = 0.5;

    % [옵션 1] 격자 칸 수 자동 반올림 (정수 칸 수 보장 및 중앙 정렬)
    % 나누어떨어지지 않으면 실제 자극 지름(actualSize)이 stimulusSize와 약간 달라질 수 있다.
    numCells = round(stimulusSize / cellSize); % 400/8 = 50칸 (가로 50칸 X 세로 50칸)
    actualSize = numCells * cellSize; % 반올림된 칸 수에 맞춘 실제 마스킹 지름
    radius = actualSize / 2; % 실제 마스킹 원 반지름
    gridLeft = centerX - radius;
    gridTop = centerY - radius;

    % [옵션 2] 인지실험용 엄격 검사 (정확한 자극 크기 강제가 필요할 때 주석 해제)
    % assert(mod(stimulusSize, cellSize) == 0, 'stimulusSize(%d)는 cellSize(%d)의 정수 배여야 합니다.', stimulusSize, cellSize);

    saveFolder = fullfile(pwd, 'images');
    if ~isfolder(saveFolder)
        mkdir(saveFolder);
    end

    spaceKey = KbName('space'); % 보고싶은만큼 보고 종료하기 위해 넣었다. 
    escKey   = KbName('ESCAPE'); % 강제종료(?) 느낌으로 넣었다. 
    % 현재 과제에선 크게 이 둘의 구분이 의미가 없을 수 있겠지만 일단 이전부터 esc 종료를 넣어왔기에 유지했다. 
    KbReleaseWait; % 시작 전 혹시 눌린 키 입력을 방지하기 위함이다. 

    Screen('FillRect', window, gray);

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
    Screen('FillRect', window, colors, rects);

    Screen('Flip', window, [], 1); % 4번째는 dontclear인데 1 넣으면 clear하지 않는다. 
    % 즉, flip 이후 백버퍼에 지워지지 않고 남아있다. 

    imgArray = Screen('GetImage', window);

    timeStamp = char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
    fileName  = sprintf('masking_stim_%s.png', timeStamp);
    savePath  = fullfile(saveFolder, fileName);
    imwrite(imgArray, savePath);

    % 실험 재현성을 위해 PNG 이미지와 동일한 타임스탬프로 난수 시드 및 자극 파라미터(반올림된 actualSize 포함)를 .mat에 함께 저장
    metaFileName = sprintf('masking_stim_%s.mat', timeStamp);
    metaSavePath = fullfile(saveFolder, metaFileName);
    save(metaSavePath, 'seedInfo', 'stimulusSize', 'actualSize', 'cellSize', 'numCells', 'blackProbability', 'fileName');

    infoText = sprintf('Saved: %s | Press SPACE or ESC to exit', fileName);
    textY    = screenHeight - 40; % 화면 하단 잘림 방지
    DrawFormattedText(window, infoText, 'center', textY, white);
    Screen('Flip', window); % 앞선 Flip에서 dontclear=1로 유지된 자극 위에 안내 문구가 함께 표시됨
    
    RestrictKeysForKbCheck([spaceKey, escKey]);
    while true
        [~, ~, keyCode] = KbCheck;
        if keyCode(spaceKey) || keyCode(escKey)
            KbReleaseWait;
            break;
        end
    end
    RestrictKeysForKbCheck([]);


    % 마지막 종료 부분에 대한 처리 
    Priority(0); % OS 프로세스 우선순위를 기본값(0)으로 원복하는 안전장치
    ShowCursor; 
    sca;
    fprintf('Masking 자극(PNG) 및 메타데이터(.mat) 저장 완료\n'); % 상세 경로와 시드 값은 .mat 파일에 기록했으므로 콘솔 출력은 간결하게 유지
catch info
    Priority(0); % OS 프로세스 우선순위를 기본값(0)으로 원복하는 안전장치
    RestrictKeysForKbCheck([]);
    ShowCursor;
    sca;
    rethrow(info);
end
