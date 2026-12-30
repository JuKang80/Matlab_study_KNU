% 3. Visual search Task
%
% 3.1. Stimuli
% - L 모양의 방해 자극 15개(0°, 90°, 180°, 270°), T 모양의 목표 자극 1개(90° 기울어진 채로
%   바닥이 왼쪽, 오른쪽을 향한 자극). 각 자극의 크기는 30×30 px
% - 600×600 px의 회색(RGB: 128, 128,128) 탐색 화면에서 자극들은 10×10의 보이지 않는
%   매트릭스 내에 제시되며(각 사분면마다 25개), jitter는 한 사각형 내의 중심으로부터 ±10 px
%
% 3.2. Condition
% - 자극 색은 시행에 따라 모두 흰색 또는 검은색으로 제시된다. 검은색과 흰색 자극이 제시되는
%   시행 수는 같다. 흰색 맥락 시행과 검은색 맥락 시행은 한 블록 내에서 랜덤 제시된다.
% - 단계는 연습 단계, 훈련 단계, 검사 단계가 있다.
% - 훈련 단계 동안 각 맥락에 대해 하나의 사분면이 Rich 사분면으로 할당되고, 나머지 세 사분면은
%   Sparse 사분면이 된다. Rich 사분면에는 전체 시행의 50%에서 목표 자극이 포함되며, Sparse
%   사분면에는 16.67%의 시행에서 목표 자극이 포함된다.
% - 두 맥락의 Rich 사분면은 서로 반대되는 위치에 있어야 한다(흰색 자극의 Rich 사분면이
%   1사분면이면, 검은색 자극의 Rich 사분면은 3사분면).
% - 검사 단계동안 목표 자극은 네 사분면에 동일한 확률(25%)로 제시된다.
%
% 3.3. Procedure
% (1) 시행 내
% - 고정점: 500ms
% - 탐색 과제 제시+응답: 2,000ms
% - 피드백: 250ms
% - 빈 화면: 500ms
% (2) 전체 시행
% - 연습 단계(32회) 제외, 총 480회 시행: 학습 단계(48회씩 8블록), 검사 단계(48회씩 2블록)
%
% 3.4. 기타
% - 모든 시행에서 각 자극은 랜덤 위치로 제시되지만, 위치 반복이 거의 없어야 한다.
% - 모든 시행에서 각 사분면에 자극은 동일한 수로 제시되어야 한다(각 사분면마다 4개씩).
%
% <실험 문제에 대한 추가 정보>
% - 가능한 조건과 실험 상황이 pseudorandom 및 counterbalance되는지 확인하기
% - 데이터 파일도 저장
% - 전체 실험이 돌아가는지 확인 후, 발표 때는 블록 수, 시행 수 등을 줄여오기
% - 구체적인 내용이 없으면 스스로 생각하기
%
% [그림] Fig. 1 Schematic description of Experiment 1: Final Test.pdf p.3 참고
%
% -------------------------------------------------------------------------
% [참고] 자가 설계 가이드: 14th week/final_3_visual_search_guide.md
%
% =========================================================================
% [구현 초안 안내 — Issue #24 한시적 예외]
% 1. 원논문 및 표준 절차 근거
%    - 본 과제 스펙의 직접 출처:
%      Hong, I., Jeong, S. K., & Kim, M.-S. (2020). Context affects implicit
%      learning of spatial bias depending on task relevance. Attention,
%      Perception, & Psychophysics, 82(4), 1728-1743.
%      https://doi.org/10.3758/s13414-019-01919-w
%
% 2. 원논문 vs 과제 스펙 차이 및 설계 선택
%    - [피드백 및 ITI] 원논문(Hong et al., 2020)은 오반응 시 오류 음향
%      피드백 + ITI 500 ms를 사용했으나, 본 과제 스펙은 매 시행 시각적
%      피드백(250 ms) + 빈 화면(500 ms)을 명시하고 있습니다. 과제 스펙
%      (고정점 500 -> 탐색+응답 최대 2,000 -> 피드백 250 -> 빈 화면 500 ms)을
%      따릅니다.
%    - [탐색 화면 종료] 행동 시각 탐색 표준에 따라 2,000 ms 내에 응답하면
%      즉시 피드백(250 ms)으로 전환하고, 2,000 ms 초과 시 'No Response'
%      피드백을 제시합니다.
%    - [사분면 번호 약속]
%      1사분면 = 우상(행 1~5, 열 6~10), 2사분면 = 좌상(행 1~5, 열 1~5),
%      3사분면 = 좌하(행 6~10, 열 1~5), 4사분면 = 우하(행 6~10, 열 6~10).
%      -> 대각 반대 쌍: (1, 3), (3, 1), (2, 4), (4, 2) 참가자 4명 순환 배정.
%    - [공간 겹침 없음 검산] 600x600 px 영역을 10x10 격자(칸당 60x60 px)로
%      나누므로, 자극 반폭(15 px) + 최대 jitter(±10 px) = 25 px < 칸 반폭
%      30 px -> 인접 칸 자극과 최소 10 px 여백으로 절대 겹치지 않습니다.
%    - [위치 반복 최소화] 각 사분면의 25칸 중 직전 시행에 쓴 4칸을 제외한
%      21칸에서만 이번 시행의 4칸을 비복원 추출하며, 목표 T 위치는 사분면별
%      25칸 비복원 순열 풀(pool)로 관리해 반복을 최소화합니다.
%
% 3. TODO [자극 방식 협의 대기 — Issue #24]
%    - 현재 30x30 px L/T 자극은 Screen('DrawLines') 코드 생성 방식으로
%      구현했습니다(원논문 0.82°x0.80° 시야각에 대응하는 과제 스펙 30x30 px).
%    - 선분 직접 그리기(DrawLines) vs 회전 텍스처/텍스트 방식 및 탐색 영역
%      바깥 배경 색상은 Final Test.pdf p.3 Fig. 1 및 Issue #24 협의 후
%      필요 시 조정하세요.
%
% 4. 헤드리스 검증 한계
%    - 시행 수(연습 32 + 훈련 384 + 검사 96 = 총 512 / 본실험 480),
%      Rich 50% vs Sparse 16.67% vs Test 25% 비율, 10x10 격자+jitter
%      비겹침 기하, 직전 시행 위치 겹침 0회 검증은 MATLAB R2022a에서 완료
%      했으나, PTB-3 화면 대비·L/T 가독성·실제 타이밍은 로컬 GUI에서 확인하세요.
% =========================================================================

%% [Part 1] 기본 환경 초기화 및 상단 설정 파라미터
clear;
clc;
close all;
sca;

% -------------------------------------------------------------------------
% ★ [실험/발표 전환 스위치] — 발표 시 아래 파라미터만 바꾸면 축소 실행됩니다
% -------------------------------------------------------------------------
subjectNumber   = 1;     % 참가자 번호 (1~4 순환으로 (WhiteRich, BlackRich) 결정)
subjectID       = sprintf('S%02d', subjectNumber);
isShortDemoMode = false; % false: 본 실험(32+384+96=512) / true: 발표용 축소(56)

% 본 실험(연습32 + 훈련8x48 + 검사2x48 = 512 / 본실험480) vs 발표용 축소(56)
[practiceTrialsPerBlock, numTrainingBlocks, trainingTrialsPerBlock, ...
    numTestBlocks, testTrialsPerBlock] = getVisualSearchBlockConfig(isShortDemoMode);

% 시행 내 타이밍 파라미터 (초 단위 — 과제 3.3 스펙 기준)
fixationDurationSec = 0.50; % 고정점 500 ms
searchTimeoutSec    = 2.00; % 탐색 화면 + 응답 제한 2,000 ms
feedbackDurationSec = 0.25; % 피드백 250 ms
blankDurationSec    = 0.50; % 빈 화면 500 ms

% 공간 및 자극 파라미터 (과제 3.1 스펙 기준)
searchAreaSizePx  = 600;             % 600 x 600 px 탐색 영역
gridDimension     = 10;              % 10 x 10 보이지 않는 격자 (칸당 60 x 60 px)
itemSizePx        = 30;              % 각 L/T 자극 외곽 크기 30 x 30 px
jitterRangePx     = 10;              % 칸 중심으로부터 ±10 px
itemStrokeWidthPx = 4;               % L/T 선 두께 (px)
fixationHalfPx    = 12;              % 중앙 고정점(+) 반길이 (px)
bgGrayRGB         = [128, 128, 128]; % 회색 배경 RGB(128, 128, 128)

% 난수 시드 초기화 및 기록
rng('shuffle');
randomSeedInfo = rng;

% 결과 저장 폴더 설정
scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir)
    scriptDir = pwd;
end
dataDir = fullfile(scriptDir, 'data');
if ~isfolder(dataDir)
    mkdir(dataDir);
end

%% [Part 2] Counterbalance, 10x10 격자 구조, 전체 시행표 사전 생성 & 검산
[whiteRichQuad, blackRichQuad] = assignRichQuadrants(subjectNumber);

trialTable = buildVisualSearchTrialTable( ...
    whiteRichQuad, blackRichQuad, ...
    practiceTrialsPerBlock, numTrainingBlocks, trainingTrialsPerBlock, ...
    numTestBlocks, testTrialsPerBlock);
totalTrials = height(trialTable);

% 시작 전 시행 수·확률 비율 자동 검산
verifyVisualSearchDesignTable(trialTable, whiteRichQuad, blackRichQuad, ...
    practiceTrialsPerBlock, numTrainingBlocks, trainingTrialsPerBlock, ...
    numTestBlocks, testTrialsPerBlock);

%% [Part 3] OS 자동 분기 및 PTB-3 화면 초기화 (Boilerplate_CrossOS.m 재사용)
if ismac && strcmp(computer('arch'), 'maci64')
    % [Intel Mac 설정] 4종 호환 세팅 + 창 모드
    Screen('Preference', 'SkipSyncTests', 2);
    Screen('Preference', 'TextRenderer', 0);
    Screen('Preference', 'VisualDebugLevel', 1);
    Screen('Preference', 'ConserveVRAM', 64);
    openWindowRect = [0, 0, 1280, 800];
elseif ispc
    % [Windows 설정] 전체 화면
    Screen('Preference', 'SkipSyncTests', 1);
    openWindowRect = [];
else
    % [기타 OS(Apple Silicon Mac, Linux 등) 설정]
    Screen('Preference', 'SkipSyncTests', 1);
    openWindowRect = [];
end

PsychDefaultSetup(1);

logData = struct([]);

try
    screens      = Screen('Screens');
    screenNumber = max(screens);
    whiteColor   = [255, 255, 255];
    blackColor   = [0, 0, 0];

    [window, windowRect] = Screen('OpenWindow', screenNumber, bgGrayRGB, openWindowRect);
    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');
    Screen('TextSize', window, 24);
    HideCursor;
    Priority(MaxPriority(window));

    [centerX, centerY] = RectCenter(windowRect);
    ifi = Screen('GetFlipInterval', window);

    % 10x10 격자 중심 좌표 및 사분면별 25칸 인덱스표 생성
    [cellCentersX, cellCentersY, quadrantCellIds] = ...
        buildSearchGrid(centerX, centerY, searchAreaSizePx, gridDimension);

    % 응답 키 설정 (T의 바닥이 왼쪽 = LeftArrow/F, 오른쪽 = RightArrow/J)
    leftKey  = KbName('LeftArrow');
    rightKey = KbName('RightArrow');
    fKey     = KbName('f');
    jKey     = KbName('j');
    spaceKey = KbName('space');
    escKey   = KbName('ESCAPE');

    fixationCoords = [-fixationHalfPx, fixationHalfPx, 0, 0; ...
                       0,              0,             -fixationHalfPx, fixationHalfPx];

    KbReleaseWait;

    %% [Part 4] 시작 안내 화면 (목표 T 좌/우 방향 예시 직접 렌더링)
    introText = sprintf([ ...
        'Visual Search Task\n\n' ...
        'Find the tilted "T" among 15 rotated "L" distractors.\n' ...
        'Judge which direction the BOTTOM (stem) of the T points:\n\n' ...
        'Bottom points LEFT  ->  LeftArrow (or F)\n' ...
        'Bottom points RIGHT ->  RightArrow (or J)\n\n' ...
        'Practice: %d trials  |  Training: %d x %d  |  Test: %d x %d\n' ...
        'Press SPACE to begin Practice (ESC to abort)'], ...
        practiceTrialsPerBlock, numTrainingBlocks, trainingTrialsPerBlock, ...
        numTestBlocks, testTrialsPerBlock);

    % 화면 하단에 실제 T 예시(좌/우)를 함께 그려 혼동 방지
    sampleLeftT  = buildTargetTLineCoords(centerX - 140, centerY + 230, itemSizePx, itemStrokeWidthPx, "Left");
    sampleRightT = buildTargetTLineCoords(centerX + 140, centerY + 230, itemSizePx, itemStrokeWidthPx, "Right");

    Screen('FillRect', window, bgGrayRGB);
    DrawFormattedText(window, introText, 'center', centerY - 190, whiteColor);
    Screen('DrawLines', window, [sampleLeftT, sampleRightT], itemStrokeWidthPx, whiteColor);
    DrawFormattedText(window, 'LEFT',  centerX - 170, centerY + 260, whiteColor);
    DrawFormattedText(window, 'RIGHT', centerX + 105, centerY + 260, whiteColor);
    Screen('Flip', window);
    waitForSpaceOrEsc(spaceKey, escKey);

    %% [Part 5] 메인 실험 루프 (연습 -> 훈련 -> 검사)
    prevUsedCells  = [];
    targetCellPool = initQuadrantTargetPools(quadrantCellIds);
    previousPhase  = "";
    previousBlock  = -1;

    for trialIdx = 1:totalTrials
        currentTrial = trialTable(trialIdx, :);
        phaseName    = currentTrial.Phase;
        blockNum     = currentTrial.Block;
        contextColor = currentTrial.ContextColor;
        targetQuad   = currentTrial.TargetQuad;
        quadType     = currentTrial.QuadType;
        targetDir    = currentTrial.TargetDir;

        % 단계 전환 또는 블록 시작 시 안내/휴식 화면 제시
        if trialIdx > 1 && (phaseName ~= previousPhase || blockNum ~= previousBlock)
            if phaseName ~= previousPhase
                transitionText = sprintf([ ...
                    'Phase "%s" completed!\n\n' ...
                    'Next Phase: %s (Block %d)\n\n' ...
                    'Press SPACE to continue'], previousPhase, phaseName, blockNum);
            else
                transitionText = sprintf([ ...
                    '%s — Block %d finished!\n\n' ...
                    'Take a short rest. Next: Block %d\n\n' ...
                    'Press SPACE to continue'], phaseName, previousBlock, blockNum);
            end
            Screen('FillRect', window, bgGrayRGB);
            DrawFormattedText(window, transitionText, 'center', 'center', whiteColor);
            Screen('Flip', window);
            waitForSpaceOrEsc(spaceKey, escKey);
        end
        previousPhase = phaseName;
        previousBlock = blockNum;

        KbReleaseWait;

        % 1) 이번 시행의 16개 자극 배치 계산 (사분면당 4개, 직전 시행 셀과 0겹침)
        [targetCell, distractorCells, targetCellPool, usedCellsThisTrial] = ...
            sampleNonRepeatingCells(targetQuad, quadrantCellIds, prevUsedCells, targetCellPool);
        prevUsedCells = usedCellsThisTrial;

        % 16개 자극 좌표 + ±10 px 독립 jitter 생성
        allCells   = [targetCell; distractorCells(:)];
        jitterX    = double(randi([-jitterRangePx, jitterRangePx], 16, 1));
        jitterY    = double(randi([-jitterRangePx, jitterRangePx], 16, 1));
        itemPosX   = cellCentersX(allCells) + jitterX;
        itemPosY   = cellCentersY(allCells) + jitterY;

        % 방해자극 L 15개 회전 각도 균등 배분 (0/90/180/270도: 4,4,4,3 조합 셔플)
        distractorAngles = sampleBalancedLOrientations();

        % 모든 16개 자극(목표 T 1개 + 방해 L 15개)의 선분 좌표 일괄 조립 (2 x 64)
        allLineCoords = buildSearchArrayLineCoords( ...
            itemPosX, itemPosY, targetDir, distractorAngles, itemSizePx, itemStrokeWidthPx);

        if contextColor == "White"
            stimRGB = whiteColor;
        else
            stimRGB = blackColor;
        end

        % 2) 고정점 제시 (500 ms — 탐색 색 맥락 사전 단서 방지를 위해 고정 흰색 사용)
        Screen('FillRect', window, bgGrayRGB);
        Screen('DrawLines', window, fixationCoords, 3, whiteColor, [centerX, centerY]);
        fixOnset = Screen('Flip', window);

        % 3) 탐색 화면 제시 및 최대 2,000 ms 응답 대기 (응답 즉시 피드백 전환)
        Screen('FillRect', window, bgGrayRGB);
        Screen('DrawLines', window, allLineCoords, itemStrokeWidthPx, stimRGB);
        searchOnset = Screen('Flip', window, fixOnset + fixationDurationSec - 0.5 * ifi);

        responseDir      = "None";
        reactionTimeSec  = NaN;
        hasResponded     = false;
        responseDeadline = searchOnset + searchTimeoutSec - 0.5 * ifi;

        RestrictKeysForKbCheck([leftKey, rightKey, fKey, jKey, escKey]);
        while GetSecs < responseDeadline
            [keyIsDown, keyTime, keyCode] = KbCheck;
            if ~keyIsDown
                continue;
            end
            if keyCode(escKey)
                error('사용자에 의해 중단되었습니다.');
            end
            if keyCode(leftKey) || keyCode(fKey)
                responseDir     = "Left";
                reactionTimeSec = keyTime - searchOnset;
                hasResponded    = true;
                break;
            elseif keyCode(rightKey) || keyCode(jKey)
                responseDir     = "Right";
                reactionTimeSec = keyTime - searchOnset;
                hasResponded    = true;
                break;
            end
        end
        RestrictKeysForKbCheck([]);

        % 4) 피드백 판정 및 제시 (250 ms)
        if ~hasResponded
            isCorrect     = 0;
            feedbackText  = 'No Response';
            feedbackColor = [255, 220, 80];
        elseif responseDir == targetDir
            isCorrect     = 1;
            feedbackText  = 'Correct!';
            feedbackColor = [40, 220, 80];
        else
            isCorrect     = 0;
            feedbackText  = 'Incorrect';
            feedbackColor = [240, 70, 70];
        end

        Screen('FillRect', window, bgGrayRGB);
        DrawFormattedText(window, feedbackText, 'center', 'center', feedbackColor);
        feedbackOnset = Screen('Flip', window);

        % 5) 빈 화면 (500 ms)
        Screen('FillRect', window, bgGrayRGB);
        blankOnset = Screen('Flip', window, feedbackOnset + feedbackDurationSec - 0.5 * ifi);
        waitUntilTimeWithEsc(blankOnset + blankDurationSec - 0.5 * ifi, escKey);

        % 6) 시행 결과 1행 기록 (가이드 5-1 영문 컬럼명 준수)
        logData(trialIdx).SubjectID     = string(subjectID);
        logData(trialIdx).SubjectNumber = subjectNumber;
        logData(trialIdx).WhiteRichQuad = whiteRichQuad;
        logData(trialIdx).BlackRichQuad = blackRichQuad;
        logData(trialIdx).Phase         = phaseName;
        logData(trialIdx).Block         = blockNum;
        logData(trialIdx).Trial         = trialIdx;
        logData(trialIdx).ContextColor  = contextColor;
        logData(trialIdx).TargetQuad    = targetQuad;
        logData(trialIdx).QuadType      = quadType;
        logData(trialIdx).TargetDir     = targetDir;
        logData(trialIdx).TargetCell    = targetCell;
        logData(trialIdx).RespDir       = responseDir;
        logData(trialIdx).Correct       = isCorrect;
        logData(trialIdx).RT_sec        = reactionTimeSec;
    end

    %% [Part 6] 종료 안내 화면 및 결과 CSV 저장
    Screen('FillRect', window, bgGrayRGB);
    DrawFormattedText(window, 'Experiment Finished! Thank you.', 'center', 'center', whiteColor);
    endOnset = Screen('Flip', window);
    Screen('FillRect', window, bgGrayRGB);
    Screen('Flip', window, endOnset + 2.0 - 0.5 * ifi);

    savedCsvPath = saveSearchResultsCsv(logData, dataDir, subjectID, false);
    savedMetaPath = saveSearchMetaMat(dataDir, subjectID, randomSeedInfo, ...
        whiteRichQuad, blackRichQuad, isShortDemoMode);

    %% [Part 7] 정상 종료 및 자원 해제
    RestrictKeysForKbCheck([]);
    Priority(0);
    fclose('all');
    sca;
    ShowCursor;

    fprintf('Visual Search Task 완료!\n');
    fprintf('결과 CSV: %s\n', savedCsvPath);
    fprintf('메타 정보: %s\n', savedMetaPath);
    printVisualSearchSummary(struct2table(logData, 'AsArray', true));

