% 1. Making Mooney Face
% ※ 오른쪽에 있는 얼굴 그림들을 Mooney face라고 부른다. 누군가의 컬러 얼굴 사진을
% Mooney face로 만들 것.
% 1.1. 컬러 얼굴 사진을 구한다.
% 1.2. Matlab에서 얼굴을 흑백으로 불러온다.
% 1.3. psychophysics toolbox 함수를 이용하여 Mooney face로 변환한다.
% 1.4. 변환된 Mooney face를 jpg file로 저장한다.
%
% -------------------------------------------------------------------------
% [참고] 자가 설계 가이드: 14th week/final_1_mooney_face_guide.md
%
% =========================================================================
% [구현 초안 v2 안내 — Issue #24 한시적 예외 · PTB-3 GPU 변환 파이프라인]
% 1. 원논문 및 표준 절차 근거
%    - Mooney, C. M. (1957). Age in the development of closure ability in
%      children. Canadian Journal of Psychology, 11(4), 219-226.
%      https://doi.org/10.1037/h0083717
%    - Mooney, C. M., & Ferguson, G. A. (1951). A new closure test.
%      Canadian Journal of Psychology, 5(3), 129-133.
%      https://doi.org/10.1037/h0083540
%    - Reining, L. C., & Wallis, T. S. A. (2024). A psychophysical
%      evaluation of techniques for Mooney image generation. PeerJ, 12,
%      e18059. https://doi.org/10.7717/peerj.18059
%    - 표준 생성 절차: 컬러 얼굴 사진 -> 흑백(grayscale) 로드 -> 저역통과
%      가우시안 블러(4*sigma 절단, 세부 질감 제거) -> 블러 후 영상 기반
%      전역 임계값(기본: 평균 mean, 대안: Otsu) 2치화(순흑 0 / 순백 255)
%      -> 원본 해상도 순수 2치화 .jpg 저장.
%
% 2. 과제 1.3 "Psychtoolbox 함수를 이용하여 Mooney face로 변환" 구현 방식
%    - Psychtoolbox-3에는 'MakeMooneyFace()' 같은 단일 전용 함수는 없으나,
%      공식 GPU 이미지 처리 파이프라인(PsychGLImageProcessing + 내장 GLSL
%      셰이더)으로 블러와 이진화 변환 자체를 PTB-3 함수 안에서 수행할 수
%      있습니다 (가이드 1장 해석 B + 해석 C 결합; 공식 FastFilteredNoiseDemo,
%      PsychImaging.m, FloatTextureDemo.m 패턴 기준):
%      1) InitializeMatlabOpenGL([], [], 1) + PsychImaging('OpenWindow')
%      2) Screen('MakeTexture') — 흑백 얼굴 이미지를 GPU 텍스처로 업로드
%      3) CreateGLOperator(window, kPsychNeed32BPCFloat)
%         + Add2DSeparableConvolutionToGLOperator(..., kernel1D, kernel1D')
%         + Screen('TransformTexture') — PTB-3 GPU 2패스 가우시안 블러(4*sigma)
%      4) LoadGLSLProgramFromFiles('ScaleAndBiasShader', 1) (PTB-3 기본 내장
%         셰이더: f(g) = (g + prescaleoffset) * scalefactor + postscaleoffset)
%         + CreateGLOperator(window, 0, thresholdShader)
%         + Screen('TransformTexture') — PTB-3 GPU 2치화(8비트 클램핑 -> 0/255)
%      5) 저장 시 Screen('GetImage', mooneyTexture)로 오프스크린 텍스처에서
%         원본 해상도의 순수 2치화(0/255) 행렬을 직접 추출해 imwrite(.jpg)
%         (드라이버 제약 시에만 filterMode=0 최근접 보간 화면 캡처 폴백).
%    - [하드웨어 안전 폴백] 구형 Intel Mac OpenGL 드라이버 등에서 GLSL
%      오퍼레이터 컴파일이 실패할 경우에만 경고 출력 후 CPU 블러/이진화 +
%      PTB-3 MakeTexture/DrawTexture/GetImage 경로로 자동 전환합니다.
%
% 3. 원논문 vs 과제 스펙 차이
%    - 원논문(Mooney, 1957)은 수십 장의 흑백 이진 얼굴로 지각적 폐쇄를
%      측정했고, Reining & Wallis (2024)는 THINGS 사물 이미지(800x800,
%      CIE1931 선형 휘도, 4*sigma 절단, sigma=2/4/6 px)로 4종 전역 임계값을
%      비교해 "평균(mean) 부근 전역 임계값이면 해석률이 유사하며 블러 강도가
%      더 중요하다"고 보고했습니다. 본 과제는 컬러 얼굴 사진 1장을 MATLAB
%      흑백 로드(rgb2gray) 후 Mooney .jpg로 변환하는 파이프라인 구현이 핵심이며,
%      인터랙티브 모드에서 블러(sigma)·임계값·Mean(M)/Otsu(O) 프리셋을 실시간
%      비교한 뒤 저장할 수 있습니다(자동 1회 저장은 isShortDemoMode = true).
%
% 4. TODO [이미지 자극 협의 대기 — Issue #24]
%    - 입력 사진 경로 플레이스홀더: 14th week/images/face_input.jpg (또는 .png)
%    - 파일이 없을 때 가짜 얼굴을 생성하지 않고 명시적 안내 에러를 출력합니다.
%
% 5. 헤드리스 검증 한계
%    - MATLAB R2022a에서 문법(checkcode 0경고), 4*sigma 1D 가우시안 커널
%      정규화, 블러 후 Mean/Otsu 임계값 계산, 순수 0/255 2치화 동치성,
%      ScaleAndBiasShader 수식, CPU 폴백 로직은 검증했으나, 실제 OpenGL
%      컨텍스트에서의 GLOperator/셰이더 실행·화면 렌더링·JPG 지각 품질은
%      로컬 MATLAB + PTB-3 GUI 환경에서 직접 확인해야 합니다.
% =========================================================================

%% [Part 1] 기본 환경 초기화 및 상단 설정 파라미터
clear;
clc;
close all;
sca;

% -------------------------------------------------------------------------
% ★ [실험/발표 전환 스위치] — 발표 시 아래 1~2개 파라미터만 변경하세요
% -------------------------------------------------------------------------
subjectID               = 'S01';
isShortDemoMode         = false; % true: 기본값으로 즉시 변환·캡처 후 짧게 확인
isInteractiveTuningMode = ~isShortDemoMode; % true: 키보드로 블러/임계값 실시간 조절
usePtbGpuPipeline       = true;  % true: PTB-3 GLOperator + ScaleAndBiasShader 우선 사용

% -------------------------------------------------------------------------
% ★ [이미지 경로 플레이스홀더 — TODO: Issue #24 협의 후 확정]
% -------------------------------------------------------------------------
scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir)
    scriptDir = pwd;
end
imageDir = fullfile(scriptDir, 'images');
dataDir  = fullfile(scriptDir, 'data');

inputImagePath = fullfile(imageDir, 'face_input.jpg');
if ~isfile(inputImagePath)
    altPngPath = fullfile(imageDir, 'face_input.png');
    if isfile(altPngPath)
        inputImagePath = altPngPath;
    end
end

% Mooney 변환 초기 파라미터 (Reining & Wallis, 2024: 블러 2~6 px 권장, 블러 후 mean/otsu 임계값)
initialBlurSigma       = 4.0;    % 가우시안 블러 표준편차 (px, 원논문 Exp.2 {2,4,6} 중앙값)
blurStepSize           = 0.5;    % 위/아래 화살표 조절 단위
minBlurSigma           = 0.5;
maxBlurSigma           = 12.0;   % 4*sigma 절단 기준 1D 커널 최대 97탭
defaultThresholdMethod = "mean"; % "mean" (원논문 기본 권장) 또는 "otsu" (Otsu 자동 임계값)
thresholdStepSize      = 5;      % 좌/우 화살표 조절 단위 (0~255 밝기)
thresholdGain          = 1e6;    % PTB-3 ScaleAndBiasShader 계단 함수 이득
jpegQuality            = 95;     % JPG 압축 번짐 최소화
demoPreviewSec         = 2.0;    % 단축 데모 모드 결과 표시 시간(초)

% 입력 얼굴 사진 존재 여부 확인 (가짜 이미지 자동 생성 금지)
if ~isfile(inputImagePath)
    error(['[TBD - 이미지 자극 협의 필요 (Issue #24)] 입력 컬러 얼굴 사진이 없습니다.\n' ...
           '기대 경로: %s (또는 face_input.png)\n' ...
           '정면·조명 대비가 뚜렷하고 배경이 단순한 컬러 얼굴 사진 1장을 배치한 뒤 다시 실행하세요.'], ...
           inputImagePath);
end

if ~isfolder(dataDir)
    mkdir(dataDir);
end

%% [Part 2] 컬러 사진 로드 및 흑백(Grayscale) 전처리 (과제 1.2)
rawColorImage = imread(inputImagePath);
grayFaceImage = convertToGrayscale(rawColorImage); % uint8, 0~255, 2D 행렬
[origHeight, origWidth] = size(grayFaceImage);

% 가우시안 블러(4*sigma 절단) 적용 후 영상에서 초기 임계값 계산 (Reining & Wallis, 2024)
currentBlurSigma  = initialBlurSigma;
initialBlurredCpu = applyGaussianBlurCpu(grayFaceImage, initialBlurSigma);
initialThreshold  = computeMooneyThreshold(initialBlurredCpu, defaultThresholdMethod);
currentThreshold  = initialThreshold;
currentThrMethod  = defaultThresholdMethod;

%% [Part 3] OS 자동 분기 및 PTB-3 PsychImaging 창 초기화 (Boilerplate_CrossOS.m 기반)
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

% 수업 기준: PsychDefaultSetup(1) (0~255 색상 체계 유지)
PsychDefaultSetup(1);

logData        = struct([]);
blurredTexture = [];
mooneyTexture  = [];
isSaved        = false;
activePipeline = "Uninitialized";

try
    screens      = Screen('Screens');
    screenNumber = max(screens);
    whiteColor   = WhiteIndex(screenNumber);
    grayColor    = round(GrayIndex(screenNumber));

    % PTB-3 GPU 이미지 처리 파이프라인 활성화 (공식 FastFilteredNoiseDemo 패턴)
    [window, windowRect] = openMooneyWindow(screenNumber, grayColor, openWindowRect, usePtbGpuPipeline);

    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');
    Screen('TextSize', window, 22);
    HideCursor;
    Priority(MaxPriority(window));

    screenWidth  = windowRect(3);
    screenHeight = windowRect(4);
    [centerX, centerY] = RectCenter(windowRect);
    ifi = Screen('GetFlipInterval', window);

    % 원본 가로·세로 비율 유지 + PTB-3 SetRect / CenterRectOnPointd로 표시 영역 계산
    maxDisplayWidth  = screenWidth * 0.70;
    maxDisplayHeight = screenHeight * 0.70;
    scaleFactor      = min(maxDisplayWidth / origWidth, maxDisplayHeight / origHeight);
    displayWidth     = round(origWidth * scaleFactor);
    displayHeight    = round(origHeight * scaleFactor);
    baseStimRect     = SetRect(0, 0, displayWidth, displayHeight);
    stimDisplayRect  = round(CenterRectOnPointd(baseStimRect, centerX, centerY));

    % 1) 흑백 얼굴 이미지를 PTB-3 원본 텍스처로 업로드
    sourceTexture = Screen('MakeTexture', window, grayFaceImage);

    % 2) PTB-3 GPU Mooney 변환 오퍼레이터 초기화 (블러 + 내장 ScaleAndBiasShader 이진화)
    [gpuPipelineReady, activePipeline, blurOperator, thresholdOperator, thresholdShader] = ...
        setupMooneyPipeline(window, usePtbGpuPipeline, currentBlurSigma, currentThreshold, thresholdGain);

    % 키 정의
    escKey   = KbName('ESCAPE');
    saveKey  = KbName('s');
    spaceKey = KbName('space');
    leftKey  = KbName('LeftArrow');
    rightKey = KbName('RightArrow');
    upKey    = KbName('UpArrow');
    downKey  = KbName('DownArrow');
    meanKey  = KbName('m');
    otsuKey  = KbName('o');
    resetKey = KbName('r');

    KbReleaseWait;

    %% [Part 4] PTB-3 Mooney 변환·시각 확인 및 캡처 저장 (과제 1.3 & 1.4)
    timeStamp     = char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
    outputJpgPath = fullfile(dataDir, sprintf('%s_mooney_face_%s.jpg', subjectID, timeStamp));

    % 초기 Mooney 텍스처 생성
    blurredFaceCpu = initialBlurredCpu;
    mooneyMatrix   = makeMooneyBinaryCpu(blurredFaceCpu, currentThreshold);
    if gpuPipelineReady
        blurredTexture = Screen('TransformTexture', sourceTexture, blurOperator, [], blurredTexture);
        mooneyTexture  = Screen('TransformTexture', blurredTexture, thresholdOperator, [], mooneyTexture);
    else
        mooneyTexture  = Screen('MakeTexture', window, mooneyMatrix);
    end

    if ~isInteractiveTuningMode
        % [단축/자동 모드] 화면 미리보기 표시 + 오프스크린 텍스처에서 원본 해상도 순수 0/255 저장
        Screen('FillRect', window, grayColor);
        Screen('DrawTexture', window, mooneyTexture, [], stimDisplayRect);
        previewOnset = Screen('Flip', window, [], 1);

        capturedFace = captureMooneyOutput(window, mooneyTexture, mooneyMatrix, ...
            gpuPipelineReady, stimDisplayRect, grayColor);
        imwrite(capturedFace, outputJpgPath, 'Quality', jpegQuality);
        isSaved = true;

        statusText = sprintf('Saved Mooney Face [%s] (sigma=%.1f, thr=%d [%s])\n%s', ...
            activePipeline, currentBlurSigma, currentThreshold, currentThrMethod, outputJpgPath);
        DrawFormattedText(window, statusText, 'center', stimDisplayRect(4) + 25, whiteColor);
        Screen('Flip', window);

        while GetSecs < previewOnset + demoPreviewSec - 0.5 * ifi
            [~, ~, keyCode] = KbCheck;
            if keyCode(escKey)
                error('사용자에 의해 중단되었습니다.');
            end
        end
    else
        % [인터랙티브 튜닝 모드] GPU 셰이더/오퍼레이터 파라미터를 실시간 조절 후 원본 해상도 저장
        needsReblur = false;
        needsRethr  = false;
        needsRedraw = true;
        allowedKeys = [escKey, saveKey, spaceKey, leftKey, rightKey, upKey, downKey, meanKey, otsuKey, resetKey];
        RestrictKeysForKbCheck(allowedKeys);

        while true
            if needsReblur
                blurredFaceCpu = applyGaussianBlurCpu(grayFaceImage, currentBlurSigma);
                if gpuPipelineReady
                    if ~isempty(blurOperator)
                        Screen('Close', blurOperator);
                    end
                    blurOperator   = createPtbGaussianBlurOperator(window, currentBlurSigma);
                    blurredTexture = Screen('TransformTexture', sourceTexture, blurOperator, [], blurredTexture);
                end
                needsReblur = false;
                needsRethr  = true;
            end

            if needsRethr
                mooneyMatrix = makeMooneyBinaryCpu(blurredFaceCpu, currentThreshold);
                if gpuPipelineReady
                    updatePtbThresholdUniforms(thresholdShader, currentThreshold, thresholdGain);
                    mooneyTexture = Screen('TransformTexture', blurredTexture, thresholdOperator, [], mooneyTexture);
                else
                    if ~isempty(mooneyTexture)
                        Screen('Close', mooneyTexture);
                    end
                    mooneyTexture = Screen('MakeTexture', window, mooneyMatrix);
                end
                needsRethr  = false;
                needsRedraw = true;
            end

            if needsRedraw
                Screen('FillRect', window, grayColor);
                Screen('DrawTexture', window, mooneyTexture, [], stimDisplayRect);
                guideText = sprintf(['[%s]  Blur Sigma: %.1f (Up/Down)   |   Threshold: %d [%s] (Left/Right)\n' ...
                                     'M: Post-blur Mean  |  O: Post-blur Otsu  |  R: Reset  |  S/SPACE: Save JPG  |  ESC: Exit'], ...
                                     activePipeline, currentBlurSigma, currentThreshold, currentThrMethod);
                DrawFormattedText(window, guideText, 'center', stimDisplayRect(4) + 25, whiteColor);
                Screen('Flip', window);
                needsRedraw = false;
            end

            [keyIsDown, ~, keyCode] = KbCheck;
            if ~keyIsDown
                continue;
            end

            if keyCode(escKey)
                error('사용자에 의해 중단되었습니다.');
            elseif keyCode(upKey)
                currentBlurSigma = min(maxBlurSigma, currentBlurSigma + blurStepSize);
                needsReblur = true;
                KbReleaseWait;
            elseif keyCode(downKey)
                currentBlurSigma = max(minBlurSigma, currentBlurSigma - blurStepSize);
                needsReblur = true;
                KbReleaseWait;
            elseif keyCode(rightKey)
                currentThreshold = min(255, currentThreshold + thresholdStepSize);
                currentThrMethod = "manual";
                needsRethr = true;
                KbReleaseWait;
            elseif keyCode(leftKey)
                currentThreshold = max(0, currentThreshold - thresholdStepSize);
                currentThrMethod = "manual";
                needsRethr = true;
                KbReleaseWait;
            elseif keyCode(meanKey)
                currentThreshold = computeMooneyThreshold(blurredFaceCpu, "mean");
                currentThrMethod = "mean";
                needsRethr = true;
                KbReleaseWait;
            elseif keyCode(otsuKey)
                currentThreshold = computeMooneyThreshold(blurredFaceCpu, "otsu");
                currentThrMethod = "otsu";
                needsRethr = true;
                KbReleaseWait;
            elseif keyCode(resetKey)
                currentBlurSigma = initialBlurSigma;
                currentThreshold = initialThreshold;
                currentThrMethod = defaultThresholdMethod;
                needsReblur = true;
                KbReleaseWait;
            elseif keyCode(saveKey) || keyCode(spaceKey)
                % 오프스크린 mooneyTexture에서 원본 해상도 순수 0/255 행렬 직접 추출 후 저장
                Screen('FillRect', window, grayColor);
                Screen('DrawTexture', window, mooneyTexture, [], stimDisplayRect);
                saveOnset = Screen('Flip', window, [], 1);

                capturedFace = captureMooneyOutput(window, mooneyTexture, mooneyMatrix, ...
                    gpuPipelineReady, stimDisplayRect, grayColor);
                imwrite(capturedFace, outputJpgPath, 'Quality', jpegQuality);
                isSaved = true;

                doneText = sprintf('Saved! (%s)\nPipeline=%s, Sigma=%.1f, Threshold=%d [%s]', ...
                    outputJpgPath, activePipeline, currentBlurSigma, currentThreshold, currentThrMethod);
                DrawFormattedText(window, doneText, 'center', stimDisplayRect(4) + 25, whiteColor);
                Screen('Flip', window);
                KbReleaseWait;

                while GetSecs < saveOnset + 1.5 - 0.5 * ifi
                    [~, ~, exitKeyCode] = KbCheck;
                    if exitKeyCode(escKey)
                        break;
                    end
                end
                break;
            end
        end
        RestrictKeysForKbCheck([]);
    end

    %% [Part 5] 변환 파라미터 메타 로그 CSV 저장 (DataSaving_Guide.m 방식)
    logData(1).SubjectID        = string(subjectID);
    logData(1).PipelineUsed     = activePipeline;
    logData(1).InputFile        = string(inputImagePath);
    logData(1).OutputFile       = string(outputJpgPath);
    logData(1).OrigWidthPx      = origWidth;
    logData(1).OrigHeightPx     = origHeight;
    logData(1).CapturedWidthPx  = size(capturedFace, 2);
    logData(1).CapturedHeightPx = size(capturedFace, 1);
    logData(1).BlurSigma        = currentBlurSigma;
    logData(1).ThresholdMethod  = currentThrMethod;
    logData(1).ThresholdValue   = currentThreshold;
    logData(1).JpegQuality      = jpegQuality;
    logData(1).Saved            = double(isSaved);

    resultTable = struct2table(logData, 'AsArray', true);
    logCsvPath  = fullfile(dataDir, sprintf('%s_mooney_log_%s.csv', subjectID, timeStamp));
    writetable(resultTable, logCsvPath, 'Encoding', 'UTF-8');

    %% [Part 6] 정상 종료 및 PTB-3 GPU 자원 해제
    closeIfValid(mooneyTexture);
    closeIfValid(blurredTexture);
    closeIfValid(sourceTexture);
    closeIfValid(blurOperator);
    closeIfValid(thresholdOperator);

    RestrictKeysForKbCheck([]);
    Priority(0);
    fclose('all');
    sca;
    ShowCursor;
    fprintf('Mooney face 변환 완료 (%s): %s\n', activePipeline, outputJpgPath);
    fprintf('파라미터 로그 저장 완료: %s\n', logCsvPath);

