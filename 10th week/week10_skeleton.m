%% =========================================================================
% [10주차 과제 뼈대] 시야각 기반 원형 사진 목록 & 랜덤/순차 1장씩 제시 실험
% 기반 템플릿: boilerplate/Boilerplate_IntelMac.m
%
% [과제 요구사항]
%   1. 본인이 원하는 사진 5장 준비 (확장성: 폴더에 사진을 더 넣어도 자동 동작)
%   2. 첫 화면에 사진 목록 전체를 비주얼 서치처럼 원형으로 제시 (시야각 기반 통제)
%   3. 키보드를 누르면 1장씩 '랜덤 순서' 또는 '배열 순차'로 제시 (+ 응시점, RT, CSV 저장)
%
% [구술 리뷰 활용법]
%   각 코드 블록마다 적힌 '[Why]' 주석이 "왜 이 방식을 선택했는가?"에 대한 답입니다.
%   'TODO 1' ~ 'TODO 7' 구간을 직접 채워 넣으며 [Why]를 본인 말로 익혀 두세요!
% =========================================================================

%% [Part 1] 기본 환경 초기화 및 디버그/본 실험 모드 설정
% [Why] 이전 실행의 변수·열린 창이 남아 있으면 메모리 충돌이나 화면 먹통을 유발하므로
%       실험 시작 전 항상 작업 공간과 PTB 창을 깨끗이 비웁니다.
clear;
clc;
close all;
sca;

% -------------------------------------------------------------------------
% ★ [실험 실행 전 설정 스위치]
% -------------------------------------------------------------------------
subjectID      = 'S01'; % [Why] 피험자별 결과 파일이 덮어씌워지지 않고 구분되도록 ID 지정

% =========================================================================
% TODO 0 (선택 실습 — 과제 제출 시 주석 처리): 실행 전 피험자 ID 입력받기
%   [Why - 왜 반드시 Screen('OpenWindow') 전에 입력받아야 하는가?]
%     - PTB 화면 창이 열린 뒤(특히 전체 화면)에 input이나 팝업창을 띄우면
%       PTB 창 뒤에 가려져 입력할 수 없고 화면이 먹통처럼 보입니다.
%     - 따라서 피험자 정보 입력은 항상 '창 열기 전(Part 1)'에 끝내야 합니다.
%   [구현 힌트 — 2가지 중 마음에 드는 방식 선택]
%     (방법 1: 명령 창 입력 — 가장 간단하고 빠름)
%       rawID = strtrim(input('피험자 ID를 입력하세요 (예: S01, Enter=기본값): ', 's'));
%       % [Why] 's' 옵션을 안 넣으면 MATLAB이 S01을 문자열이 아니라 변수명으로 착각해 에러가 납니다.
%       if ~isempty(rawID), subjectID = rawID; end % 빈 Enter 시 기본값('S01') 유지 (강건성)
%
%     (방법 2: GUI 팝업창 입력 — 실제 인지 실험실 표준)
%       answer = inputdlg({'피험자 ID (예: S01):'}, '실험 정보 입력', [1, 35], {'S01'});
%       if isempty(answer), disp('실험이 취소되었습니다.'); return; end % 취소 버튼 안전 종료
%       if ~isempty(strtrim(answer{1})), subjectID = strtrim(answer{1}); end
% =========================================================================
% >>> (선택) 여기에 TODO 0 코드를 직접 작성해 보고, 제출 시 주석 처리하세요 <<<

isDebugMode    = true;  % [Why] 개발 중에는 창 모드로 에러를 바로 확인하고, 본 실험만 전체 화면으로 전환
useRandomOrder = true;  % [Why] true: 랜덤 제시(순서 효과 통제) / false: 배열 순차 제시(목록 순서 검증·비교용)

% [Why] MATLAB은 재시작할 때마다 난수 시드가 0으로 고정되어 매번 같은 '랜덤'이 나옵니다.
%       피험자마다 진짜 다른 랜덤 순서를 보장하기 위해 현재 시각 기반 시드로 섞습니다.
rng('shuffle');

