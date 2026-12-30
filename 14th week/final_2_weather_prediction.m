% 2. A weather prediction Task
%
% 2.1 Stimuli
% - 길이가 같은 5개 선분의 패턴 8개
%   (수직 2개, 수직에서 105° 2개, 45° 1개)
% - 범주 간 공통 특징이 없도록 배치
% - 자극과 조건의 매칭은 참가자마다 랜덤 배정되지만, counterbalance되어야 한다.
%
% 2.2 Contingency condition
% - 범주는 Sun과 Rain으로 나뉜다.
% - 확정 자극(2개): 항상 같은 결과와 연결
%   (1개는 항상 sun, 1개는 항상 rain)
% - 확률 자극(4개): sun/rain이 각각 90/10, 80/20인 자극 각 1개, 그 반대도 각 1개씩
% - 랜덤 자극(2개): sun/rain이 50%씩 나오는 자극 2개
% - 기저선: 고정점(+)만 나오고 반응을 하지 않는 시행
%
% 2.3 Procedure
% (1) 시행 내 타임라인
% - 자극 제시+응답: 2,000ms
% - 빈 화면: 250ms
% - 피드백(Correct!/Incorrect): 500ms
% - 빈 화면: 250ms
% - 기저선 시행은 별도 반응이나 피드백 없이 3,000ms동안 제시
% (2) 전체 시행 절차
% - 총 640시행: 기저선 160, 확정 자극 시행 120, 확률 자극 시행 240, 랜덤 120
%
% 2.3 기타
% - 시행 순서는 유형이 최대한 연속으로 나오지 않도록 한다.
% - 자동으로 시행이 넘어가되, 쉬는 시간을 제시하거나 매 시행마다 스페이스바를 누르는 등의
%   절차는 자유
% - Sun과 rain에 대응하는 키보드도 자유롭게 설정
%
% [그림] 자극 예시: Final Test.pdf p.2 참고
%
% -------------------------------------------------------------------------
% [참고] 자가 설계 가이드: 14th week/final_2_weather_prediction_guide.md
% [공통 안내 - Final Test.pdf p.4 <실험 문제에 대한 추가 정보>]
% - 가능한 조건과 실험 상황이 pseudorandom 및 counterbalance되는지 확인하기
% - 데이터 파일도 저장
% - 전체 실험이 돌아가는지 확인 후, 발표 때는 블록 수, 시행 수 등을 줄여오기
% - 구체적인 내용이 없으면 스스로 생각하기
%
% =========================================================================
% [구현 초안 v2 안내 — Issue #24 한시적 예외 · 원논문(4블록) & PTB-3 정합화]
% 1. 원논문 및 표준 절차 근거
%    - 본 과제 스펙의 직접 출처:
%      Seger, C. A., & Cincotta, C. M. (2005). The roles of the caudate
%      nucleus in human classification learning. The Journal of Neuroscience,
%      25(11), 2941-2951. https://doi.org/10.1523/JNEUROSCI.3401-04.2005
%    - 배경 원논문(최초 4카드 14조합 WPT, 참고용):
%      Knowlton, B. J., Squire, L. R., & Gluck, M. A. (1994). Probabilistic
%      classification learning in amnesia. Learning & Memory, 1(2), 106-120.
%      https://doi.org/10.1101/lm.1.2.106
%
% 2. 사용된 PTB-3 핵심 함수 (가이드 2장 준수)
%    - 화면·색상: PsychDefaultSetup(1), WhiteIndex, BlackIndex, GrayIndex,
%      Screen('OpenWindow'), Screen('BlendFunction'), Priority, RectCenter
%    - 자극·텍스트: Screen('DrawLines', ..., [centerX, centerY], 2) (PTB-3
%      중심 오프셋 + OpenGL 안티앨리어싱 스무딩), Screen('FillRect'),
%      DrawFormattedText
%    - 타이밍·입력: Screen('GetFlipInterval'), Screen('Flip', window, when),
%      KbName, KbCheck, KbReleaseWait, RestrictKeysForKbCheck, GetSecs
%
% 3. 원논문(Seger & Cincotta, 2005) vs 과제 스펙 정합 및 차이
%    - [4블록 층화 구조 — 원논문 정합] 본 실험 640시행을 4블록 x 160시행으로
%      층화해 매 블록마다 기저선 40 + 8개 자극 각 15회(총 160시행)가 균등
%      배치되며, 전체 Sun/Rain 확률 개수(60/0, 54/6, 48/12, 30/30)는 정확히
%      보존됩니다. 학습 곡선 분석을 위해 Block과 OptimalChoice(우세 범주
%      선택 여부)를 CSV에 함께 기록합니다.
%    - [기저선 길이 차이] 원논문은 optseq2로 1,500~4,500 ms 지터를 주었으나,
%      본 과제는 3,000 ms 고정으로 명시되어 있어 과제 스펙(3,000 ms 고정)을
%      따릅니다.
%    - [2,000 ms 응답 구간 유지 — 방식 A] 기저선(3,000 ms)과 일반 시행 총
%      길이(2,000+250+500+250 = 3,000 ms)를 맞추기 위해 조기 응답 시에도
%      최초 응답·RT만 기록하고 2,000 ms를 모두 유지합니다.
%    - [연속 동일 유형 방지] 원논문은 인접 동일 유형이 가끔 나올 수 있도록
%      허용했으나, 과제 스펙 및 가이드 5-2 검산 기준에 따라 블록 경계 포함
%      전체 시행에서 인접 TrialType 연속 0회 및 동일 StimID 연속 0회를 보장
%      합니다.
%    - [Counterbalance] 참가자 번호(subjectNumber) 기준 8x8 Latin square로
%      8개 자극 <-> 8개 조건을 8명마다 정확히 1회씩 균형 배정합니다.
%
% 4. TODO [이미지/좌표 자극 협의 대기 — Issue #24]
%    - buildPlaceholderStimulusPatterns()의 8개 패턴 좌표 표는 Final Test.pdf
%      p.2 그림(및 Seger & Cincotta, 2005 Fig. 1) 확인 전 임시 플레이스홀더
%      입니다(모든 패턴 동일 길이 5선분: 수직 0도 2개, ±105도 2개, 45도 1개).
%
% 5. 헤드리스 검증 한계
%    - 640시행 4블록 층화 수치, 확률 개수, 블록 경계 포함 연속 0회, 8x8
%      counterbalance는 MATLAB R2022a에서 검증했으나, PTB-3 창 렌더링·8개
%      선분 패턴 시각 확인·프레임 타이밍은 로컬 GUI에서 직접 확인하세요.
% =========================================================================

%% [Part 1] 기본 환경 초기화 및 상단 설정 파라미터
clear;
clc;
close all;
sca;

% -------------------------------------------------------------------------
% ★ [실험/발표 전환 스위치] — 발표 시 아래 파라미터만 바꾸면 축소 실행됩니다
% -------------------------------------------------------------------------
subjectNumber   = 1;      % 참가자 번호 (1~8 순환으로 8x8 counterbalance 결정)
subjectID       = sprintf('S%02d', subjectNumber);
isShortDemoMode = false;  % false: 본 실험 640시행(4블록) / true: 발표용 축소 106시행(2블록)

[trialsPerStimulus, baselineTrials, numBlocks] = getWeatherBlockConfig(isShortDemoMode);

% 시행 내 타이밍 파라미터 (초 단위 — 과제 2.3 스펙 기준)
stimDurationSec     = 2.00; % 자극 제시 + 응답 가능 구간
blankBeforeFbSec    = 0.25; % 자극 후 빈 화면
feedbackDurationSec = 0.50; % 피드백 제시
blankAfterFbSec     = 0.25; % 피드백 후 빈 화면 (합계 3.00초)
baselineDurationSec = 3.00; % 기저선 고정점 유지 시간 (과제 스펙: 3,000ms 고정)

% 자극 그리기 파라미터
segmentLengthPx = 60;  % 5개 선분의 공통 길이 (px)
segmentWidthPx  = 4;   % 선분 두께 (px)
fixationHalfPx  = 24;  % 기저선 큰 고정점(+) 반길이 (px)
fixationWidthPx = 4;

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

%% [Part 2] 8개 자극 패턴, Counterbalance 매핑, 4블록 층화 시행표 사전 생성
% 1) 8개 자극 패턴 정의 (TODO: Final Test.pdf p.2 확인 후 좌표 확정)
stimPatterns = buildPlaceholderStimulusPatterns();

% 2) 참가자 번호 기반 8x8 Latin Square Counterbalance (자극 1~8 <-> 조건 1~8)
[counterbalanceGroup, conditionDefs, stimToCondMap] = ...
    buildCounterbalancedMapping(subjectNumber);