catch errorInfo
    % 1순위: 화면·커서·키 잠금·우선순위 복구
    RestrictKeysForKbCheck([]);
    Priority(0);
    fclose('all');
    sca;
    ShowCursor;

    % 2순위: ESC 중단/에러 시 그때까지의 결과 안전 저장
    if exist('logData', 'var') && ~isempty(logData)
        abortCsvPath = saveSearchResultsCsv(logData, dataDir, subjectID, true);
        fprintf('중단 전까지의 결과가 저장되었습니다: %s\n', abortCsvPath);
    end

    rethrow(errorInfo);
end

%% =========================================================================
% [로컬 헬퍼 함수] — Counterbalance, 10x10 격자, 시행표, 비반복 배치, L/T 도형
% =========================================================================

function [practiceTrials, numTrainBlocks, trainBlockTrials, numTestBlocks, testBlockTrials] = getVisualSearchBlockConfig(isShortDemoMode)
    if isShortDemoMode
        % 발표용 축소 (연습 25%, 훈련 Rich 50%/Sparse 16.67%, 검사 25% 비율 유지)
        practiceTrials   = 16; % 흰 8 + 검 8 (사분면당 2: 좌1/우1)
        numTrainBlocks   = 1;
        trainBlockTrials = 24; % 흰 12 + 검 12 (Rich 6, Sparse 각 2)
        numTestBlocks    = 1;
        testBlockTrials  = 16; % 흰 8 + 검 8 (사분면당 2: 좌1/우1)
    else
        % 본 실험 (과제 3.3 스펙 정확 일치: 연습 32 + 훈련 8x48 + 검사 2x48 = 512 / 본실험 480)
        practiceTrials   = 32; % 흰 16 + 검 16 (사분면당 4: 좌2/우2)
        numTrainBlocks   = 8;
        trainBlockTrials = 48; % 흰 24 + 검 24 (Rich 12 [50%], Sparse 각 4 [16.67%])
        numTestBlocks    = 2;
        testBlockTrials  = 48; % 흰 24 + 검 24 (사분면당 6 [25%]: 좌3/우3)
    end