% [Why] macOS는 OS 그래픽 합성기 때문에 정밀 Sync 테스트가 자주 실패해 창이 안 열립니다.
%       디버그 시에만 Sync 검사를 생략(2)하고, 본 실험에서는 정밀 타이밍 검증(0)을 켭니다.
if isDebugMode
    Screen('Preference', 'SkipSyncTests', 2);
else
    Screen('Preference', 'SkipSyncTests', 0);
end

% [Why] Intel Mac에서 텍스트 크래시/깜빡임이 날 때만 켜는 호환 옵션 (평소엔 최소화)
% Screen('Preference', 'TextRenderer', 0);
% Screen('Preference', 'TextAntiAliasing', 1);
% Screen('Preference', 'VisualDebugLevel', 1);

% [Why] PsychDefaultSetup(1)은 Mac/Windows 키 이름 통일(UnifyKeyNames)을 자동 적용하면서
%       우리가 익숙한 0~255 색상 체계를 유지해 줍니다. (2는 0~1 색상 체계로 바뀜)
PsychDefaultSetup(1);

try
    % 1-1. 모니터 및 기본 색상 정의
    % [Why] 듀얼 모니터 환경에서 max(screens)를 쓰면 외부 보조 모니터(실험용)를 우선 선택합니다.
    %       배경을 회색(gray)으로 두는 이유는 흰색/검은색보다 눈부심과 잔상(Afterimage)을 줄이기 위함입니다.
    screens      = Screen('Screens');
    screenNumber = max(screens);
    white        = WhiteIndex(screenNumber);
    black        = BlackIndex(screenNumber);
    gray         = white / 2;

    % 1-2. 창 열기
    if isDebugMode
        [window, windowRect] = Screen('OpenWindow', screenNumber, gray, [0, 0, 1280, 800]);
    else
        [window, windowRect] = Screen('OpenWindow', screenNumber, gray);
    end

    % [Why] 알파 블렌딩을 켜야 PNG 투명 배경이나 부드러운 선(응시점)이 깨지지 않고 그려집니다.
    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');
    Screen('TextSize', window, 24);

    % [Why] 실험 중 마우스 커서가 화면에 보이면 시선 방해(교란 변인)가 되므로 숨깁니다.
    HideCursor;

    % [Why] 백그라운드 앱 때문에 프레임이 밀리는 것을 막기 위해 MATLAB 우선순위를 최대로 올립니다.
    Priority(MaxPriority(window));

    % 1-3. 화면 해상도, 중앙 좌표, 1프레임 시간(ifi)
    % [Why] 하드코딩된 픽셀(예: 640, 400) 대신 windowRect에서 중앙 좌표를 계산해야
    %       모니터 해상도나 창 크기가 바뀌어도 자극이 항상 정중앙에 배치됩니다.
    screenWidth        = windowRect(3);
    screenHeight       = windowRect(4);
    [centerX, centerY] = RectCenter(windowRect);

    % [Why] 모니터 주사율의 1프레임 간격(예: 60Hz -> 약 16.7ms)을 알아야
    %       예약 Flip(t + 0.5 - 0.5*ifi)으로 프레임 밀림 없는 정확한 시간 통제가 가능합니다.
    ifi = Screen('GetFlipInterval', window);

    %% [Part 2] 시야각(Visual Angle) 변환 및 자극(사진) 사전 로딩
    % =====================================================================
    % TODO 1: 시야각(deg) -> 픽셀(px) 변환 함수 만들기
    %   [Why - 왜 픽셀이 아니라 시야각(deg)을 선택했는가?]
    %     - 같은 200px이라도 13인치 노트북과 27인치 모니터에서는 눈(망막)에 맺히는 크기가 다릅니다.
    %     - 시야각(deg)으로 반지름과 자극 크기를 정의하면 어떤 모니터/해상도에서도
    %       참가자가 지각하는 물리적 자극 크기와 이심률(중심 거리)을 동일하게 통제할 수 있습니다.
    %     - DisplaySize가 0을 반환하는 환경(일부 Mac/가상 화면)에 대비해 기본값(fallback)을 둡니다.
    %     - 창 모드여도 실제 모니터 픽셀 밀도(px/cm)를 구하려면 전체 화면 너비(WindowSize)를 써야 합니다.
    %   [구현 힌트]
    %     1) viewDistCm = 60;  % 참가자 눈 ~ 화면 거리 (cm)
    %     2) [widthMM, ~] = Screen('DisplaySize', screenNumber);
    %        if widthMM <= 0, widthMM = 300; end
    %        screenWidthCm = widthMM / 10;
    %     3) [fullScreenW, ~] = Screen('WindowSize', screenNumber);
    %     4) deg2pix = @(deg) 2 * viewDistCm * tand(deg / 2) * (fullScreenW / screenWidthCm);
    %     5) eccDeg        = 6;  % 원형 배치 반지름(이심률) 6도
    %        listStimDeg   = 3;  % 첫 화면(원형 목록) 사진 크기 3도
    %        singleStimDeg = 8;  % 개별 제시(중앙 1장) 사진 크기 8도
    % =====================================================================
    % >>> 여기에 TODO 1 코드를 작성하세요 <<<


    % =====================================================================
    % TODO 2: 사진 폴더 자동 스캔 & 텍스처 사전 로딩(Pre-load)
    %   [Why - 왜 파일명을 직접 적지 않고 폴더 스캔 + 사전 로딩을 선택했는가?]
    %     - 파일명을 하드코딩하면 사진이 5장에서 10장으로 늘어날 때마다 코드를 수정해야 합니다.
    %       dir로 폴더를 자동 스캔하면 사진만 넣고 빼도 코드 수정 0줄로 확장됩니다.
    %     - 시행 루프 안에서 매번 imread/MakeTexture를 부르면 디스크 지연으로 타이밍이 흔들리고
    %       GPU 메모리(VRAM)가 계속 쌓입니다. 시작 전에 딱 1번만 올려두면 수천 시행도 버팁니다.
    %   [구현 힌트]
    %     1) imgDir = fullfile(pwd, 'images'); % 10th week/images 폴더에 사진 준비
    %     2) imgFiles = [dir(fullfile(imgDir, '*.jpg')); dir(fullfile(imgDir, '*.png'))];
    %        numImages = length(imgFiles);
    %        if numImages == 0, error('images 폴더에 사진이 없습니다.'); end
    %     3) texList  = zeros(1, numImages);
    %        imgSizes = zeros(numImages, 2); % [높이, 너비] 저장 (원본 비율 유지용)
    %     4) for i = 1:numImages
    %            imgPath = fullfile(imgDir, imgFiles(i).name);
    %            img = imread(imgPath);
    %            imgSizes(i, :) = [size(img, 1), size(img, 2)];
    %            texList(i) = Screen('MakeTexture', window, img);
    %        end
    % =====================================================================
    % >>> 여기에 TODO 2 코드를 작성하세요 <<<


    % =====================================================================
    % TODO 3: 원형 배치 좌표 계산 + 겹침 방지 안전장치 + 원본 비율 유지
    %   [Why - 왜 극좌표 원형 배치 + 현(Chord) 길이 상한 + 비율 유지를 선택했는가?]
    %     - 원형 배치: 5장 모두 중앙 응시점으로부터 거리가 같아(동일 이심률) 위치 편향을 통제합니다.
    %     - 현 길이 상한(2*R*sin(pi/N)): 사진 개수가 N개로 늘어나도 인접 사진 사이 거리보다
    %       작게 자동 축소되므로 겹침 검사나 무한 루프 없이 절대 안 겹칩니다.
    %     - 원본 비율 유지(min(maxBox/w, maxBox/h)): 사진마다 가로/세로 비율이 달라도 찌그러짐(왜곡)을 막습니다.
    %     - CenterRectOnPointd: 좌상단 기준이 아니라 각 슬롯의 '중심점' 기준으로 정확히 얹기 위함입니다.
    %   [구현 힌트]
    %     1) radiusPx = deg2pix(eccDeg);
    %        chordPx  = 2 * radiusPx * sin(pi / numImages);
    %        maxBoxPx = min(deg2pix(listStimDeg), chordPx * 0.8); % 겹침 방어
    %     2) theta = linspace(0, 2*pi, numImages + 1);
    %        theta = theta(1:numImages) - pi/2; % 0도와 360도 중복 제거 + 12시 방향 시작
    %        slotX = centerX + radiusPx * cos(theta);
    %        slotY = centerY + radiusPx * sin(theta);
    %     3) slotOrder = randperm(numImages); % 첫 화면 위치 편향 통제 (배열 순서대로 두고 싶으면 1:numImages)
    %     4) listRects = zeros(4, numImages);
    %        for i = 1:numImages
    %            imgH = imgSizes(i, 1); imgW = imgSizes(i, 2);
    %            scale = min(maxBoxPx / imgW, maxBoxPx / imgH);
    %            baseRect = [0, 0, imgW * scale, imgH * scale];
    %            sIdx = slotOrder(i);
    %            listRects(:, i) = CenterRectOnPointd(baseRect, slotX(sIdx), slotY(sIdx))';
    %        end
    % =====================================================================
    % >>> 여기에 TODO 3 코드를 작성하세요 <<<


    % 키보드, 응시점, 결과 저장 준비
    % [Why] 키 코드를 미리 숫자로 변환해 두어야 응답 루프 안에서 문자열 검색 지연이 생기지 않습니다.
    spaceKey  = KbName('space');
    escKey    = KbName('ESCAPE');
    fixCoords = [-15, 15, 0, 0; 0, 0, -15, 15]; % [Why] 중앙 응시점(+)으로 시선 시작 위치를 통제

    % ---------------------------------------------------------------------
    % [결과 저장 준비 — 이전(9주차/구 보일러플레이트) vs 새 방식 비교]
    %   - 이전 방식(9주차): 현재 폴더에 바로 저장 + cell 배열 result(trial, :) = {...}
    %       -> 단점: 1) CSV 파일이 코드 파일과 뒤섞임
    %                2) 열 번호(1, 2, 3...) 순서가 colNames와 1개라도 어긋나면 에러/오염
    %   - 새 방식(현재): data/ 폴더 자동 생성 + struct(이름표) 저장
    %       -> 장점: 1) 코드와 데이터 폴더 분리, Mac('/')·Win('\') 경로 자동 호환
    %                2) 숫자·문자열을 섞어 넣어도 에러가 없고, 필드명이 곧 CSV 열 이름!
    % ---------------------------------------------------------------------
    % [동작 원리] pwd(현재 작업 폴더 경로) 뒤에 'data'를 OS에 맞게 이어 붙임
    dataDir = fullfile(pwd, 'data');
    % [동작 원리] data 폴더가 아직 없으면(~isfolder) 자동으로 새 폴더 생성(mkdir)
    if ~isfolder(dataDir)
        mkdir(dataDir);
    end
    % [동작 원리] 빈 구조체(struct) 바구니 생성 — 나중에 logData(1).시행번호 = 1 처럼 이름표로 담음
    logData = struct([]);

    % [Why] 실험 시작 직전 실수로 눌려 있던 키가 첫 입력으로 오인되는 것을 막습니다.
    KbReleaseWait;

    %% [Part 3] 첫 화면: 사진 목록 전체를 원형으로 제시
    % =====================================================================
    % TODO 4: 첫 화면 원형 사진 목록 그리기 & 키 입력 대기
    %   [Why - 왜 이 구조를 선택했는가?]
    %     - RestrictKeysForKbCheck로 허용 키(SPACE, ESC)만 감시하면 다른 키 오입력을 원천 차단합니다.
    %     - 키를 누른 직후 KbReleaseWait를 넣어야 한 번 눌렀는데 다음 시행까지 연달아 넘어가는
    %       키 잔여(Carryover) 버그를 막을 수 있습니다.
    %     - 모든 대기 루프에 ESC 탈출 조건을 넣어 언제든 안전하게 실험을 중단할 수 있게 합니다.
    %   [구현 힌트]
    %     1) Screen('FillRect', window, gray);
    %     2) Screen('DrawLines', window, fixCoords, 3, white, [centerX, centerY]); % 중앙 응시점
    %     3) for i = 1:numImages
    %            Screen('DrawTexture', window, texList(i), [], listRects(:, i));
    %        end
    %        % (또는 한 줄 벡터화: Screen('DrawTextures', window, texList, [], listRects);)
    %     4) DrawFormattedText(window, 'Press SPACE to start (ESC to exit)', 'center', screenHeight * 0.92, white);
    %     5) Screen('Flip', window);
    %     6) RestrictKeysForKbCheck([spaceKey, escKey]);
    %        while true -> KbCheck -> escKey(error) / spaceKey(KbReleaseWait; break;)
    %        RestrictKeysForKbCheck([]);
    % =====================================================================
    % >>> 여기에 TODO 4 코드를 작성하세요 <<<


    %% [Part 4] 메인 실험 루프: 중앙 1장씩 제시 (순차 200ms ISI·자극 / 랜덤 키 입력)
    % =====================================================================
    % TODO 5: 제시 순서 설계표(trialOrder) 및 시간 상수(200ms) 정의
    %   [Why - 왜 루프 밖에서 제시 순서와 시간 상수를 미리 정의하는가?]
    %     - 시간(0.2초)을 루프 안에 숫자로 직접 박지 않고 변수(isiDuration, stimDuration)로 빼두면
    %       나중에 200ms -> 300ms로 실험 조건을 바꿀 때 1줄만 수정하면 됩니다.
    %     - randperm(numImages): 중복 없이 1회씩 무작위 제시 (원래 과제 3번: 순서 효과 통제)
    %     - 1:numImages: 배열 순서대로 순차 제시 (고정점 200ms -> 자극 200ms 연속 흐름 비교/검증용)
    %   [구현 힌트]
    %     isiDuration  = 0.2; % 고정점(ISI) 유지 시간: 200ms
    %     stimDuration = 0.2; % 자극(사진) 유지 시간: 200ms (순차 자동 제시 모드용)
    %     totalTrials  = numImages;
    %     if useRandomOrder
    %         trialOrder = randperm(numImages); % 랜덤 제시 (과제 필수 조건)
    %         orderMode  = "랜덤";
    %     else
    %         trialOrder = 1:numImages;         % 배열 순차 제시
    %         orderMode  = "순차";
    %     end
    % =====================================================================
    % >>> 여기에 TODO 5 코드를 작성하세요 <<<


    % (참고: TODO 5를 채운 뒤 아래 for 루프의 주석을 해제하고 TODO 6~7을 본인 생각대로 채우세요)
    % for trial = 1:totalTrials
    %     KbReleaseWait; % [Why] 이전 시행 키 잔여(Carryover) 방지
    %
    %     imgIdx = trialOrder(trial); % 이번 시행에 중앙에 띄울 사진의 배열 인덱스
    %
    %     % -----------------------------------------------------------------
    %     % TODO 6: 중앙에 사진 1장 제시 (분기 A: 순차 200ms+고정점 / 분기 B: 랜덤 키 입력 즉시 전환)
    %     %   [Why - 두 모드의 타이밍 구조를 왜 다르게 설계했는가?]
    %     %     - [분기 A - 순차 200ms]: 짧은 자동 제시에서는 사진끼리 겹쳐 보이는 잔상을 막기 위해
    %     %       고정점(200ms) -> 사진(200ms) 사이에 예약 Flip(t + 0.2 - 0.5*ifi)을 사용합니다.
    %     %     - [분기 B - 랜덤 키 입력]: 과제 요구사항("키를 누르면 1장씩 랜덤으로")에 맞춰
    %     %       고정점 지연 없이 키를 누르는 즉시 다음 사진으로 넘어가도록 단순하고 직관적으로 설계합니다.
    %     %       단, RT는 Flip이 반환한 실제 화면 출력 시각(stimOnset) 기준으로 측정하고 루프 내 WaitSecs는 금지합니다.
    %     %
    %     %   [단계별 구현 힌트]
    %     %     1) 중앙에 띄울 사진 1장의 원본 비율 유지 좌표(singleRect) 계산 (공통):
    %     %        - imgH = imgSizes(imgIdx, 1); imgW = imgSizes(imgIdx, 2);
    %     %        - singleMaxPx = deg2pix(singleStimDeg);
    %     %        - scale = min(singleMaxPx / imgW, singleMaxPx / imgH);
    %     %        - singleRect = CenterRectOnPointd([0, 0, imgW*scale, imgH*scale], centerX, centerY);
    %     %
    %     %     2) 모드별 제시 및 전환 분기:
    %     %        if ~useRandomOrder
    %     %            % [분기 A - 순차 200ms 자동 제시: 고정점 200ms -> 사진 200ms]
    %     %            %   1) 고정점(+) 그리기 -> tFix = Screen('Flip', window);
    %     %            %   2) 사진 그리기 -> stimOnset = Screen('Flip', window, tFix + isiDuration - 0.5 * ifi);
    %     %            %   3) stimOnset + stimDuration(200ms)까지 ESC만 감시하며 대기 (rt = NaN)
    %     %        else
    %     %            % [분기 B - 랜덤 키 입력: 고정점 없이 즉시 사진 제시 -> 키 누르면 다음 사진]
    %     %            %   1) 사진 그리기 -> stimOnset = Screen('Flip', window);
    %     %            %   2) RestrictKeysForKbCheck([spaceKey, escKey]);
    %     %            %   3) while true + KbCheck (WaitSecs 금지!):
    %     %            %        escKey   -> error('사용자에 의해 중단되었습니다.');
    %     %            %        spaceKey -> rt = secs - stimOnset; KbReleaseWait; break;
    %     %            %   4) RestrictKeysForKbCheck([]);
    %     %        end
    %     % -----------------------------------------------------------------
    %     % >>> 여기에 TODO 6 코드를 작성하세요 <<<
    %
    %
    %     % -----------------------------------------------------------------
    %     % TODO 7: 의미 있는 시행 결과 기록 (구술로 설명 가능한 핵심 열만 한글 필드명으로)
    %     %   [Why - 왜 이 6개 열만 저장하는가? (의미 없는 잉여 열 금지)]
    %     %     1) 피험자ID     : 여러 참가자 데이터를 합칠 때 누구 데이터인지 식별
    %     %     2) 제시방식     : "랜덤" vs "순차" 조건을 한눈에 구분
    %     %     3) 시행번호     : 몇 번째 순서로 화면에 제시되었는지 기록
    %     %     4) 원본배열번호 : 폴더의 몇 번째 사진인지 기록 (랜덤이 진짜 섞였는지 검증 근거!)
    %     %     5) 사진파일명   : 실제로 어떤 자극 이미지였는지 매칭
    %     %     6) 반응시간_초  : 랜덤 모드에서는 참가자 RT(secs - stimOnset),
    %     %                       순차 200ms 모드에서는 키 응답이 없으므로 NaN(결측치)으로 명확히 구분
    %     %   [동작 원리]
    %     %     - struct(구조체)는 엑셀의 '1행(trial)'에 '열 이름(필드명) = 값' 형태로 꽂아 넣는 구조입니다.
    %     %     - 9주차의 result(trial, :) = {a, b, c} 처럼 순서를 외울 필요 없이 이름표만 맞으면 됩니다.
    %     %   [구현 힌트]
    %     %     logData(trial).피험자ID     = string(subjectID);
    %     %     logData(trial).제시방식     = orderMode;
    %     %     logData(trial).시행번호     = trial;
    %     %     logData(trial).원본배열번호 = imgIdx;
    %     %     logData(trial).사진파일명   = string(imgFiles(imgIdx).name);
    %     %     logData(trial).반응시간_초  = rt; % 순차 자동 제시 모드에서는 NaN
    %     % -----------------------------------------------------------------
    %     % >>> 여기에 TODO 7 코드를 작성하세요 <<<
    % end

    %% [Part 5] 종료 안내 화면
    % [Why] 실험이 갑자기 꺼지면 피험자가 당황하므로 2초간 종료 안내를 띄운 뒤 닫습니다.
    Screen('FillRect', window, gray);
    DrawFormattedText(window, 'Experiment Finished! Thank you.', 'center', 'center', white);
    tEnd = Screen('Flip', window);
    Screen('FillRect', window, gray);
    Screen('Flip', window, tEnd + 2.0 - 0.5 * ifi);

    %% [Part 6] 정상 결과 저장 (UTF-8 CSV)
    % ---------------------------------------------------------------------
    % [이전 방식(9주차/구 보일러플레이트) vs 현재 방식 비교]
    %   1) 구 보일러플레이트(8cb8c6b): array2table(history, ...) -> 숫자만 가능, 문자열 넣으면 에러
    %   2) 9주차(week_9_IntelMac.m)  : cell2table(result, 'VariableNames', colNames)
    %      -> 열 이름 목록(colNames)을 따로 관리해야 하고, UTF-8 옵션이 없어 한글이 깨질 수 있음
    %   3) 현재 방식(8871d74 개편)   : struct2table(..., 'AsArray', true) + UTF-8 + data/ 폴더
    %      -> 필드명이 자동 열 이름이 되고, 1시행만 저장해도 안 터지며, 한글 깨짐·덮어쓰기 방지!
    % ---------------------------------------------------------------------
    if ~isempty(logData) % [동작 1] 기록된 시행이 1건 이상 있을 때만 저장 실행 (빈 데이터 저장 에러 방지)
        % [동작 2] struct 배열(logData)을 MATLAB 표(table)로 변환
        %          'AsArray', true: 1시행만 기록됐을 때도 MATLAB이 스칼라가 아닌 '1행짜리 표'로 안전 변환
        resultTable = struct2table(logData, 'AsArray', true);

        % [동작 3] 현재 날짜·시각을 '20261201_192530' 형태의 문자열로 생성 (파일 덮어쓰기 방지용)
        timeStr     = string(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));

        % [동작 4] data 폴더 경로 + 'S01_week10_20261201_192530.csv' 파일명을 하나로 합침
        fileName    = fullfile(dataDir, sprintf('%s_week10_%s.csv', subjectID, timeStr));

        % [동작 5] 표(resultTable)를 CSV 파일로 디스크에 저장 ('UTF-8'로 한글 열/파일명 깨짐 방지)
        writetable(resultTable, fileName, 'Encoding', 'UTF-8');
    end

    %% [Part 7] 정상 종료 및 자원 해제
    % [Why] 키 잠금(RestrictKeysForKbCheck), 우선순위(Priority), 커서(ShowCursor)를 원복하지 않으면
    %       실험이 끝난 뒤에도 MATLAB에서 키보드나 마우스가 먹통이 됩니다.
    % (선택) 미리 만든 텍스처 메모리 해제: if exist('texList', 'var'), Screen('Close', texList); end
    RestrictKeysForKbCheck([]);
    Priority(0);
    fclose('all');
    sca;
    ShowCursor;
    disp('Experiment successfully finished');