% 3) 전체 시행표 생성 (블록별 층화 + 정확한 확률 라벨 + 블록 경계 포함 연속 0회)
trialTable = buildWeatherTrialTable( ...
    trialsPerStimulus, baselineTrials, numBlocks, conditionDefs, stimToCondMap);
totalTrials = height(trialTable);

% 4) 시작 전 설계표 자동 검산 (오류 시 창을 열기 전에 즉시 감지)
verifyWeatherDesignTable(trialTable, trialsPerStimulus, baselineTrials, numBlocks);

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
    whiteColor   = WhiteIndex(screenNumber);
    blackColor   = BlackIndex(screenNumber);
    grayColor    = round(GrayIndex(screenNumber));

    [window, windowRect] = Screen('OpenWindow', screenNumber, grayColor, openWindowRect);
    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');
    Screen('TextSize', window, 26);
    HideCursor;
    Priority(MaxPriority(window));

    [centerX, centerY] = RectCenter(windowRect);
    ifi = Screen('GetFlipInterval', window);

    % 응답 키 설정 (과제 2.3: 자유 설정 — F=Sun, J=Rain)
    sunKey   = KbName('f');
    rainKey  = KbName('j');
    spaceKey = KbName('space');
    escKey   = KbName('ESCAPE');

    % 기저선 고정점(+) 상대 좌표 (DrawLines center 인자 [centerX, centerY] 사용)
    fixationCoords = [-fixationHalfPx, fixationHalfPx, 0, 0; ...
                       0,              0,             -fixationHalfPx, fixationHalfPx];

    % 8개 자극 패턴의 상대 선분 좌표를 미리 계산 (2 x 10 행렬 x 8개)
    precomputedPatterns = cell(1, 8);
    for sIdx = 1:8
        precomputedPatterns{sIdx} = buildPatternRelativeLineCoords(stimPatterns(sIdx), segmentLengthPx);
    end

    KbReleaseWait;

    %% [Part 4] 시작 안내 화면
    introText = sprintf([ ...
        'Weather Prediction Task (%d trials across %d blocks)\n\n' ...
        'Predict whether each 5-line pattern leads to SUN or RAIN.\n\n' ...
        'F key = SUN     |     J key = RAIN\n' ...
        'When a "+" cross appears, just look at it (no response).\n\n' ...
        'Respond within 2 seconds. Press ESC anytime to abort.\n\n' ...
        'Press SPACE to start Block 1'], totalTrials, numBlocks);

    Screen('FillRect', window, grayColor);
    DrawFormattedText(window, introText, 'center', 'center', whiteColor);
    Screen('Flip', window);
    waitForSpaceOrEsc(spaceKey, escKey);

    %% [Part 5] 메인 실험 루프 (시간 순서에 따른 시행 제시)
    previousBlock = 1;

    for trialIdx = 1:totalTrials
        currentTrial = trialTable(trialIdx, :);
        blockNum     = currentTrial.Block;
        trialType    = currentTrial.TrialType;
        stimID       = currentTrial.StimID;
        contingency  = currentTrial.Contingency;
        majorityCat  = currentTrial.MajorityCategory;
        trueOutcome  = currentTrial.TrueOutcome;

        % 블록 전환 시 휴식 화면 (Seger & Cincotta 4블록 구조 대응)
        if blockNum ~= previousBlock
            breakText = sprintf([ ...
                'Block %d / %d completed! (%d / %d trials)\n\n' ...
                'Rest your eyes and press SPACE to start Block %d.'], ...
                previousBlock, numBlocks, trialIdx - 1, totalTrials, blockNum);
            Screen('FillRect', window, grayColor);
            DrawFormattedText(window, breakText, 'center', 'center', whiteColor);
            Screen('Flip', window);
            waitForSpaceOrEsc(spaceKey, escKey);
            previousBlock = blockNum;
        end

        if trialType == "Baseline"
            % -------------------------------------------------------------
            % [기저선 시행] 고정점(+) 3,000 ms 고정 제시 (무응답·무피드백)
            % -------------------------------------------------------------
            Screen('FillRect', window, grayColor);
            Screen('DrawLines', window, fixationCoords, fixationWidthPx, blackColor, [centerX, centerY], 2);
            baselineOnset = Screen('Flip', window);

            waitUntilTimeWithEsc(baselineOnset + baselineDurationSec - 0.5 * ifi, escKey);

            responseKey      = "None";
            responseCategory = "None";
            isCorrect        = NaN;
            isOptimalChoice  = NaN;
            reactionTimeSec  = NaN;
        else
            % -------------------------------------------------------------
            % [일반 시행] 자극+응답(2,000ms) -> 빈 화면(250ms)
            %             -> 피드백(500ms) -> 빈 화면(250ms)
            % -------------------------------------------------------------
            KbReleaseWait;

            % 1) 5개 선분 자극 제시 + 응답 대기 (고정 2,000 ms 유지)
            Screen('FillRect', window, grayColor);
            Screen('DrawLines', window, precomputedPatterns{stimID}, ...
                segmentWidthPx, blackColor, [centerX, centerY], 2);
            DrawFormattedText(window, 'F: SUN          J: RAIN', ...
                'center', centerY + 200, whiteColor);
            stimOnset = Screen('Flip', window);

            responseKey      = "None";
            responseCategory = "None";
            reactionTimeSec  = NaN;
            hasResponded     = false;
            responseDeadline = stimOnset + stimDurationSec - 0.5 * ifi;

            RestrictKeysForKbCheck([sunKey, rainKey, escKey]);
            while GetSecs < responseDeadline
                [keyIsDown, keyTime, keyCode] = KbCheck;
                if ~keyIsDown
                    continue;
                end
                if keyCode(escKey)
                    error('사용자에 의해 중단되었습니다.');
                end
                if ~hasResponded
                    if keyCode(sunKey)
                        responseKey      = "F";
                        responseCategory = "Sun";
                        reactionTimeSec  = keyTime - stimOnset;
                        hasResponded     = true;
                    elseif keyCode(rainKey)
                        responseKey      = "J";
                        responseCategory = "Rain";
                        reactionTimeSec  = keyTime - stimOnset;
                        hasResponded     = true;
                    end
                end
            end
            RestrictKeysForKbCheck([]);

            % 2) 빈 화면 (250 ms)
            Screen('FillRect', window, grayColor);
            blank1Onset = Screen('Flip', window, stimOnset + stimDurationSec - 0.5 * ifi);

            % 3) 피드백 판정 및 제시 (500 ms)
            if ~hasResponded
                isCorrect     = 0;
                feedbackText  = 'No Response';
                feedbackColor = [255, 220, 80];
            elseif responseCategory == trueOutcome
                isCorrect     = 1;
                feedbackText  = 'Correct!';
                feedbackColor = [40, 220, 80];
            else
                isCorrect     = 0;
                feedbackText  = 'Incorrect';
                feedbackColor = [240, 70, 70];
            end

            % 원논문 학습 지표: 우세 범주(MajorityCategory) 선택 여부 (Random은 NaN)
            if majorityCat == "None"
                isOptimalChoice = NaN;
            elseif ~hasResponded
                isOptimalChoice = 0;
            else
                isOptimalChoice = double(responseCategory == majorityCat);
            end

            Screen('FillRect', window, grayColor);
            DrawFormattedText(window, feedbackText, 'center', 'center', feedbackColor);
            feedbackOnset = Screen('Flip', window, blank1Onset + blankBeforeFbSec - 0.5 * ifi);

            % 4) 피드백 후 빈 화면 (250 ms)
            Screen('FillRect', window, grayColor);
            blank2Onset = Screen('Flip', window, feedbackOnset + feedbackDurationSec - 0.5 * ifi);
            waitUntilTimeWithEsc(blank2Onset + blankAfterFbSec - 0.5 * ifi, escKey);
        end

        % 5) 시행 결과 1행 기록 (가이드 5-1 영문 컬럼명 + Block/OptimalChoice 추가)
        logData(trialIdx).SubjectID           = string(subjectID);
        logData(trialIdx).SubjectNumber       = subjectNumber;
        logData(trialIdx).CounterbalanceGroup = counterbalanceGroup;
        logData(trialIdx).Block               = blockNum;
        logData(trialIdx).Trial               = trialIdx;
        logData(trialIdx).TrialType           = trialType;
        logData(trialIdx).StimID              = stimID;
        logData(trialIdx).Contingency         = contingency;
        logData(trialIdx).MajorityCategory    = majorityCat;
        logData(trialIdx).TrueOutcome         = trueOutcome;
        logData(trialIdx).RespKey             = responseKey;
        logData(trialIdx).RespCategory        = responseCategory;
        logData(trialIdx).Correct             = isCorrect;
        logData(trialIdx).OptimalChoice       = isOptimalChoice;
        logData(trialIdx).RT_sec              = reactionTimeSec;
    end

    %% [Part 6] 종료 안내 화면 및 결과 CSV 저장
    Screen('FillRect', window, grayColor);
    DrawFormattedText(window, 'Experiment Finished! Thank you.', 'center', 'center', whiteColor);
    endOnset = Screen('Flip', window);
    Screen('FillRect', window, grayColor);
    Screen('Flip', window, endOnset + 2.0 - 0.5 * ifi);

    savedCsvPath  = saveWeatherResultsCsv(logData, dataDir, subjectID, false);
    savedMetaPath = saveWeatherMetaMat(dataDir, subjectID, randomSeedInfo, ...
        counterbalanceGroup, conditionDefs, stimToCondMap, isShortDemoMode);

    %% [Part 7] 정상 종료 및 자원 해제
    RestrictKeysForKbCheck([]);
    Priority(0);
    fclose('all');
    sca;
    ShowCursor;

    fprintf('Weather Prediction Task 완료!\n');
    fprintf('결과 CSV: %s\n', savedCsvPath);
    fprintf('매핑 메타: %s\n', savedMetaPath);
    printWeatherSummary(struct2table(logData, 'AsArray', true));

