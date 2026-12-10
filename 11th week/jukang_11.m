clear; 
clc; 
close all; 
sca;

rng('shuffle');
seedInfo = rng; % 자극 재현성을 위해 난수 생성기 상태(시드) 기록

% OS별 환경 설정 (Intel Mac / Windows )
if ismac && strcmp(computer('arch'), 'maci64')
    % Intel Mac 설정
    Screen('Preference', 'SkipSyncTests', 2);
    Screen('Preference', 'TextRenderer', 0);
    Screen('Preference', 'VisualDebugLevel', 1);
    Screen('Preference', 'ConserveVRAM', 64);
    openWindowRect = [0, 0, 1280, 800];
    % 추가 Intel Mac 설정은 여기에 작성
elseif ispc
    % Windows 설정 (전체 화면)
    Screen('Preference', 'SkipSyncTests', 1);
    openWindowRect = [];
    % 추가 Windows 설정은 여기에 작성
else
    % 기타 OS(Apple Silicon Mac, Linux 등) 설정
    % 기타 OS가 없긴 하지만 일단 넣어줬다. 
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
    % 특정 사람이 설정한 창모드 길이가 정수가 아니면 계산하기 어려워서 round를 통해 정수로 만들어줬다. 
    centerX = round(centerX); % 정수 계산이 깔끔해 보여서 round를 통해 정수로 반올림했다. 
    centerY = round(centerY); % 정수로 반올림 

    % Masking 자극에 대한 값 설정

    stimulusSize = 400; % 목표 마스킹 원의 지름 길이
    cellSize = 8; % 개별 흑백 사각형 한 칸의 가로 길이. 4로 설정하면 더 촘촘하게 나온다.
    blackProbability = 0.5;

    % [1] 격자 칸 수 자동 반올림 (정수 칸 수 보장 및 중앙 정렬)
    % 나누어떨어지지 않으면 실제 자극 지름(actualSize)이 stimulusSize와 약간 달라질 수 있다.
    numCells = round(stimulusSize / cellSize); % 400/8 = 50칸 (가로 50칸 X 세로 50칸)
    actualSize = numCells * cellSize; % 반올림된 칸 수에 맞춘 실제 마스킹 지름
    radius = actualSize / 2; % 실제 마스킹 원 반지름

    % 화면 정중앙 (centerX, centerY)에서 반지름만큼 왼쪽(left), 위로(top) 이동한 격자 전체의 시작점(왼쪽 위 모서리)이다. 
    % 이렇게 계산해야 자극이 화면 정중앙에 온다.
    gridLeft = centerX - radius; % 
    gridTop = centerY - radius;

    % [2] 정확한 자극 크기 강제가 아니면 종료
    % assert(mod(stimulusSize, cellSize) == 0, 'stimulusSize(%d)는 cellSize(%d)의 정수 배여야 합니다.', stimulusSize, cellSize);
    % assert(조건, 메시지, 값1, 값2); 
    % 조건이 거짓(0)일때 코드 실행을 멈추고 지정된 오류 메시지를 출력한다. 1(참)이면 다음 줄로 넘어간다. 


    % images 폴더가 없으면 생성한다. 
    saveFolder = fullfile(pwd, 'images');
    if ~isfolder(saveFolder)
        mkdir(saveFolder);
    end

    spaceKey = KbName('space'); % 보고싶은만큼 보고 종료하기 위해 넣었다. 
    escKey   = KbName('ESCAPE');
    % 현재 과제에선 크게 이 둘의 구분이 의미가 없을 수 있겠지만 일단 이전부터 esc 종료를 넣어왔기에 유지했다. 
    KbReleaseWait; % 시작 전 혹시 눌린 키 입력을 방지하기 위함이다. 

    Screen('FillRect', window, gray); % 화면 회색으로 칠함 

    % 정사각형 네모 그리드를 그려서, 그 중 원 안에 들어가는 네모 칸들을 골라내 화면에 그린다. 

    [cellCols, cellRows] = meshgrid(1:numCells, 1:numCells); %  50×50 크기의 열 번호 표(cellCols)와 행 번호 표(cellRows)를 만든다. 
    x1 = gridLeft + (cellCols - 1) * cellSize; % grid left : 시작점, cellCols: 몇번째 네모인지, cellSize: 네모의 한 칸의 크기, x1: 각 네모 왼쪽 끝 시작 위치 
    % -1을 하는 이유는 처음 정사각형 시작은 0부터 해야하기 때문이다. 
    % 각 칸의 왼쪽 끝 x좌표를 구한다. 
    y1 = gridTop + (cellRows - 1) * cellSize;
    % 각 칸의 위쪽 끝 y좌표를 구한다. 
    % 그래서 meshgrid로 만든 행렬에 번호가 있던걸 실제 픽셀 위치로 변환한다. 

    cellCenterX = x1 + cellSize / 2;  % x좌표에 cellSize의 절반만큼 더해진다. 
    cellCenterY = y1 + cellSize / 2; % y좌표에 cellSize의 절반만큼 더해진다. 
    % 그래서 구해진 것은 정사각형 네모의 가운데 좌표이다. (중심을 구함)
    insideMask = (cellCenterX - centerX).^2 + (cellCenterY - centerY).^2 <= radius^2; 
    % cellCenterX - centerX : 화면 정중앙에서 각 네모의 중심까지 가로로 얼마나 떨어져 있는지 구한다. 행렬에서 한번에 계산된다. 
    % cellCenterY - centerY) : 화면 정중앙에서 각 네모의 중심까지 세로로 얼마나 떨어져 있는지 구한다. (한번에 처리됨)
    % .(점)을 붙여 행렬 안의 숫자에 모든것을 제곱하게 해준다. 루트 해도 되지만 편하게 하기위해 제곱해서 피타고라스의 원리를 사용했다. 
    % 각 정사각형 내 중심점이 반지름보다 작거나 같은지 판단하게 한다. 
    % 왜 이렇게 했느냐, 원을 다시 생각해보면 중심으로부터 직선거리가 반지름 이하인 점들의 모임으로 생각할수 있기 때문이다. 
    % 비교를 통해 나온 1,0으로 이루어진 50X50을 insideMask에 저장한다. 

    cellX1 = x1(insideMask); % Masking 원 안에 있는 좌표만 가져온다. 
    cellY1 = y1(insideMask); % 원 안의 좌표만 가져온다. 
    % 위의 두 개 행렬은 열 벡터이다. 따라서 transpose를 해줘야 한다. 
    rects = [cellX1(:)'; cellY1(:)'; cellX1(:)' + cellSize; cellY1(:)' + cellSize];
    % [왼쪽 ; 위; 오른쪽; 아래] 좌표를 각각 구한다. 
    % 사각형의 오른쪽 끝은 왼쪽 끝에서 한 칸 크기만큼 더해야 한다. 따라서 cellSize를 더했다. 
    % 사각형의 아래쪽 끝은 위쪽 끝에서 한 칸의 크기만큼 더해야 한다. 따라서 cellSize를 더했다.  
    % ;(세미콜론)을 통해 아래로 쌓는다. 

    cellColors = white * ones(numCells); 
    % 모든 칸이 1로 채워진 numCells x numCells 크기의 정사각형 행렬을 만든다. 
    % 모든 칸에 white 값을 곱한다. 
    % 그 결과, 행렬 전체에 일단 흰색으로 채워진 색상행렬이 만들어진다. 
    % 흰 배경에 검은색 사각형 배치를 위해 기본 바탕을 흰색으로 했다. 

    blackMask = insideMask & (rand(numCells) < blackProbability);
    % rand보다 50 흰색, 50 검정색으로 설정하는게 나을것 같다. 
    
    % rand(numCells)를 통해 행렬을 만들고, 각 칸마다 0과 1 사이의 무작위 난수를 채워넣는다. 
    % < blackProbability)를 통해 각 칸의 난수가 이 확률보다 작으면 참(1), 크거나 같으면 거짓(0)으로 바꾼다. 
    % 즉, 모든 칸이 확률에 의해 검정색에 당첨되는 논리 행렬이 만들어진다. 

    cellColors(blackMask) = black; % CellColors 행렬 전체에서 blackMask가 True(1)인 위치만 선택한다. 
    % 결과적으로 cellColors 표 원 안쪽 영역은 검정색 확률만큼 검정, 나머지는 흰색이 된다. 
    colors = repmat(cellColors(insideMask)', 3, 1);
    % RGB 색상 표 모향으로 바꾸기 위한 코드이다. 
    % cellColors(insideMask)'를 통해 원 안쪽에 해당하는 색만 뽑아낸다. 
    % 뽑으면 이건 세로로 길게 되어 있는데 이것을 transpose한다. 
    % repmat(대상, 세로반복횟수, 가로복사횟수)는 표를 복사해 붙이는 함수이다. 
    % 그래서 가로 1줄을 세로로 3번, 가로로 1번 복사하여 표를 만들었다. 
    % 행은 R, G, B, 열은 원 안에 있는 사각형이다. 

    Screen('FillRect', window, colors, rects);

    Screen('Flip', window, [], 1); % 4번째는 dontclear인데 1 넣으면 clear하지 않는다. 
    % 즉, flip 이후 백버퍼에 지워지지 않고 남아있다. 

    imgArray = Screen('GetImage', window); % 모니터에 보이는 화면을 이미지 행렬로 캡쳐한다. 
    % 바로 위 filp 다음에 한 이유는 아래 text가 안보이게 하기 위함이다. 

    timeStamp = char(datetime('now', 'Format', 'yyyyMMdd_HHmmss')); % 현재 날짜, 시각을 문자열로 만든다. 
    fileName  = sprintf('masking_stim_%s.png', timeStamp); % 파일 이름 문자열을 만든다. 
    savePath  = fullfile(saveFolder, fileName); % 폴더 경로와 파일이름을 합쳐 저장 경로를 만든다. 
    imwrite(imgArray, savePath); % 이미지 파일로 저장한다. 

    % 실험 재현성을 위해 PNG 이미지와 동일한 타임스탬프로 난수 시드 및 자극 파라미터(반올림된 actualSize 포함)를 .mat에 함께 저장
    metaFileName = sprintf('masking_stim_%s.mat', timeStamp);
    metaSavePath = fullfile(saveFolder, metaFileName);
    save(metaSavePath, 'seedInfo', 'stimulusSize', 'actualSize', 'cellSize', 'numCells', 'blackProbability', 'fileName');

    % 화면 하단에 나올 텍스트를 저장 및 출력하는 파트이다. 
    infoText = sprintf('Saved: %s | Press SPACE or ESC to exit', fileName); % 저장한 파일명을 출력하고 어떻게 종료할 수 있는지 안내한다. 
    textY    = screenHeight - 40; % 화면 하단 잘림 방지
    DrawFormattedText(window, infoText, 'center', textY, white); % y축 위치와 중앙에 하얀색으로 제시한다. 
    Screen('Flip', window); % 앞선 Flip에서 dontclear=1로 유지된 자극 위에 안내 문구가 함께 표시됨
    
    % space, esc를 감지해 실험을 종요한다. 
    RestrictKeysForKbCheck([spaceKey, escKey]);
    while true
        [~, ~, keyCode] = KbCheck;
        if keyCode(spaceKey) || keyCode(escKey) % space 또는 esc면 이 루프 안으로 들어가 키가 안눌릴때까지 기다린다. 
            KbReleaseWait;
            break;
        end
    end
    RestrictKeysForKbCheck([]); % 제한 키 해제 


    % 마지막 종료 부분에 대한 처리 
    Priority(0); % OS 프로세스 우선순위를 기본값(0)
    ShowCursor; 
    sca;
    fprintf('Masking 자극(PNG) 및 메타데이터(.mat) 저장 완료\n'); % 상세 경로와 시드 값은 기록했으므로 콘솔 출력은 간결하게 유지했다. 
catch info
    Priority(0); % OS 프로세스 우선순위를 기본값(0)
    RestrictKeysForKbCheck([]);
    ShowCursor;
    sca;
    rethrow(info);
end