end

function [whiteRichQuad, blackRichQuad] = assignRichQuadrants(subjectNumber)
    % 두 맥락의 Rich 사분면은 서로 대각 반대 위치 (4명 순환 counterbalance)
    quadPairs = [1, 3; 3, 1; 2, 4; 4, 2];
    groupIdx  = mod(subjectNumber - 1, 4) + 1;
    whiteRichQuad = quadPairs(groupIdx, 1);
    blackRichQuad = quadPairs(groupIdx, 2);
end

function [cellCentersX, cellCentersY, quadrantCellIds] = buildSearchGrid(centerX, centerY, areaSizePx, gridDim)
    % 중앙 600x600 px 영역을 10x10 격자(칸당 60x60 px)로 분할
    cellSizePx = areaSizePx / gridDim;
    firstX = centerX - areaSizePx / 2 + cellSizePx / 2;
    firstY = centerY - areaSizePx / 2 + cellSizePx / 2;

    colCoords = firstX + (0:(gridDim - 1)) * cellSizePx;
    rowCoords = firstY + (0:(gridDim - 1)) * cellSizePx;
    [XGrid, YGrid] = meshgrid(colCoords, rowCoords);

    cellCentersX = XGrid(:); % 100 x 1
    cellCentersY = YGrid(:); % 100 x 1

    % 사분면 인덱스표 (각 25칸): 1=우상, 2=좌상, 3=좌하, 4=우하
    halfDim = gridDim / 2;
    [colIdxGrid, rowIdxGrid] = meshgrid(1:gridDim, 1:gridDim);
    quadrantCellIds = cell(1, 4);
    quadrantCellIds{1} = find(rowIdxGrid <= halfDim & colIdxGrid >  halfDim);
    quadrantCellIds{2} = find(rowIdxGrid <= halfDim & colIdxGrid <= halfDim);
    quadrantCellIds{3} = find(rowIdxGrid >  halfDim & colIdxGrid <= halfDim);
    quadrantCellIds{4} = find(rowIdxGrid >  halfDim & colIdxGrid >  halfDim);