catch errorInfo
    % 1순위: 화면·커서·키 잠금·우선순위 복구
    RestrictKeysForKbCheck([]);
    Priority(0);
    fclose('all');
    sca;
    ShowCursor;

    % 2순위: ESC 중단/에러 시 그때까지의 결과 안전 저장
    if exist('logData', 'var') && ~isempty(logData)
        abortCsvPath = saveWeatherResultsCsv(logData, dataDir, subjectID, true);
        fprintf('중단 전까지의 결과가 저장되었습니다: %s\n', abortCsvPath);
    end

    rethrow(errorInfo);
end

%% =========================================================================
% [로컬 헬퍼 함수] — 블록 설정, 자극 정의, Counterbalance, 층화 제약 셔플, 검산
% =========================================================================

function [trialsPerStimulus, baselineTrials, numBlocks] = getWeatherBlockConfig(isShortDemoMode)
    if isShortDemoMode
        trialsPerStimulus = 10;  % 8자극 x 10 = 80 (90/10=9/1, 80/20=8/2, 50/50=5/5)
        baselineTrials    = 26;  % 총 106시행 (2블록 x 53시행)
        numBlocks         = 2;
    else
        trialsPerStimulus = 60;  % 8자극 x 60 = 480 (확정120, 확률240, 랜덤120)
        baselineTrials    = 160; % 총 640시행 (Seger & Cincotta 4블록 x 160시행)
        numBlocks         = 4;
    end
