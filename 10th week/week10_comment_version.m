% 1. 본인이 원하는 사진 5장을 준비해주세요.

% 2. 첫 화면에 사진 목록 5장을 보여주세요.

% 3. 키보드를 누르면 1장씩 랜덤한 순서로 보여주세요.

% 기본세팅 
clear;
clc;
close all;
sca; 

subjectID = 'S01'; 
isDebugMode = true;

if isDebugMode
    Screen('Preference', 'SkipSyncTests', 1);
else
    Screen('Preference', 'SkipSyncTests', 0);
end

PsychDefaultSetup(1); % 색을 0~1로 정규화하는걸 사용 안해서 1로 세팅함

try 

    % 모니터 번호 및 색상값 정의 
    % [오타 수정] MATLAB은 대소문자를 구분하므로 screens / white로 맞춰야 아래 줄에서 에러가 안 납니다.
    screens = Screen('Screens');
    screenNumber = max(screens);
    white = WhiteIndex(screenNumber);
    black = BlackIndex(screenNumber);
    gray = white / 2; 

    % 실험 화면 창 열기
    [window, windowRect] = Screen('OpenWindow', screenNumber, gray);

    % [오타 수정] 'GL-SRC_ALPHA' -> 'GL_SRC_ALPHA' (하이픈이 아니라 언더바)
    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA'); % 알파블렌딩
    Screen('TextSize', window, 24); % 폰트 크기 
    HideCursor; % 마우스 숨기기 

    % [참고] Priority(MaxPriority(window))는 없어도 기본 실험은 문제없이 동작합니다.
    % (아주 정밀한 ms 단위 타이밍이 필요할 때만 쓰는 선택 옵션이므로 여기서는 생략 OK)

    % 화면 해상도, 중앙 좌표 및 모니터 1프레임 시간(ifi) 저장 
    screenWidth = windowRect(3);
    screenHeight = windowRect(4); 
    [centerX, centerY] = RectCenter(windowRect); 
    ifi = Screen('GetFlipInterval', window); % 1프레임 갱신 간격

    

    % 실험 설정, 사진 사전 로딩, 키보드 및 결과 기록 변수 정의 
    % 파일 경로 이해못함 
    % 사진 사전 로딩도 이해못함 

    % 내가 이해한건 키 정의라 그냥 이거부터 넣음
    spaceKey = KbName('space');
    escKey = KbName('ESCAPE');

    % 중앙 음시점 좌표 미리 정의 
    fixCoords = [-15, 15, 0, 0; 0, 0, -15, 15]; 


    imgDir = fullfile(baseDir, 'images');
    imgFiles = [dir(fullfile(imgDir, '*.png')), dir(fullfile(imgDir, '*.jpg')), dir(fullfile(imgDir, '*.jpeg'))];
    if isempty(imgFiles)
        error('images 폴더에 사진이 없습니다: %s', imgDir);
    end

    [~, sortIdx] = sort({imgFiles.name});
    imgFiles = imgFiles(sortIdx);
    numImgs = length(imgFiles);

    textures = zeros(1, numImgs);
    imgSizes = zeros(numImgs, 2); % [높이, 너비]
    imgNames = cell(1, numImgs);
    for i = 1:numImgs
        imgNames{i} = imgFiles(i).name;
        imgData = imread(fullfile(imgDir, imgFiles(i).name));
        imgSizes(i, :) = [size(imgData, 1), size(imgData, 2)];
        textures(i) = Screen('MakeTexture', window, imgData); 
    end

    % 랜덤 제시 생성 
    totalTrials = numImgs; 
    trialOrder = randperm(numImgs);

    dataDir = fullfile(baseDIR, 'data');
    if ~isfolder(dataDir)
        mkdir(dataDir);
    end
    logData = struct([]); 
    

    % [가이드 1] 데이터 기록 준비 (빈 메모장 + 저장 폴더 만들기)
    % - dataDir: 결과 CSV를 넣어둘 'data' 폴더 경로. 없으면 mkdir로 자동 생성합니다.
    % - logData = struct([]): 엑셀의 '빈 표'를 미리 만들어 두는 것!
    %   나중에 시행마다 logData(trial).시행번호 = trial; 처럼 이름표를 달아 한 줄씩 채웁니다.
    %   (예시)
    %   dataDir = fullfile(pwd, 'data');
    %   if ~isfolder(dataDir), mkdir(dataDir); end
    %   logData = struct([]);

    % [가이드 2] 파일 경로 & 사진 사전 로딩 (세부 구현 단계에서 채울 부분)
    % - 왜 미리 로딩할까? 시행 루프 안에서 매번 imread()로 디스크에서 읽으면 화면이 버벅거립니다.
    % - 그래서 실험 시작 전 'images' 폴더에서 사진 5장을 한 번에 읽어 GPU 텍스처(textures)로 올려둡니다.

    % 혹시 모를 실험 시작 전 눌려 있던 키 입력 방지 
    KbReleaseWait; 

    % [가이드 3] 첫 화면: 사진 목록 5장 제시 + 키 입력 대기 (세부 구현 단계에서 채울 부분)
    Screen('FillRect', window, gray);
    % (여기에 사진 5장 그리기 -> Screen('Flip', window) -> spaceKey 대기 루프가 들어갑니다)

    % [가이드 4] 메인 실험 루프 (세부 구현 단계에서 채울 부분)
    % 1) 응시점(+) 0.5초 보여주기
    % 2) 랜덤 순서로 사진 1장 보여주고, 키 입력 시간(RT) 재기
    % 3) logData(trial)에 시행번호, 사진번호, 반응시간 기록하기

    % [가이드 5] 종료 안내 화면 (큰 틀: 2초 보여주고 넘어가기)
    % - 첫 번째 Flip으로 '실험 끝' 글자를 띄운 시각(tEnd)을 기억해 둡니다.
    % - 두 번째 Flip에 tEnd + 2.0 - 0.5*ifi 를 넘기면 정확히 2초 뒤에 화면이 지워집니다.
    %   (예시)
    %   Screen('FillRect', window, gray);
    %   DrawFormattedText(window, 'Experiment Finished! Thank you.', 'center', 'center', white);
    %   tEnd = Screen('Flip', window);
    %   Screen('FillRect', window, gray);
    %   Screen('Flip', window, tEnd + 2.0 - 0.5 * ifi);

    % [가이드 6] 정상 결과 저장 (큰 틀: struct -> 표 -> CSV 파일)
    % - struct2table(logData, 'AsArray', true): 이름표로 모은 기록을 엑셀 표 형태로 변환
    %   ('AsArray', true를 넣어야 1시행만 기록돼도 에러 없이 표로 바뀝니다)
    % - writetable(..., 'Encoding', 'UTF-8'): 한글 열 이름이 깨지지 않게 UTF-8 CSV로 저장
    %   (예시)
    %   if ~isempty(logData)
    %       resultTable = struct2table(logData, 'AsArray', true);
    %       timeStr  = string(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
    %       fileName = fullfile(dataDir, sprintf('%s_result_%s.csv', subjectID, timeStr));
    %       writetable(resultTable, fileName, 'Encoding', 'UTF-8');
    %   end

    % [가이드 7] 정상 종료 및 자원 해제
    % - 실험이 끝났으니 키 잠금 해제, 열린 파일 닫기, PTB 창 닫기, 커서 복구
    RestrictKeysForKbCheck([]);
    fclose('all');
    sca;
    ShowCursor;

catch info 
    RestrictKeysForKbCheck([]);
    fclose('all');
    sca;
    ShowCursor; 

    % [가이드 8] ESC 중단/에러 시 안전 저장 (왜 catch 안에도 저장 코드가 있나?)
    % - 실험 도중 ESC를 누르면 error(...)를 통해 여기(catch)로 바로 점프합니다.
    % - 이때 위쪽 정상 저장 코드를 못 거치고 끝나기 때문에, 지금까지 모은 logData가
    %   날아가지 않도록 '_aborted.csv' 이름으로 한 번 더 저장해 주는 안전장치입니다.
    %   (예시)
    %   if exist('logData', 'var') && ~isempty(logData)
    %       resultTable = struct2table(logData, 'AsArray', true);
    %       timeStr  = string(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
    %       fileName = fullfile(dataDir, sprintf('%s_result_%s_aborted.csv', subjectID, timeStr));
    %       writetable(resultTable, fileName, 'Encoding', 'UTF-8');
    %   end

    rethrow(info);
end