end

function trialTable = buildVisualSearchTrialTable(whiteRichQuad, blackRichQuad, ...
    practiceTrials, numTrainingBlocks, trainingBlockTrials, numTestBlocks, testBlockTrials)
    totalBlocks = 1 + numTrainingBlocks + numTestBlocks;
    blockTables = cell(totalBlocks, 1);
    cursor = 1;

    % 1) 연습 단계 (균등 25%, 1블록)
    blockTables{cursor} = buildUniformBlock("Practice", 1, practiceTrials);
    cursor = cursor + 1;

    % 2) 훈련 단계 (Rich 50% / Sparse 각 16.67%)
    for b = 1:numTrainingBlocks
        blockTables{cursor} = buildTrainingBlock( ...
            b, trainingBlockTrials, whiteRichQuad, blackRichQuad);
        cursor = cursor + 1;
    end

    % 3) 검사 단계 (균등 25%)
    for b = 1:numTestBlocks
        blockTables{cursor} = buildUniformBlock("Test", b, testBlockTrials);
        cursor = cursor + 1;
    end

    trialTable = vertcat(blockTables{:});
end

function blockTbl = buildUniformBlock(phaseName, blockNum, blockTrials)
    % 흰색/검은색 동수, 4개 사분면 균등 25%, 목표 T 좌/우 반반
    assert(mod(blockTrials, 16) == 0, '균등 블록 시행 수는 16의 배수여야 합니다.');
    repsPerCell = blockTrials / 16; % (2색 x 4사분면 x 2방향 = 16조합)

    [colorIdx, quadIdx, dirIdx] = ndgrid(1:2, 1:4, 1:2);
    colorNames = ["White"; "Black"];
    dirNames   = ["Left"; "Right"];

    contextCol = repmat(colorNames(colorIdx(:)), repsPerCell, 1);
    targetQuad = repmat(quadIdx(:), repsPerCell, 1);
    targetDir  = repmat(dirNames(dirIdx(:)), repsPerCell, 1);

    nRows = numel(targetQuad);
    shuffleIdx = randperm(nRows);

    blockTbl = table( ...
        repmat(phaseName, nRows, 1), ...
        repmat(blockNum, nRows, 1), ...
        contextCol(shuffleIdx), ...
        targetQuad(shuffleIdx), ...
        repmat("Uniform", nRows, 1), ...
        targetDir(shuffleIdx), ...
        'VariableNames', {'Phase', 'Block', 'ContextColor', 'TargetQuad', 'QuadType', 'TargetDir'});