end

function stimPatterns = buildPlaceholderStimulusPatterns()
    % TODO [TBD - 이미지 자극 협의 Issue #24]:
    %   Final Test.pdf p.2 자극 그림(및 Seger & Cincotta, 2005 Fig. 1) 확인 후
    %   아래 8개 패턴의 (dx, dy, angleDeg) 좌표 표를 최종 값으로 확정하세요.
    %
    % 각도 규칙: 0도 = 수직(위-아래), 시계방향 양수(+).
    %   - 모든 8개 패턴은 길이가 같은 5개 선분으로 구성:
    %     수직(0도) 2개, 수직에서 ~105도(+105도/-105도) 2개, 45도 1개.
    patternSpecs = { ...
        % [dx_px,  dy_px,  angleDeg] (행 1~5 = 선분 5개)
        [-75, -35,   0;  -20,  40,   0;   35, -45, 105;   65,  30, -105;   0,  -5,  45]; % Stim 1 (TBD)
        [-65,  35,   0;   70, -30,   0;  -35, -45, 105;   20,  45, -105;  10, -10,  45]; % Stim 2 (TBD)
        [-45, -55,   0;   45,  55,   0;  -65,  25, -105;  65, -25,  105;   0,   0,  45]; % Stim 3 (TBD)
        [-80,   0,   0;   80,   0,   0;    0, -60, 105;    0,  60, -105;  20, -15,  45]; % Stim 4 (TBD)
        [-30, -60,   0;   30, -60,   0;  -65,  35, 105;   65,  35, -105;   0,  15,  45]; % Stim 5 (TBD)
        [-30,  60,   0;   30,  60,   0;  -65, -35, -105;  65, -35,  105;   0, -15,  45]; % Stim 6 (TBD)
        [-70, -45,   0;   15,  50,   0;   60, -50, -105; -35,  20,  105;  45,  15,  45]; % Stim 7 (TBD)
        [ 70,  45,   0;  -15, -50,   0;  -60,  50,  105;  35, -20, -105; -45, -15,  45]  % Stim 8 (TBD)
    };

    stimPatterns = struct('dx', {}, 'dy', {}, 'angleDeg', {});
    for idx = 1:numel(patternSpecs)
        spec = patternSpecs{idx};
        stimPatterns(idx).dx       = spec(:, 1)';
        stimPatterns(idx).dy       = spec(:, 2)';
        stimPatterns(idx).angleDeg = spec(:, 3)';
    end
end

function relCoords = buildPatternRelativeLineCoords(patternStruct, segmentLengthPx)
    % 5개 선분의 중심 기준 상대 양 끝점 좌표를 2 x 10 행렬(Screen('DrawLines')용)로 계산
    halfLen = segmentLengthPx / 2;
    deltaX  = halfLen * sind(patternStruct.angleDeg);
    deltaY  = -halfLen * cosd(patternStruct.angleDeg);

    numSegments = numel(patternStruct.dx);
    relCoords   = zeros(2, numSegments * 2);
    startCols   = 1:2:(numSegments * 2);
    endCols     = 2:2:(numSegments * 2);

    relCoords(1, startCols) = patternStruct.dx - deltaX;
    relCoords(2, startCols) = patternStruct.dy - deltaY;
    relCoords(1, endCols)   = patternStruct.dx + deltaX;
    relCoords(2, endCols)   = patternStruct.dy + deltaY;
end

function [counterbalanceGroup, conditionDefs, stimToCondMap] = buildCounterbalancedMapping(subjectNumber)
    % 8개 확률 조건 정의 (Seger & Cincotta, 2005 / 과제 2.2)
    conditionDefs = table( ...
        (1:8)', ...
        ["Deterministic"; "Deterministic"; "Probabilistic"; "Probabilistic"; ...
         "Probabilistic"; "Probabilistic"; "Random";        "Random"], ...
        ["100_0"; "0_100"; "90_10"; "80_20"; "20_80"; "10_90"; "50_50_A"; "50_50_B"], ...
        [1.0; 0.0; 0.9; 0.8; 0.2; 0.1; 0.5; 0.5], ...
        ["Sun"; "Rain"; "Sun"; "Sun"; "Rain"; "Rain"; "None"; "None"], ...
        'VariableNames', {'CondID', 'TrialType', 'Contingency', 'SunProb', 'MajorityCategory'});

    % 8x8 균형 Latin square (비순차 고정 치환 -> 참가자 8명마다 모든 자극-조건 1회 균형)
    baseOrder = [3, 7, 1, 6, 4, 8, 2, 5];
    counterbalanceGroup = mod(subjectNumber - 1, 8) + 1;
    stimToCondMap = circshift(baseOrder, [0, counterbalanceGroup - 1]);
end

function trialTable = buildWeatherTrialTable(trialsPerStimulus, baselineTrials, numBlocks, conditionDefs, stimToCondMap)
    assert(mod(trialsPerStimulus, numBlocks) == 0, '자극당 시행 수는 블록 수로 나누어떨어져야 합니다.');
    assert(mod(baselineTrials, numBlocks) == 0,    '기저선 시행 수는 블록 수로 나누어떨어져야 합니다.');

    perBlockStimTrials = trialsPerStimulus / numBlocks;
    perBlockBaseline   = baselineTrials / numBlocks;

    % 1) 각 자극(1~8)의 전체 Sun/Rain 라벨을 정확한 개수로 만든 뒤 블록별 균등 분배
    stimBlockRows = cell(numBlocks, 8);
    for stimID = 1:8
        condID   = stimToCondMap(stimID);
        condRow  = conditionDefs(condID, :);
        sunCount = round(trialsPerStimulus * condRow.SunProb);

        % 전체 개수는 정확히 보존하되 블록 간 Sun/Rain 비율도 균형 있게 배분
        sunPerBlock = splitIntegerEvenly(sunCount, numBlocks);
        sunPerBlock = sunPerBlock(randperm(numBlocks));

        for b = 1:numBlocks
            bSun  = sunPerBlock(b);
            bRain = perBlockStimTrials - bSun;
            outcomes = [repmat("Sun", bSun, 1); repmat("Rain", bRain, 1)];
            outcomes = outcomes(randperm(perBlockStimTrials));

            stimBlockRows{b, stimID} = table( ...
                repmat(b, perBlockStimTrials, 1), ...
                repmat(condRow.TrialType, perBlockStimTrials, 1), ...
                repmat(stimID, perBlockStimTrials, 1), ...
                repmat(condRow.Contingency, perBlockStimTrials, 1), ...
                repmat(condRow.MajorityCategory, perBlockStimTrials, 1), ...
                outcomes, ...
                'VariableNames', {'Block', 'TrialType', 'StimID', 'Contingency', 'MajorityCategory', 'TrueOutcome'});
        end
    end

    % 2) 블록별로 인접 TrialType 연속 0회 제약 배치 (블록 경계 직전 유형도 이어서 배제)
    typeNames = ["Deterministic", "Probabilistic", "Random", "Baseline"];
    blockTables = cell(numBlocks, 1);
    prevTypeIdxAcrossBlocks = 0;

    for b = 1:numBlocks
        activeBlock = vertcat(stimBlockRows{b, :});
        baseBlock = table( ...
            repmat(b, perBlockBaseline, 1), ...
            repmat("Baseline", perBlockBaseline, 1), ...
            zeros(perBlockBaseline, 1), ...
            repmat("Baseline", perBlockBaseline, 1), ...
            repmat("None", perBlockBaseline, 1), ...
            repmat("None", perBlockBaseline, 1), ...
            'VariableNames', {'Block', 'TrialType', 'StimID', 'Contingency', 'MajorityCategory', 'TrueOutcome'});

        typePools = cell(1, 4);
        for k = 1:4
            if typeNames(k) == "Baseline"
                typePools{k} = baseBlock;
            else
                poolTbl = activeBlock(activeBlock.TrialType == typeNames(k), :);
                typePools{k} = poolTbl(randperm(height(poolTbl)), :);
            end
        end

        orderedTypeIdx = scheduleNonConsecutiveTypes(cellfun(@height, typePools), prevTypeIdxAcrossBlocks);
        prevTypeIdxAcrossBlocks = orderedTypeIdx(end);

        blockLen = numel(orderedTypeIdx);
        poolCursor = ones(1, 4);
        bTrialType   = strings(blockLen, 1);
        bStimID      = zeros(blockLen, 1);
        bContingency = strings(blockLen, 1);
        bMajorityCat = strings(blockLen, 1);
        bTrueOutcome = strings(blockLen, 1);

        for t = 1:blockLen
            k = orderedTypeIdx(t);
            rowIdx = poolCursor(k);
            poolCursor(k) = rowIdx + 1;

            chosenRow = typePools{k}(rowIdx, :);
            bTrialType(t)   = chosenRow.TrialType;
            bStimID(t)      = chosenRow.StimID;
            bContingency(t) = chosenRow.Contingency;
            bMajorityCat(t) = chosenRow.MajorityCategory;
            bTrueOutcome(t) = chosenRow.TrueOutcome;
        end

        blockTables{b} = table( ...
            repmat(b, blockLen, 1), bTrialType, bStimID, bContingency, bMajorityCat, bTrueOutcome, ...
            'VariableNames', {'Block', 'TrialType', 'StimID', 'Contingency', 'MajorityCategory', 'TrueOutcome'});
    end

    trialTable = vertcat(blockTables{:});