catch errorInfo
    % 1순위: 화면·커서·키 잠금·우선순위 복구 (sca가 열린 텍스처/오퍼레이터도 정리)
    RestrictKeysForKbCheck([]);
    Priority(0);
    fclose('all');
    sca;
    ShowCursor;

    % 2순위: 저장 완료 전 중단된 경우 파라미터 로그 안전 저장
    if exist('isSaved', 'var') && ~isSaved && exist('currentBlurSigma', 'var') && exist('currentThreshold', 'var') && isfolder(dataDir)
        abortTimeStr = char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
        abortLog(1).SubjectID      = string(subjectID);
        abortLog(1).PipelineUsed   = activePipeline;
        abortLog(1).InputFile      = string(inputImagePath);
        abortLog(1).OutputFile     = "";
        abortLog(1).BlurSigma      = currentBlurSigma;
        abortLog(1).ThresholdValue = currentThreshold;
        abortLog(1).Saved          = 0;
        abortTable   = struct2table(abortLog, 'AsArray', true);
        abortCsvPath = fullfile(dataDir, sprintf('%s_mooney_log_%s_aborted.csv', subjectID, abortTimeStr));
        writetable(abortTable, abortCsvPath, 'Encoding', 'UTF-8');
        fprintf('중단 로그가 저장되었습니다: %s\n', abortCsvPath);
    end

    rethrow(errorInfo);