catch info
    % ---------------------------------------------------------------------
    % [Why - 이전(9주차)과 가장 크게 좋아진 점: ESC 중단 시 데이터 자동 구출!]
    %   - 9주차 catch에는 저장 코드가 없어서 ESC를 누르면 그전까지 모은 데이터가 전부 사라졌습니다.
    %   - 현재 방식은:
    %     1) 화면·키보드·커서 복구를 무조건 최우선 실행 (저장 중 에러가 나도 화면 먹통 방지)
    %     2) exist('logData', 'var'): Part 2 도달 전에 에러가 나 logData 변수가 아직 없어도 에러 안 나게 방어
    %     3) ~isempty(logData): 최소 1시행 이상 진행됐다면 '_aborted.csv' 이름으로 중간 데이터 안전 저장
    %     4) rethrow(info): 원래 발생한 에러 위치와 원인을 명령 창에 그대로 출력해 디버깅 가능하게 함
    % ---------------------------------------------------------------------
    RestrictKeysForKbCheck([]);
    Priority(0);
    fclose('all');
    sca;
    ShowCursor;

    if exist('logData', 'var') && ~isempty(logData)
        resultTable = struct2table(logData, 'AsArray', true);
        timeStr     = string(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
        fileName    = fullfile(dataDir, sprintf('%s_week10_%s_aborted.csv', subjectID, timeStr));
        writetable(resultTable, fileName, 'Encoding', 'UTF-8');
        fprintf('중단 전까지의 결과가 저장되었습니다: %s\n', fileName);
    end

    rethrow(info);
end