end

function parts = splitIntegerEvenly(totalVal, numParts)
    baseVal = floor(totalVal / numParts);
    remVal  = totalVal - baseVal * numParts;
    parts   = repmat(baseVal, 1, numParts);
    parts(1:remVal) = parts(1:remVal) + 1;
end

function typeSequence = scheduleNonConsecutiveTypes(initialCounts, initialPrevType)
    % 수학적 보장 조건(max(counts) <= ceil(total/2)) 하에서
    % 블록 경계 포함 인접 시행 TrialType 연속 0회를 보장하는 가중 무작위 배치
    remaining    = initialCounts(:)';
    totalCount   = sum(remaining);
    typeSequence = zeros(totalCount, 1);
    prevType     = initialPrevType;

    for pos = 1:totalCount
        slotsLeft  = totalCount - pos + 1;
        candidates = find(remaining > 0 & (1:numel(remaining)) ~= prevType);

        urgentTypes = candidates(remaining(candidates) >= ceil(slotsLeft / 2));
        if ~isempty(urgentTypes)
            chosenType = urgentTypes(randi(numel(urgentTypes)));
        else
            weights = remaining(candidates);
            cumWeights = cumsum(weights) / sum(weights);
            cumWeights(end) = 1.0;
            chosenType = candidates(find(rand <= cumWeights, 1, 'first'));
        end

        typeSequence(pos) = chosenType;
        remaining(chosenType) = remaining(chosenType) - 1;
        prevType = chosenType;
    end