end

function blockTbl = buildTrainingBlock(blockNum, blockTrials, whiteRichQuad, blackRichQuad)
    % 흰색/검은색 각 절반; 각 맥락 내에서 Rich 50%, Sparse 3사분면 각 16.67%(1/6)
    % 목표 T 좌/우 방향도 각 사분면 안에서 정확히 반반
    assert(mod(blockTrials, 24) == 0, '훈련 블록 시행 수는 24의 배수여야 합니다.');
    trialsPerContext = blockTrials / 2;
    richTrials       = trialsPerContext / 2;     % 50%
    sparseEachTrials = trialsPerContext / 6;     % 16.67%

    whitePart = buildSingleContextTrainingRows("White", whiteRichQuad, richTrials, sparseEachTrials);
    blackPart = buildSingleContextTrainingRows("Black", blackRichQuad, richTrials, sparseEachTrials);

    combined = [whitePart; blackPart];
    combined = combined(randperm(height(combined)), :);

    nRows = height(combined);
    blockTbl = table( ...
        repmat("Training", nRows, 1), ...
        repmat(blockNum, nRows, 1), ...
        combined.ContextColor, ...
        combined.TargetQuad, ...
        combined.QuadType, ...
        combined.TargetDir, ...
        'VariableNames', {'Phase', 'Block', 'ContextColor', 'TargetQuad', 'QuadType', 'TargetDir'});