end

%% =========================================================================
% [로컬 헬퍼 함수] — PTB-3 GPU GLOperator/셰이더 + 커널/폴백 순수 수치 함수
% =========================================================================

function [window, windowRect] = openMooneyWindow(screenNumber, grayColor, openWindowRect, useGpuPipeline)
    if useGpuPipeline
        InitializeMatlabOpenGL([], [], 1);
        PsychImaging('PrepareConfiguration');
        PsychImaging('AddTask', 'General', 'UseVirtualFramebuffer');
        [window, windowRect] = PsychImaging('OpenWindow', screenNumber, grayColor, openWindowRect);
    else
        [window, windowRect] = Screen('OpenWindow', screenNumber, grayColor, openWindowRect);
    end
end

function [gpuReady, pipelineName, blurOp, thrOp, thrShader] = setupMooneyPipeline( ...
    window, useGpuPipeline, blurSigma, thresholdVal, gain)
    gpuReady  = false;
    blurOp    = [];
    thrOp     = [];
    thrShader = [];

    if useGpuPipeline
        try
            [blurOp, thrOp, thrShader] = initPtbMooneyOperators(window, blurSigma, thresholdVal, gain);
            gpuReady     = true;
            pipelineName = "PTB_GLOperator_GPU";
        catch gpuErr
            warning('MooneyFace:GpuFallback', ...
                'PTB-3 GPU GLOperator 초기화 실패(%s) -> CPU 전처리 + PTB 텍스처/캡처 폴백으로 전환합니다.', ...
                gpuErr.message);
            pipelineName = "CPU_Fallback_PTB_Render";
        end
    else
        pipelineName = "CPU_Fallback_PTB_Render";
    end
