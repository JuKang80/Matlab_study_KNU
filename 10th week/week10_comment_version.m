% 1. 본인이 원하는 사진 5장(또는 그 이상)을 준비해주세요.
% 2. 첫 화면에 사진 목록을 Visual Search처럼 원형으로 보여주세요.
% 3. 키보드를 누르면 1장씩 랜덤한 순서로 보여주세요.

%% [Part 1] 기본 세팅 및 Windows 초기화
clear;
clc;
close all;
sca;

subjectID   = 'S01'; % 피험자 ID
isDebugMode = true;  % true: 디버그(Sync 완화) / false: 본 실험(Sync 검사)

% 실행마다 다른 랜덤 순서를 쓰고, 추후 재현을 위해 현재 시드(s.Seed) 저장
rng('shuffle');
s = rng;

if isDebugMode
    Screen('Preference', 'SkipSyncTests', 1);
else
    Screen('Preference', 'SkipSyncTests', 0);
end

PsychDefaultSetup(1); % 키 이름 통일(UnifyKeyNames) + 0~255 색상 체계 유지

try
    % 모니터 번호 및 기본 색상 정의
    screens      = Screen('Screens');
    screenNumber = max(screens);
    white        = WhiteIndex(screenNumber);
    black        = BlackIndex(screenNumber);
    gray         = white / 2;

    % 실험 화면 창 열기 (Windows 전체 화면)
    [window, windowRect] = Screen('OpenWindow', screenNumber, gray);
    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA'); % 알파블렌딩
    Screen('TextSize', window, 24);
    HideCursor;

    % 화면 크기, 중앙 좌표, 1프레임 시간(ifi) 추출
    screenWidth  = windowRect(3);
    screenHeight = windowRect(4);
    [centerX, centerY] = RectCenter(windowRect);
    ifi = Screen('GetFlipInterval', window);

    %% [Part 2] 경로 설정 -> 사진 사전 로딩 -> 실험/기록 변수 준비
    % 2-1. 스크립트 기준 경로 설정 (작업 폴더가 달라도 images/data 폴더를 정확히 찾음)
    baseDir = fileparts(mfilename('fullpath'));
    if isempty(baseDir)
        baseDir = pwd;
    end
    imgDir  = fullfile(baseDir, 'images');
    dataDir = fullfile(baseDir, 'data');
    if ~isfolder(dataDir)
        mkdir(dataDir);
    end

    % 2-2. 사진 스캔 및 텍스처 사전 로딩 (세미콜론 ; 으로 세로 결합해야 행 개수가 달라도 에러 없음)
    imgFiles = [dir(fullfile(imgDir, '*.png')); ...
                dir(fullfile(imgDir, '*.jpg')); ...
                dir(fullfile(imgDir, '*.jpeg'))];
    if isempty(imgFiles)
        error('images 폴더에 사진이 없습니다: %s', imgDir);
    end

    [~, sortIdx] = sort({imgFiles.name});
    imgFiles = imgFiles(sortIdx);
    numImgs  = length(imgFiles);

    textures = zeros(1, numImgs);
    imgSizes = zeros(numImgs, 2); % [높이, 너비]
    imgNames = cell(1, numImgs);
    for i = 1:numImgs
        imgNames{i}    = imgFiles(i).name;
        imgData        = imread(fullfile(imgDir, imgFiles(i).name));
        imgSizes(i, :) = [size(imgData, 1), size(imgData, 2)];
        textures(i)    = Screen('MakeTexture', window, imgData);
    end

    % 2-3. 랜덤 제시 순서, 키 이름, 응시점, 결과 구조체 준비
    totalTrials = numImgs;
    trialOrder  = randperm(numImgs);
    spaceKey    = KbName('space');
    escKey      = KbName('ESCAPE');
    fixCoords   = [-15, 15, 0, 0; 0, 0, -15, 15];
    logData     = struct([]);

    % 실험 시작 전 눌려 있던 키 잔여 입력 방지
    KbReleaseWait;

    %% [Part 3] 첫 화면: Visual Search 원형 배치 & 키 입력 대기
    Screen('FillRect', window, gray);

    radius = min(screenWidth, screenHeight) * 0.32;
    chordLen = 2 * radius * sin(pi / max(numImgs, 2));
    thumbMax = min(floor(min(screenWidth, screenHeight) * 0.18), floor(chordLen * 0.75));

    for i = 1:numImgs
        theta = (i - 1) * (2 * pi / numImgs) - pi / 2; % 12시 방향부터 시계방향
        posX  = centerX + radius * cos(theta);
        posY  = centerY + radius * sin(theta);
        
        h = imgSizes(i, 1); w = imgSizes(i, 2);
        scale = min(thumbMax / w, thumbMax / h);
        dstRect = CenterRectOnPoint([0, 0, w * scale, h * scale], posX, posY);
        Screen('DrawTexture', window, textures(i), [], dstRect);

        안내 문구(예: 'Press SPACE to start') + Screen('Flip', window);
        RestrictKeysForKbCheck([spaceKey, escKey]) + while true + KbCheck로
        spaceKey 누르면 KbReleaseWait 후 break, escKey 누르면 error(...)로 중단
            end
       

    % =====================================================================
    % TODO 1: 사진들을 원형(Visual Search)으로 배치하기 (사진이 많아져도 안 겹치게!)
    %   1) 원 반지름: 화면 짧은 변의 32% 정도
    %      radius = min(screenWidth, screenHeight) * 0.32;
    %   2) 겹침 방지 썸네일 최대 크기(정사각형 한 변):
    %      인접한 두 사진 중심 거리(현의 길이) = 2 * radius * sin(pi / numImgs)
    %      사진이 5장이든 20장이든 안 겹치려면 그 거리의 75% 이하로 제한!
    %      (사진이 적을 때 너무 커지는 걸 막으려면 화면의 18%로 상한도 함께 걸기)
    %      chordLen = 2 * radius * sin(pi / max(numImgs, 2));
    %      thumbMax = min(floor(min(screenWidth, screenHeight) * 0.18), floor(chordLen * 0.75));
    %   3) for i = 1:numImgs 돌면서 각도 & 좌표 계산:
    %      theta = (i - 1) * (2 * pi / numImgs) - pi / 2; % 12시 방향부터 시계방향
    %      posX  = centerX + radius * cos(theta);
    %      posY  = centerY + radius * sin(theta);
    %   4) 원본 비율 유지하며 thumbMax 안에 맞추기:
    %      h = imgSizes(i, 1); w = imgSizes(i, 2);
    %      scale = min(thumbMax / w, thumbMax / h);
    %      dstRect = CenterRectOnPoint([0, 0, w * scale, h * scale], posX, posY);
    %      Screen('DrawTexture', window, textures(i), [], dstRect);
    %   5) 안내 문구(예: 'Press SPACE to start') + Screen('Flip', window);
    %   6) RestrictKeysForKbCheck([spaceKey, escKey]) + while true + KbCheck로
    %      spaceKey 누르면 KbReleaseWait 후 break, escKey 누르면 error(...)로 중단
    % =====================================================================

    %% [Part 4] 메인 실험 루프: 랜덤 순서로 1장씩 제시 & RT 기록
    % =====================================================================
    % TODO 2: for trial = 1:totalTrials 루프 작성
    %   1) KbReleaseWait;
    %      imgIdx = trialOrder(trial);
    %   2) 응시점(+) 0.5초 제시:
    %      Screen('FillRect', window, gray);
    %      Screen('DrawLines', window, fixCoords, 3, white, [centerX, centerY]);
    %      t = Screen('Flip', window);
    %   3) 사진 1장 중앙 제시 (화면 65% 안에 원본 비율 유지):
    %      h = imgSizes(imgIdx, 1); w = imgSizes(imgIdx, 2);
    %      scale = min((screenWidth * 0.65) / w, (screenHeight * 0.65) / h);
    %      dstRect = CenterRectOnPoint([0, 0, w * scale, h * scale], centerX, centerY);
    %      Screen('FillRect', window, gray);
    %      Screen('DrawTexture', window, textures(imgIdx), [], dstRect);
    %      stimOnset = Screen('Flip', window, t + 0.5 - 0.5 * ifi);
    %   4) 키 입력 대기(spaceKey/escKey) -> rt = secs - stimOnset; KbReleaseWait;
    %   5) logData(trial)에 기록:
    %      피험자ID, 난수시드(s.Seed), 시행번호, 사진번호(imgIdx), 사진파일명, 반응시간_초(rt)
    % =====================================================================

    %% [Part 5] 종료 안내 화면 & 정상 결과 저장 & 자원 해제
    % =====================================================================
    % TODO 3:
    %   1) 종료 문구 출력 후 tEnd = Screen('Flip', window); -> 2초 뒤 빈 화면 Flip
    %   2) ~isempty(logData) 이면 struct2table(logData, 'AsArray', true) 변환 후
    %      writetable(..., fullfile(dataDir, sprintf('%s_result_%s.csv', subjectID, timeStr)), 'Encoding', 'UTF-8')
    % =====================================================================
    RestrictKeysForKbCheck([]);
    fclose('all');
    sca;
    ShowCursor;

catch info
    RestrictKeysForKbCheck([]);
    fclose('all');
    sca;
    ShowCursor;

    % =====================================================================
    % TODO 4: ESC 중단/에러 시 안전 저장
    %   if exist('logData', 'var') && ~isempty(logData)
    %       resultTable = struct2table(logData, 'AsArray', true);
    %       timeStr  = string(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
    %       fileName = fullfile(dataDir, sprintf('%s_result_%s_aborted.csv', subjectID, timeStr));
    %       writetable(resultTable, fileName, 'Encoding', 'UTF-8');
    %   end
    % =====================================================================

    rethrow(info);
end