end

function ctxTbl = buildSingleContextTrainingRows(contextName, richQuad, richTrials, sparseEachTrials)
    sparseQuads = setdiff(1:4, richQuad);

    quadList = [ ...
        repmat(richQuad, richTrials, 1); ...
        repmat(sparseQuads(1), sparseEachTrials, 1); ...
        repmat(sparseQuads(2), sparseEachTrials, 1); ...
        repmat(sparseQuads(3), sparseEachTrials, 1)];

    quadTypeList = [ ...
        repmat("Rich", richTrials, 1); ...
        repmat("Sparse", sparseEachTrials * 3, 1)];

    dirList = [ ...
        balancedLeftRight(richTrials); ...
        balancedLeftRight(sparseEachTrials); ...
        balancedLeftRight(sparseEachTrials); ...
        balancedLeftRight(sparseEachTrials)];

    ctxTbl = table( ...
        repmat(contextName, numel(quadList), 1), ...
        quadList, ...
        quadTypeList, ...
        dirList, ...
        'VariableNames', {'ContextColor', 'TargetQuad', 'QuadType', 'TargetDir'});
end

function dirVec = balancedLeftRight(count)
    halfCount = count / 2;
    dirVec = [repmat("Left", halfCount, 1); repmat("Right", halfCount, 1)];
    dirVec = dirVec(randperm(count));