end

function [blurOp, thrOp, thrShader] = initPtbMooneyOperators(window, blurSigma, thresholdVal, gain)
    % 1) PTB-3 GPU 분리형 2D 가우시안 블러 오퍼레이터
    blurOp = createPtbGaussianBlurOperator(window, blurSigma);

    % 2) PTB-3 내장 ScaleAndBiasShader 기반 GPU 이진 임계값 오퍼레이터
    %    수식: out = clamp((in + prescaleoffset) * scalefactor + postscaleoffset, 0, 1)
    thrShader = LoadGLSLProgramFromFiles('ScaleAndBiasShader', 1);
    updatePtbThresholdUniforms(thrShader, thresholdVal, gain);
    thrOp = CreateGLOperator(window, 0, thrShader, 'MooneyBinaryThreshold');
end

function blurOp = createPtbGaussianBlurOperator(window, blurSigma)
    % 1D 홀수 가우시안 커널을 PTB-3 2패스 분리형 컨볼루션 오퍼레이터에 등록
    kernel1D = buildGaussianKernel1D(blurSigma);
    blurOp   = CreateGLOperator(window, kPsychNeed32BPCFloat);
    Add2DSeparableConvolutionToGLOperator(blurOp, kernel1D, kernel1D', 'MooneyGaussianBlur', 1, 1);
end

function updatePtbThresholdUniforms(shaderHandle, thresholdVal, gain)
    [preOffset, postOffset] = computeScaleAndBiasParams(thresholdVal);
    glUseProgram(shaderHandle);
    glUniform1i(glGetUniformLocation(shaderHandle, 'Image'), 0);
    glUniform1f(glGetUniformLocation(shaderHandle, 'prescaleoffset'), preOffset);
    glUniform1f(glGetUniformLocation(shaderHandle, 'scalefactor'), gain);
    glUniform1f(glGetUniformLocation(shaderHandle, 'postscaleoffset'), postOffset);
    glUseProgram(0);
end

function [preOffset, postOffset] = computeScaleAndBiasParams(thresholdVal)
    % 정규화 휘도 [0, 1]에서 thresholdVal(0~255) 이상을 1.0(255), 미만을 0.0(0)으로
    % 분리하는 ScaleAndBiasShader 파라미터 계산 (반 단계 -0.5/255 보정으로 경계 일치)
    thresholdNorm = double(thresholdVal) / 255.0;
    preOffset     = -(thresholdNorm - 0.5 / 255.0);
    postOffset    = 0.0;
end

function kernel1D = buildGaussianKernel1D(blurSigma)
    % Reining & Wallis (2024, p. 9): 가우시안 커널을 4*sigma에서 절단 (홀수 길이 1D 정규화)
    kernelRadius = max(1, ceil(4 * blurSigma));
    x = -kernelRadius:kernelRadius;
    kernel1D = exp(-(x .^ 2) / (2 * blurSigma ^ 2));
    kernel1D = kernel1D / sum(kernel1D);
end

function thresholdVal = computeMooneyThreshold(blurredImage, methodName)
    % 블러 적용 후 영상에서 전역 임계값 계산 (Reining & Wallis, 2024)
    % - "mean" (기본): 블러 영상의 전체 픽셀 평균 밝기
    % - "otsu": 클래스 간 분산을 최대화하는 Otsu 자동 임계값 (툴박스 비의존 구현)
    imgUint8 = uint8(round(min(max(double(blurredImage), 0), 255)));
    if string(methodName) == "otsu"
        thresholdVal = computeOtsuThresholdUint8(imgUint8);
    else
        thresholdVal = round(mean(double(imgUint8(:))));
    end
end

function thresholdVal = computeOtsuThresholdUint8(imgUint8)
    % 순수 MATLAB Otsu (1979) 구현: 0~255 히스토그램 기준 클래스 간 분산 최대화
    counts = histcounts(double(imgUint8(:)), -0.5:1:255.5);
    probs  = counts / sum(counts);
    omega  = cumsum(probs);
    mu     = cumsum(probs .* (0:255));
    muT    = mu(end);

    denom = omega .* (1 - omega);
    sigmaB2 = zeros(1, 256);
    validMask = denom > 0;
    sigmaB2(validMask) = ((muT * omega(validMask) - mu(validMask)) .^ 2) ./ denom(validMask);

    [~, bestIdx] = max(sigmaB2);
    thresholdVal = bestIdx - 1; % 0~255 밝기 임계값
end

function capturedFace = captureMooneyOutput(window, mooneyTexture, mooneyMatrix, ...
    gpuPipelineReady, stimDisplayRect, grayColor)
    % 원본 해상도의 순수 2치화(0/255) Mooney 이미지 추출:
    % 1순위: 오프스크린 PTB-3 mooneyTexture에서 원본 해상도 직접 읽기 (bilinear 보간 0)
    % 2순위: CPU 폴백 경로의 순수 2치화 행렬(mooneyMatrix) 사용
    % 3순위: 화면 캡처 폴백 시 filterMode=0(최근접 보간) 명시 후 캡처
    if gpuPipelineReady
        try
            rawTex = Screen('GetImage', mooneyTexture);
            if ndims(rawTex) == 3
                rawGray = rawTex(:, :, 1);
            else
                rawGray = rawTex;
            end
            capturedFace = uint8(255 * (rawGray >= 128));
            return;
        catch
            % 일부 OpenGL 드라이버에서 오프스크린 텍스처 GetImage 실패 시 최근접 보간 화면 캡처 폴백
            Screen('FillRect', window, grayColor);
            Screen('DrawTexture', window, mooneyTexture, [], stimDisplayRect, [], 0);
            Screen('Flip', window, [], 1);
            rawScreen = Screen('GetImage', window, stimDisplayRect);
            capturedFace = uint8(255 * (rawScreen(:, :, 1) >= 128));
            return;
        end
    else
        capturedFace = uint8(255 * (mooneyMatrix >= 128));
    end
end

function grayImage = convertToGrayscale(inputImage)
    % 컬러(H x W x 3) 이미지를 ITU-R BT.601 표준 가중치로 2D 흑백(uint8, 0~255) 변환
    if ndims(inputImage) == 3 && size(inputImage, 3) >= 3
        if license('test', 'image_toolbox') && exist('rgb2gray', 'file') == 2
            grayImage = rgb2gray(inputImage(:, :, 1:3));
        else
            rgbDouble  = double(inputImage(:, :, 1:3));
            grayDouble = 0.2989 * rgbDouble(:, :, 1) + ...
                         0.5870 * rgbDouble(:, :, 2) + ...
                         0.1140 * rgbDouble(:, :, 3);
            grayImage  = uint8(round(min(max(grayDouble, 0), 255)));
        end
    else
        grayImage = uint8(inputImage);
    end
end

function blurredImage = applyGaussianBlurCpu(grayImage, blurSigma)
    % GPU 셰이더 미지원 환경용 CPU 분리형 가우시안 블러 폴백
    if blurSigma <= 0
        blurredImage = double(grayImage);
        return;
    end
    kernel1D = buildGaussianKernel1D(blurSigma);
    kernelRadius = (numel(kernel1D) - 1) / 2;
    padded       = padImageReplicate(double(grayImage), kernelRadius);
    tempBlur     = conv2(padded, kernel1D, 'valid');
    blurredImage = conv2(tempBlur, kernel1D', 'valid');
end

function padded = padImageReplicate(imgMatrix, padSize)
    [rows, cols] = size(imgMatrix);
    rowIdx = [ones(1, padSize), 1:rows, repmat(rows, 1, padSize)];
    colIdx = [ones(1, padSize), 1:cols, repmat(cols, 1, padSize)];
    padded = imgMatrix(rowIdx, colIdx);
end

function mooneyMatrix = makeMooneyBinaryCpu(blurredImage, thresholdValue)
    mooneyMatrix = uint8(255 * (blurredImage >= thresholdValue));
end

function closeIfValid(handleVal)
    if ~isempty(handleVal) && handleVal > 0
        Screen('Close', handleVal);
    end
end
