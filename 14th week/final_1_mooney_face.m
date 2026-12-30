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
% [구현 초안 안내 — Issue #24 한시적 예외]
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
%    - 표준 생성 절차: 컬러 얼굴 사진 -> 흑백(grayscale) 변환 -> 가우시안
%      저역통과 블러(세부 질감 제거) -> 임계값 2치화(0/255) -> 저장.
%
% 2. 원논문 vs 과제 스펙 차이 및 PTB 해석 선택(가이드 1장)
%    - [차이] 원논문은 수십 장의 흑백 이진 얼굴 세트로 지각적 폐쇄(closure)를
%      검사했으나, 본 과제는 컬러 얼굴 사진 1장을 Mooney face .jpg로 변환하는
%      단일 이미지 파이프라인 구현이 핵심입니다.
%    - [PTB 해석 선택: 해석 C (해석 A 포함)]
%      * 해석 B(CreateGLOperator/GLSL 셰이더)는 구형 Intel Mac OpenGL
%        드라이버에서 셰이더 오류가 발생할 수 있습니다.
%      * Reining & Wallis (2024)에서 임계값 공식보다 블러(smoothing) 강도가
%        지각 가능성에 더 크게 영향을 미친다고 보고했으므로, PTB 창에서
%        Screen('MakeTexture') -> Screen('DrawTexture') -> Screen('Flip')으로
%        실시간 확인하며 블러(sigma)와 임계값(threshold)을 키보드로 미세
%        조정한 뒤, 안내 문구 출력 전에 얼굴 영역만 Screen('GetImage')로
%        캡처해 .jpg로 저장하는 해석 C를 채택했습니다.
%      * 발표 시 자동 1회 저장이 필요하면 상단 isInteractiveTuningMode = false
%        (또는 isShortDemoMode = true)로 전환할 수 있습니다.
%
% 3. TODO [이미지 자극 협의 대기 — Issue #24]
%    - 현재 입력 사진 경로는 플레이스홀더(14th week/images/face_input.jpg)로
%      설정되어 있습니다. 저작권·초상권 문제가 없는 컬러 정면 얼굴 사진 1장의
%      출처·해상도·형식을 협의 후 해당 경로에 배치하세요.
%    - 파일이 없을 때 임의의 가짜 얼굴을 생성하지 않고 안내 에러를 출력합니다.
%
% 4. 헤드리스 검증 한계
%    - MATLAB R2022a 문법 점검 및 흑백/블러/이진화 수치 로직은 확인했으나,
%      PTB-3 창 렌더링, 키보드 실시간 튜닝, 실제 얼굴 .jpg 지각 품질은 로컬
%      MATLAB + PTB-3 GUI 환경에서 직접 눈으로 확인해야 합니다.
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

% -------------------------------------------------------------------------
% ★ [이미지 경로 플레이스홀더 — TODO: Issue #24 협의 후 확정]
% -------------------------------------------------------------------------
scriptDir = fileparts(mfilename('fullpath'));
if isempty(scriptDir)
    scriptDir = pwd;
end
imageDir = fullfile(scriptDir, 'images');
dataDir  = fullfile(scriptDir, 'data');

% 기본 입력 파일명 (face_input.jpg 우선, 없으면 face_input.png 확인)
inputImagePath = fullfile(imageDir, 'face_input.jpg');
if ~isfile(inputImagePath)
    altPngPath = fullfile(imageDir, 'face_input.png');
    if isfile(altPngPath)
        inputImagePath = altPngPath;
    end
end

% Mooney 변환 초기 파라미터 (Reining & Wallis, 2024 참고: 블러 강도가 핵심)
initialBlurSigma     = 4.0;   % 가우시안 블러 표준편차 (px)
blurStepSize         = 0.5;   % 위/아래 화살표 1회 조절 단위
minBlurSigma         = 0.5;
maxBlurSigma         = 20.0;
thresholdStepSize    = 5;     % 좌/우 화살표 1회 조절 단위 (0~255 밝기 기준)
jpegQuality          = 95;    % JPG 압축 번짐(artifact) 최소화용 고화질 설정
demoPreviewSec       = 2.0;   % 단축 데모 모드에서 결과 표시 유지 시간(초)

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

% 초기 블러 및 중앙값(median) 기반 초기 임계값 계산
currentBlurSigma = initialBlurSigma;
blurredFaceImage = applyGaussianBlur(grayFaceImage, currentBlurSigma);
initialThreshold = round(median(double(blurredFaceImage(:))));
currentThreshold = initialThreshold;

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

% 수업 기준: PsychDefaultSetup(1) (0~255 색상 체계)
PsychDefaultSetup(1);

logData = struct([]);
mooneyTexture = [];

try
    screens      = Screen('Screens');
    screenNumber = max(screens);
    whiteColor   = WhiteIndex(screenNumber);
    grayColor    = round(whiteColor / 2);

    [window, windowRect] = Screen('OpenWindow', screenNumber, grayColor, openWindowRect);
    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');
    Screen('TextSize', window, 22);
    HideCursor;
    Priority(MaxPriority(window));

    screenWidth  = windowRect(3);
    screenHeight = windowRect(4);
    [centerX, centerY] = RectCenter(windowRect);
    ifi = Screen('GetFlipInterval', window);

    % 원본 가로·세로 비율을 유지하여 화면의 70% 안에 들어가도록 표시 사각형 계산
    maxDisplayWidth  = screenWidth * 0.70;
    maxDisplayHeight = screenHeight * 0.70;
    scaleFactor      = min(maxDisplayWidth / origWidth, maxDisplayHeight / origHeight);
    displayWidth     = round(origWidth * scaleFactor);
    displayHeight    = round(origHeight * scaleFactor);
    stimDisplayRect  = round(CenterRectOnPointd([0, 0, displayWidth, displayHeight], centerX, centerY));

    % 키 정의
    escKey   = KbName('ESCAPE');
    saveKey  = KbName('s');
    spaceKey = KbName('space');
    leftKey  = KbName('LeftArrow');
    rightKey = KbName('RightArrow');
    upKey    = KbName('UpArrow');
    downKey  = KbName('DownArrow');
    resetKey = KbName('r');

    KbReleaseWait;

    %% [Part 4] PTB-3 Mooney 변환·시각 확인 및 캡처 저장 (과제 1.3 & 1.4)
    timeStamp     = char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
    outputJpgPath = fullfile(dataDir, sprintf('%s_mooney_face_%s.jpg', subjectID, timeStamp));
    isSaved       = false;

    if ~isInteractiveTuningMode
        % [단축/자동 모드] 기본 블러·중앙값 임계값으로 변환 후 순수 자극만 캡처
        mooneyMatrix  = makeMooneyBinary(blurredFaceImage, currentThreshold);
        mooneyTexture = Screen('MakeTexture', window, mooneyMatrix);

        % 안내 문구 출력 전에 순수 Mooney 얼굴만 렌더링 후 캡처 (11th week 패턴)
        Screen('FillRect', window, grayColor);
        Screen('DrawTexture', window, mooneyTexture, [], stimDisplayRect);
        previewOnset = Screen('Flip', window, [], 1);

        capturedFace = Screen('GetImage', window, stimDisplayRect);
        imwrite(capturedFace, outputJpgPath, 'Quality', jpegQuality);
        isSaved = true;

        % 캡처 이후에 저장 완료 안내 문구 표시
        statusText = sprintf('Saved Mooney Face (sigma=%.1f, thr=%d)\n%s', ...
            currentBlurSigma, currentThreshold, outputJpgPath);
        DrawFormattedText(window, statusText, 'center', stimDisplayRect(4) + 25, whiteColor);
        Screen('Flip', window);

        % 짧은 확인 대기 (ESC 즉시 종료 가능)
        while GetSecs < previewOnset + demoPreviewSec - 0.5 * ifi
            [~, ~, keyCode] = KbCheck;
            if keyCode(escKey)
                error('사용자에 의해 중단되었습니다.');
            end
        end
    else
        % [인터랙티브 튜닝 모드 — 해석 C]
        % 키보드로 블러 강도와 임계값을 조절하며 최적의 Mooney face를 눈으로 확인 후 저장
        needsReblur    = false;
        needsRedraw    = true;
        allowedKeys    = [escKey, saveKey, spaceKey, leftKey, rightKey, upKey, downKey, resetKey];
        RestrictKeysForKbCheck(allowedKeys);

        while true
            if needsReblur
                blurredFaceImage = applyGaussianBlur(grayFaceImage, currentBlurSigma);
                needsReblur = false;
                needsRedraw = true;
            end

            if needsRedraw
                mooneyMatrix = makeMooneyBinary(blurredFaceImage, currentThreshold);
                if ~isempty(mooneyTexture)
                    Screen('Close', mooneyTexture);
                end
                mooneyTexture = Screen('MakeTexture', window, mooneyMatrix);

                % 화면 표시: Mooney 얼굴 + 하단 조절 안내
                Screen('FillRect', window, grayColor);
                Screen('DrawTexture', window, mooneyTexture, [], stimDisplayRect);
                guideText = sprintf(['Blur Sigma: %.1f (Up/Down)   |   Threshold: %d (Left/Right)\n' ...
                                     'R: Reset   |   S or SPACE: Save JPG & Finish   |   ESC: Exit'], ...
                                     currentBlurSigma, currentThreshold);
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
                needsRedraw = true;
                KbReleaseWait;
            elseif keyCode(leftKey)
                currentThreshold = max(0, currentThreshold - thresholdStepSize);
                needsRedraw = true;
                KbReleaseWait;
            elseif keyCode(resetKey)
                currentBlurSigma = initialBlurSigma;
                currentThreshold = initialThreshold;
                needsReblur = true;
                KbReleaseWait;
            elseif keyCode(saveKey) || keyCode(spaceKey)
                % 안내 문구 없이 순수 Mooney 얼굴만 백버퍼에 다시 그려 캡처 (11th week 패턴)
                Screen('FillRect', window, grayColor);
                Screen('DrawTexture', window, mooneyTexture, [], stimDisplayRect);
                saveOnset = Screen('Flip', window, [], 1);

                capturedFace = Screen('GetImage', window, stimDisplayRect);
                imwrite(capturedFace, outputJpgPath, 'Quality', jpegQuality);
                isSaved = true;

                % 캡처 직후 저장 확인 메시지 표시
                doneText = sprintf('Saved! (%s)\nSigma=%.1f, Threshold=%d', ...
                    outputJpgPath, currentBlurSigma, currentThreshold);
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
    logData(1).SubjectID       = string(subjectID);
    logData(1).InputFile       = string(inputImagePath);
    logData(1).OutputFile      = string(outputJpgPath);
    logData(1).OrigWidthPx     = origWidth;
    logData(1).OrigHeightPx    = origHeight;
    logData(1).CapturedWidthPx = displayWidth;
    logData(1).CapturedHeightPx = displayHeight;
    logData(1).BlurSigma       = currentBlurSigma;
    logData(1).ThresholdValue  = currentThreshold;
    logData(1).JpegQuality     = jpegQuality;
    logData(1).Saved           = double(isSaved);

    resultTable = struct2table(logData, 'AsArray', true);
    logCsvPath  = fullfile(dataDir, sprintf('%s_mooney_log_%s.csv', subjectID, timeStamp));
    writetable(resultTable, logCsvPath, 'Encoding', 'UTF-8');

    %% [Part 6] 정상 종료 및 자원 해제
    if ~isempty(mooneyTexture)
        Screen('Close', mooneyTexture);
    end
    RestrictKeysForKbCheck([]);
    Priority(0);
    fclose('all');
    sca;
    ShowCursor;
    fprintf('Mooney face 변환 완료: %s\n', outputJpgPath);
    fprintf('파라미터 로그 저장 완료: %s\n', logCsvPath);

catch errorInfo
    % 1순위: 화면·커서·키 잠금·우선순위 복구
    RestrictKeysForKbCheck([]);
    Priority(0);
    fclose('all');
    sca;
    ShowCursor;

    % 2순위: 저장 완료 전 중단된 경우 파라미터 로그 안전 저장
    if exist('isSaved', 'var') && ~isSaved && exist('currentBlurSigma', 'var') && exist('currentThreshold', 'var') && isfolder(dataDir)
        abortTimeStr = char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
        abortLog(1).SubjectID       = string(subjectID);
        abortLog(1).InputFile       = string(inputImagePath);
        abortLog(1).OutputFile      = "";
        abortLog(1).BlurSigma       = currentBlurSigma;
        abortLog(1).ThresholdValue  = currentThreshold;
        abortLog(1).Saved           = 0;
        abortTable   = struct2table(abortLog, 'AsArray', true);
        abortCsvPath = fullfile(dataDir, sprintf('%s_mooney_log_%s_aborted.csv', subjectID, abortTimeStr));
        writetable(abortTable, abortCsvPath, 'Encoding', 'UTF-8');
        fprintf('중단 로그가 저장되었습니다: %s\n', abortCsvPath);
    end

    rethrow(errorInfo);
end

%% =========================================================================
% [로컬 헬퍼 함수] — 툴박스 유무와 무관하게 동작하는 흑백/블러/이진화 파이프라인
% =========================================================================

function grayImage = convertToGrayscale(inputImage)
    % 컬러(H x W x 3) 이미지를 ITU-R BT.601 표준 가중치로 2D 흑백(uint8, 0~255) 변환
    if ndims(inputImage) == 3 && size(inputImage, 3) >= 3
        if license('test', 'image_toolbox') && exist('rgb2gray', 'file') == 2
            grayImage = rgb2gray(inputImage(:, :, 1:3));
        else
            rgbDouble = double(inputImage(:, :, 1:3));
            grayDouble = 0.2989 * rgbDouble(:, :, 1) + ...
                         0.5870 * rgbDouble(:, :, 2) + ...
                         0.1140 * rgbDouble(:, :, 3);
            grayImage = uint8(round(min(max(grayDouble, 0), 255)));
        end
    else
        grayImage = uint8(inputImage);
    end
end

function blurredImage = applyGaussianBlur(grayImage, blurSigma)
    % 가우시안 저역통과 필터 적용 (Image Processing Toolbox 없을 때도 동작)
    if blurSigma <= 0
        blurredImage = double(grayImage);
        return;
    end

    if license('test', 'image_toolbox') && exist('imgaussfilt', 'file') == 2
        blurredImage = double(imgaussfilt(double(grayImage), blurSigma));
    else
        kernelRadius = max(1, ceil(3 * blurSigma));
        x = -kernelRadius:kernelRadius;
        kernel1D = exp(-(x .^ 2) / (2 * blurSigma ^ 2));
        kernel1D = kernel1D / sum(kernel1D);

        % 가장자리 어두워짐 방지를 위한 replicate 패딩 후 분리형 1D 컨볼루션
        padded = padImageReplicate(double(grayImage), kernelRadius);
        tempBlur = conv2(padded, kernel1D, 'valid');
        blurredImage = conv2(tempBlur, kernel1D', 'valid');
    end
end

function padded = padImageReplicate(imgMatrix, padSize)
    % 가장자리 픽셀을 복제해 padSize만큼 상하좌우 확장
    [rows, cols] = size(imgMatrix);
    rowIdx = [ones(1, padSize), 1:rows, repmat(rows, 1, padSize)];
    colIdx = [ones(1, padSize), 1:cols, repmat(cols, 1, padSize)];
    padded = imgMatrix(rowIdx, colIdx);
end

function mooneyMatrix = makeMooneyBinary(blurredImage, thresholdValue)
    % 임계값 이상은 순백(255), 미만은 순흑(0)으로 2치화 (uint8)
    mooneyMatrix = uint8(255 * (blurredImage >= thresholdValue));
end