end

function targetCellPool = initQuadrantTargetPools(quadrantCellIds)
    targetCellPool = cell(1, 4);
    for q = 1:4
        cells = quadrantCellIds{q};
        targetCellPool{q} = cells(randperm(numel(cells)));
    end
end

function [targetCell, distractorCells, targetCellPool, usedCells] = sampleNonRepeatingCells(targetQuad, quadrantCellIds, prevUsedCells, targetCellPool)
    % 1) 목표 T 셀: 해당 사분면 비복원 풀에서 직전 시행 미사용 셀 선택
    pool = targetCellPool{targetQuad};
    validIdx = find(~ismember(pool, prevUsedCells), 1, 'first');
    if isempty(validIdx)
        % 풀이 소진되거나 남은 셀이 직전 시행에 사용된 경우 새로 보충
        refill = quadrantCellIds{targetQuad};
        pool = refill(randperm(numel(refill)));
        validIdx = find(~ismember(pool, prevUsedCells), 1, 'first');
    end
    targetCell = pool(validIdx);
    pool(validIdx) = [];
    targetCellPool{targetQuad} = pool;

    % 2) 4개 사분면 각각 정확히 4개 자극 배치 (직전 시행 4칸 제외 21칸에서 추출)
    distractorCells = zeros(15, 1);
    cursor = 1;
    for q = 1:4
        available = setdiff(quadrantCellIds{q}, prevUsedCells);
        if q == targetQuad
            available = setdiff(available, targetCell);
            chosen = available(randperm(numel(available), 3));
            distractorCells(cursor:(cursor + 2)) = chosen;
            cursor = cursor + 3;
        else
            chosen = available(randperm(numel(available), 4));
            distractorCells(cursor:(cursor + 3)) = chosen;
            cursor = cursor + 4;
        end
    end

    usedCells = [targetCell; distractorCells];
end

function angles = sampleBalancedLOrientations()
    % 15개 방해자극 L을 0/90/180/270도에 (4, 4, 4, 3) 균형 배분 후 셔플
    baseAngles = [0, 90, 180, 270];
    counts = [4, 4, 4, 4];
    counts(randi(4)) = 3;
    angles = repelem(baseAngles, counts);
    angles = angles(randperm(15));
end

function allCoords = buildSearchArrayLineCoords(posX, posY, targetDir, distractorAngles, itemSizePx, strokeWidthPx)
    % 16개 자극(T 1개 + L 15개), 각 자극 2선분 -> 총 32선분(2 x 64 좌표 행렬)
    allCoords = zeros(2, 16 * 4);
    allCoords(:, 1:4) = buildTargetTLineCoords(posX(1), posY(1), itemSizePx, strokeWidthPx, targetDir);

    for idx = 1:15
        colStart = idx * 4 + 1;
        allCoords(:, colStart:(colStart + 3)) = ...
            buildDistractorLLineCoords(posX(idx + 1), posY(idx + 1), itemSizePx, strokeWidthPx, distractorAngles(idx));
    end
end

function tCoords = buildTargetTLineCoords(cx, cy, itemSizePx, strokeWidthPx, targetDir)
    % 외곽 크기가 정확히 itemSizePx x itemSizePx(30x30 px)가 되도록 반폭 보정
    halfExtent = itemSizePx / 2 - strokeWidthPx / 2;

    if targetDir == "Left"
        % 90도 기울어 바닥(줄기 끝)이 왼쪽을 향함 (⊣): 오른쪽 세로 막대 + 가로 줄기
        localXY = [ halfExtent,  halfExtent, -halfExtent,  halfExtent; ...
                   -halfExtent,  halfExtent,  0,           0];
    else
        % 90도 기울어 바닥(줄기 끝)이 오른쪽을 향함 (⊢): 왼쪽 세로 막대 + 가로 줄기
        localXY = [-halfExtent, -halfExtent, -halfExtent,  halfExtent; ...
                   -halfExtent,  halfExtent,  0,           0];
    end

    tCoords = localXY + [cx; cy];
end