end

function verifyWeatherDesignTable(trialTable, trialsPerStimulus, baselineTrials, numBlocks)
    % 실험 시작 전 핵심 수치·블록 층화·연속성 검산 (가이드 1장 & 5-2)
    expectedTotal = 8 * trialsPerStimulus + baselineTrials;
    assert(height(trialTable) == expectedTotal, '전체 시행 수 불일치');
    assert(sum(trialTable.TrialType == "Baseline")      == baselineTrials,        '기저선 시행 수 불일치');
    assert(sum(trialTable.TrialType == "Deterministic") == 2 * trialsPerStimulus, '확정 시행 수 불일치');
    assert(sum(trialTable.TrialType == "Probabilistic") == 4 * trialsPerStimulus, '확률 시행 수 불일치');
    assert(sum(trialTable.TrialType == "Random")        == 2 * trialsPerStimulus, '랜덤 시행 수 불일치');

    % 블록별 균등 층화 확인
    expectedPerBlock = expectedTotal / numBlocks;
    for b = 1:numBlocks
        blkMask = (trialTable.Block == b);
        assert(sum(blkMask) == expectedPerBlock, '블록 %d 시행 수 불일치', b);
    end

    consecutiveSameType = sum(trialTable.TrialType(2:end) == trialTable.TrialType(1:end-1));
    assert(consecutiveSameType == 0, '인접 시행 TrialType 연속 발생: %d회', consecutiveSameType);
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

