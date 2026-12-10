clear; 
clc; 
close all; 
sca;

rng('shuffle');
seedInfo = rng; 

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

    screenHeight = windowRect(4); % 화면 세로 
    screenWidth = windowRect(3); % 화면 가로
    [centerX, centerY] = RectCenter(windowRect);
    centerX = round(centerX); % 정수 계산이 깔끔해 보여서 round를 통해 정수로 반올림했다. 
    centerY = round(centerY); % 정수로 반올림 

    % Masking 자극에 대한 값 설정 

    simulusSize = 400; % 마스킹 원의 지름 길이 
    cellSize = 8; % 개별 흑백 사각형 한 칸의 가로 길이. 4로 설정하면 더 촘촘하게 나온다. 
    radius = simulusSize / 2; % 마스킹 원 반지름 
    blackProbability = 0.5; % 원 안쪽 정사각형이 검정으로 칠해질 확률이다. 
    % 반반이 되게 균형있게 보이게 하기 위해 0.5로 설정함

    gridLeft = centerX - radius; 
    gridTop = centerY - radius; 
    numCells = simulusSize / cellSize; % 400/8 = 50칸 (가로 50칸 X 세로 50칸)

    saveFolder = fullfile(pwd, 'images');
    if ~isfolder(saveFolder)
        mkdir(saveFolder);
    end

    spaceKey = KbName('space'); % 보고싶은만큼 보고 종료하기 위해 넣었다. 
    escKey   = KbName('ESCAPE'); % 이것도 종료 위해 사용한다. 
    % 현재 과제에서 하나만 있어도 되지만 이전부터 esc 종료를 넣어왔기에 유지했다. 
    KbReleaseWait; % 시작 전 혹시 눌린 키 입력을 방지하기 위함이다. 

    Screen('FillRect', window, gray); % 화면 회색으로 칠함

    [cellCos, cellRows] = meshgrid(1:numCells, 1:numCells);
    x1 = gridLeft + (cellCols - 1) * cellSize;
    y1 = gridTop + (cellRows - 1) * cellSize;
    cellCenterX = x1 + cellSize / 2; 
    cellCenterY = y1 + cellSize / 2; 
    insideMask = (cellCenterX - centerX).^2 + (cellCenterY - centerY).^2 <= radius^2; 

    cellX1 = x1(insideMask);
    cellY1 = y1(insideMask); 
    rects = [cellX1(:)',  cellY1(:)'; cellX1(:)' + cellSize; cellY1(:)' + cellSize];

    cellColors = white * ones(numCells);
    blackMask = insideMask & (rand(numCells) < blackProb);
    cellColors(blackMask) = black;
    colors = repmat(cellColors(insideMask)', 3, 1);
    Screen('FillRect', window, colors, rects);

    Screen('Flip', window, [], 1); % 4번째는 dontclear인데 1 넣으면 clear하지 않는다. 
    % 즉, flip 이후 백버퍼에 지워지지 않고 남아있다. 

    imgArray = Screen('GetImage', window); % 모니터에 보이는 화면을 이미지 행렬로 캡쳐한다. 
    % 바로 위 filp 다음에 한 이유는 아래 text가 안보이게 하기 위함이다. 

    % 화면 하단에 나올 텍스트를 저장 및 출력하는 파트이다. 
    infoText = sprintf('Saved: %s | Press SPACE or ESC to exit', fileName);
    textY    = screenHeight - 40; % 화면 하단 잘림 방지
    DrawFormattedText(window, infoText, 'center', textY, white);
    Screen('Flip', window); % 앞선 Flip에서 dontclear=1로 유지된 자극 위에 안내 문구가 함께 표시됨
    
    % space, esc를 감지해 실험을 종요한다. 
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
    ShowCursor; 
    sca;
    fprintf('Masking 자극 저장 완료'); 
catch info
    Priority(0); % 이건 왜 존재하는거지? 
    RestrictKeysForKbCheck([]);
    ShowCursor;
    sca;
    rethrow(info);
end