function lCoords = buildDistractorLLineCoords(cx, cy, itemSizePx, strokeWidthPx, angleDeg)
    % 기본 0도 L: 왼쪽 세로 막대 + 아래쪽 가로 막대 (외곽 정확히 30x30 px)
    halfExtent = itemSizePx / 2 - strokeWidthPx / 2;
    baseLocalXY = [-halfExtent, -halfExtent, -halfExtent,  halfExtent; ...
                   -halfExtent,  halfExtent,  halfExtent,  halfExtent];

    rotMat = [cosd(angleDeg), -sind(angleDeg); ...
              sind(angleDeg),  cosd(angleDeg)];
    lCoords = rotMat * baseLocalXY + [cx; cy];
end

function verifyVisualSearchDesignTable(trialTable, whiteRichQuad, blackRichQuad, ...
    practiceTrials, numTrainingBlocks, trainingBlockTrials, numTestBlocks, testBlockTrials)
    % 시작 전 시행 수·Rich/Sparse/Uniform 비율 자동 검산 (가이드 1장 & 5-2)
    expectedTotal = practiceTrials + numTrainingBlocks * trainingBlockTrials + numTestBlocks * testBlockTrials;
    assert(height(trialTable) == expectedTotal, '전체 시행 수 불일치');

    % 훈련 단계 맥락별 Rich 50% / Sparse 각 16.67% 검산
    trainMask = (trialTable.Phase == "Training");
    trainTbl  = trialTable(trainMask, :);
    for cName = ["White", "Black"]
        if cName == "White", rQuad = whiteRichQuad; else, rQuad = blackRichQuad; end
        ctxTbl = trainTbl(trainTbl.ContextColor == cName, :);
        richRatio = mean(ctxTbl.TargetQuad == rQuad);
        assert(abs(richRatio - 0.50) < 1e-12, '훈련 Rich 비율 불일치: %.4f', richRatio);
        for sQuad = setdiff(1:4, rQuad)
            sparseRatio = mean(ctxTbl.TargetQuad == sQuad);
            assert(abs(sparseRatio - 1/6) < 1e-12, '훈련 Sparse 비율 불일치: %.4f', sparseRatio);
        end
    end

    % 검사 단계 네 사분면 25% 균등 검산
    testTbl = trialTable(trialTable.Phase == "Test", :);
    for q = 1:4
        testRatio = mean(testTbl.TargetQuad == q);
        assert(abs(testRatio - 0.25) < 1e-12, '검사 사분면 %d 비율 불일치: %.4f', q, testRatio);
    end
end

function waitForSpaceOrEsc(spaceKey, escKey)
    RestrictKeysForKbCheck([spaceKey, escKey]);
    while true
        [~, ~, keyCode] = KbCheck;
        if keyCode(escKey)
            RestrictKeysForKbCheck([]);
            error('사용자에 의해 중단되었습니다.');
        end
        if keyCode(spaceKey)
            KbReleaseWait;
            break;
        end
    end
    RestrictKeysForKbCheck([]);
end

function waitUntilTimeWithEsc(targetTime, escKey)
    while GetSecs < targetTime
        [~, ~, keyCode] = KbCheck;
        if keyCode(escKey)
            error('사용자에 의해 중단되었습니다.');
        end
    end
end

function filePath = saveSearchResultsCsv(logData, dataDir, subjectID, isAborted)
    resultTable = struct2table(logData, 'AsArray', true);
    timeStr     = char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
    if isAborted
        fileName = sprintf('%s_visual_search_result_%s_aborted.csv', subjectID, timeStr);
    else
        fileName = sprintf('%s_visual_search_result_%s.csv', subjectID, timeStr);
    end
    filePath = fullfile(dataDir, fileName);
    writetable(resultTable, filePath, 'Encoding', 'UTF-8');
end

function metaPath = saveSearchMetaMat(dataDir, subjectID, randomSeedInfo, ...
    whiteRichQuad, blackRichQuad, isShortDemoMode)
    timeStr  = char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
    metaPath = fullfile(dataDir, sprintf('%s_visual_search_meta_%s.mat', subjectID, timeStr));
    save(metaPath, 'subjectID', 'randomSeedInfo', 'whiteRichQuad', 'blackRichQuad', 'isShortDemoMode');
end

function printVisualSearchSummary(resultTable)
    % 벡터 논리 인덱싱 기반 단계·사분면 유형별 정답률·반응시간 요약 출력
    fprintf('\n=== [Visual Search 결과 요약] ===\n');
    phases = ["Practice", "Training", "Test"];
    for p = 1:numel(phases)
        phaseMask = (resultTable.Phase == phases(p));
        if ~any(phaseMask)
            continue;
        end
        subTbl = resultTable(phaseMask, :);
        quadTypes = unique(subTbl.QuadType, 'stable');
        for q = 1:numel(quadTypes)
            qMask = (subTbl.QuadType == quadTypes(q));
            meanAcc = mean(subTbl.Correct(qMask), 'omitnan') * 100;
            meanRT  = mean(subTbl.RT_sec(qMask), 'omitnan');
            fprintf('  %-8s | %-7s | N=%3d | Accuracy=%.1f%% | Mean RT=%.3fs\n', ...
                phases(p), quadTypes(q), sum(qMask), meanAcc, meanRT);
        end
    end
end