function filePath = saveWeatherResultsCsv(logData, dataDir, subjectID, isAborted)
    resultTable = struct2table(logData, 'AsArray', true);
    timeStr     = char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
    if isAborted
        fileName = sprintf('%s_weather_result_%s_aborted.csv', subjectID, timeStr);
    else
        fileName = sprintf('%s_weather_result_%s.csv', subjectID, timeStr);
    end
    filePath = fullfile(dataDir, fileName);
    writetable(resultTable, filePath, 'Encoding', 'UTF-8');
end

function metaPath = saveWeatherMetaMat(dataDir, subjectID, randomSeedInfo, ...
    counterbalanceGroup, conditionDefs, stimToCondMap, isShortDemoMode)
    timeStr  = char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
    metaPath = fullfile(dataDir, sprintf('%s_weather_meta_%s.mat', subjectID, timeStr));
    save(metaPath, 'subjectID', 'randomSeedInfo', 'counterbalanceGroup', ...
        'conditionDefs', 'stimToCondMap', 'isShortDemoMode');
end

function printWeatherSummary(resultTable)
    % 벡터 논리 인덱싱 기반 시행 유형별 피드백 정답률·우세범주 선택률·RT 요약
    activeTypes = ["Deterministic", "Probabilistic", "Random"];
    fprintf('\n=== [Weather Prediction 결과 요약] ===\n');
    for k = 1:numel(activeTypes)
        typeMask = (resultTable.TrialType == activeTypes(k));
        if any(typeMask)
            meanAcc = mean(resultTable.Correct(typeMask), 'omitnan') * 100;
            meanOpt = mean(resultTable.OptimalChoice(typeMask), 'omitnan') * 100;
            meanRT  = mean(resultTable.RT_sec(typeMask), 'omitnan');
            fprintf('  %-14s | N=%3d | FeedbackAcc=%.1f%% | Optimal=%.1f%% | Mean RT=%.3fs\n', ...
                activeTypes(k), sum(typeMask), meanAcc, meanOpt, meanRT);
        end
    end
end
