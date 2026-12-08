% 1. 흰 배경에 검은색 사각형이 랜덤하게 배치되어있는 masking 자극을 만드세요.
% 2. Masking 자극의 전체적인 모양을 원으로 만드세요.
% 3. 자극을 사진으로 저장하세요.

%% =========================================================================
% [11주차 과제 — 실습용 뼈대 (Windows Only)]
% 기반 템플릿: boilerplate/Boilerplate_Windows.m
%
% [실습 및 구술 리뷰 활용법]
%   - Windows MATLAB 환경 전용 보일러플레이트가 세팅되어 있습니다.
%   - 'TODO 1' ~ 'TODO 5' 구간을 직접 채워 넣으며 각 블록의 [Why]를
%     구술 리뷰에서 본인 말로 설명할 수 있도록 익혀 보세요!
% =========================================================================

%% [Part 1] 기본 환경 초기화 및 Windows 설정
% [Why] 이전 실행의 변수·열린 창이 남아 있으면 메모리 충돌이나 화면 먹통을 유발하므로
%       항상 작업공간과 PTB 창을 깨끗이 비우고 시작합니다.
clear;
clc;
close all;
sca;

isDebugMode = true; % [Why] true: 실습 시 Sync 경고 완화(1) / false: 본 실험 정밀 Sync 검사(0)

% [Why] MATLAB은 재시작할 때마다 난수 시드가 0으로 고정되어 매번 같은 랜덤 패턴이 나옵니다.
%       실행할 때마다 새로운 Masking 자극이 만들어지도록 현재 시각 기반 시드로 초기화합니다.
rng('shuffle');

if isDebugMode
    Screen('Preference', 'SkipSyncTests', 1);
else
    Screen('Preference', 'SkipSyncTests', 0);
end

% [Why] OS 간 키 이름 차이를 통일(UnifyKeyNames)하면서 익숙한 0~255 색상 체계를 유지합니다.
PsychDefaultSetup(1);

try
    % ---------------------------------------------------------------------
    % 1-1. 모니터 번호 및 기본 색상 정의 (Windows 전체 화면 기준)
    % ---------------------------------------------------------------------
    screens      = Screen('Screens');
    screenNumber = max(screens);
    white        = WhiteIndex(screenNumber);
    black        = BlackIndex(screenNumber);
    gray         = white / 2; % [Why] 중립 회색 배경으로 눈부심/잔상을 줄이고 원형 자극 경계를 뚜렷하게 구분

    [window, windowRect] = Screen('OpenWindow', screenNumber, gray);

    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');
    Screen('TextSize', window, 24);
    HideCursor; % [Why] 마우스 커서가 자극 위에 올라가 함께 캡처되는 오염을 방지

    % [Why] Windows 실험 타이밍 안정성을 위해 우선순위 상향 (종료 시 Priority(0)로 원복)
    Priority(MaxPriority(window));

    screenHeight = windowRect(4);
    [centerX, centerY] = RectCenter(windowRect);
    % [Why] 0.5 픽셀 오차로 사각형 격자 경계가 흐려지거나 GetImage 좌표 에러가 나는 것을 방지
    centerX = round(centerX);
    centerY = round(centerY);

    %% [Part 2] Masking 자극 파라미터, 저장 폴더 및 키 설정
    % =====================================================================
    % TODO 1: 자극 크기·격자 파라미터, 캡처 영역(captureRect), 저장 폴더(images) 설정
    %
    % [Why — 왜 이렇게 설계하는가?]
    %   1. stimSize가 cellSize로 나누어떨어져야(예: 400 / 8 = 50칸) 좌우/상하 대칭 원이 됩니다.
    %   2. blackProb = 0.5로 두어야 흰색과 검은색 비율이 균등해 밝기 편향이 없는 Masking이 됩니다.
    %   3. captureRect는 원 반지름(radius)에 여백(padding)을 더한 정사각형으로 잡아
    %      전체 모니터가 아닌 자극 부분만 깔끔하게 저장합니다.
    %
    % [구현 힌트]
    %   stimSize    = 400;
    %   cellSize    = 8;
    %   radius      = stimSize / 2;
    %   blackProb   = 0.5;
    %   padding     = 40;
    %   captureHalf = radius + padding;
    %   captureRect = round([centerX - captureHalf, centerY - captureHalf, ...
    %                        centerX + captureHalf, centerY + captureHalf]);
    %   gridLeft    = centerX - radius;
    %   gridTop     = centerY - radius;
    %   numCells    = stimSize / cellSize;
    %
    %   saveFolder  = fullfile(pwd, 'images');
    %   if ~isfolder(saveFolder)
    %       mkdir(saveFolder);
    %   end
    % =====================================================================
    % >>> 여기에 TODO 1 코드를 직접 작성하세요 <<<


    spaceKey = KbName('space');
    escKey   = KbName('ESCAPE');
    KbReleaseWait; % [Why] 실행 직전 눌려 있던 키의 잔여 입력 방지

    %% [Part 3] 원형 Masking 자극 생성
    % [Why] 원 바깥쪽 영역이 깔끔한 회색으로 남도록 배경을 먼저 회색으로 채웁니다.
    Screen('FillRect', window, gray);

    % =====================================================================
    % TODO 2: 이중 for 루프로 격자를 순회하며 원 내부 셀에만 랜덤 흑백 사각형 그리기
    %
    % [Why — 왜 이중 for 루프 + 거리 제곱 조건을 쓰는가?]
    %   1. 셀의 '중심 좌표(cellCenterX, cellCenterY)'와 화면 중앙(centerX, centerY)의
    %      거리 제곱 (dx^2 + dy^2 <= radius^2)을 비교하면 sqrt() 없이 원 내부만 골라낼 수 있습니다.
    %   2. 원 안쪽 셀만 50% 확률(rand < blackProb)로 black 또는 white 사각형을 그리면
    %      별도의 알파 마스크 없이도 전체 모양이 자연스럽게 원형인 Masking 자극이 완성됩니다.
    %
    % [구현 힌트]
    %   for row = 1:numCells
    %       for col = 1:numCells
    %           x1 = gridLeft + (col - 1) * cellSize;
    %           y1 = gridTop  + (row - 1) * cellSize;
    %           x2 = x1 + cellSize;
    %           y2 = y1 + cellSize;
    %
    %           cellCenterX = (x1 + x2) / 2;
    %           cellCenterY = (y1 + y2) / 2;
    %           dx = cellCenterX - centerX;
    %           dy = cellCenterY - centerY;
    %
    %           if (dx^2 + dy^2) <= (radius^2)
    %               if rand < blackProb
    %                   cellColor = black;
    %               else
    %                   cellColor = white;
    %               end
    %               Screen('FillRect', window, cellColor, [x1, y1, x2, y2]);
    %           end
    %       end
    %   end
    % =====================================================================
    % >>> 여기에 TODO 2 코드를 직접 작성하세요 <<<


    %% [Part 4] 화면 제시(Flip) -> 캡처(GetImage) -> PNG 저장(imwrite)
    % =====================================================================
    % TODO 3: 화면에 자극을 띄운 뒤(Flip) 자극 영역(captureRect)을 이미지 행렬로 캡처
    %
    % [Why — 왜 반드시 Flip '이후'에 GetImage를 호출하고, dontclear=1을 쓰는가?]
    %   - Screen('FillRect')는 보이지 않는 백버퍼에 그림을 그립니다.
    %   - Screen('GetImage')는 기본적으로 화면에 출력된 전면 버퍼를 읽어오므로,
    %     Flip 전에 호출하면 자극이 없는 빈 회색 화면이 캡처됩니다.
    %   - 네 번째 인자 dontclear=1을 주어야 Flip 이후에도 백버퍼의 자극이 지워지지 않아,
    %     아래 TODO 5에서 안내 문구만 덧붙여 다시 Flip할 때 자극이 그대로 유지됩니다.
    %
    % [구현 힌트]
    %   Screen('Flip', window, [], 1);
    %   imgArray = Screen('GetImage', window, captureRect);
    % =====================================================================
    % >>> 여기에 TODO 3 코드를 직접 작성하세요 <<<


    % =====================================================================
    % TODO 4: 캡처한 이미지 행렬을 무손실 PNG 파일로 저장
    %
    % [Why — 왜 JPG가 아니라 PNG로 저장하고 타임스탬프를 붙이는가?]
    %   1. JPG는 손실 압축이라 흑백 사각형 경계에 흐릿한 노이즈가 생깁니다.
    %      고대비 시각 자극은 픽셀이 그대로 보존되는 무손실 PNG가 표준입니다.
    %   2. 파일명에 현재 시각을 넣으면 반복 실행 시 기존 자극을 덮어쓰지 않습니다.
    %
    % [구현 힌트]
    %   timeStamp = char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
    %   fileName  = sprintf('masking_stim_%s.png', timeStamp);
    %   savePath  = fullfile(saveFolder, fileName);
    %   imwrite(imgArray, savePath);
    % =====================================================================
    % >>> 여기에 TODO 4 코드를 직접 작성하세요 <<<


    %% [Part 5] 자극 육안 확인 대기 및 안전 종료
    % =====================================================================
    % TODO 5: 저장 완료 안내 문구를 자극 아래에 띄우고, SPACE 또는 ESC 입력 시 종료
    %
    % [Why — 왜 키 대기를 넣고, 캡처 후에 안내 문구를 띄우는가?]
    %   1. 저장 직후 바로 sca로 닫히면 자극이 원형으로 잘 만들어졌는지 눈으로 확인할 수 없습니다.
    %   2. 캡처 완료 후 TODO 3에서 유지해 둔 백버퍼 자극 아래에 안내 문구만 그려 Flip하면
    %      사진에는 글자가 안 찍히고 화면에서는 자극과 안내를 함께 볼 수 있습니다.
    %
    % [구현 힌트]
    %   infoText = sprintf('Saved: %s | Press SPACE or ESC to exit', fileName);
    %   textY    = min(captureRect(4) + 30, screenHeight - 40);
    %   DrawFormattedText(window, infoText, 'center', textY, white);
    %   Screen('Flip', window);
    %
    %   RestrictKeysForKbCheck([spaceKey, escKey]);
    %   while true
    %       [~, ~, keyCode] = KbCheck;
    %       if keyCode(spaceKey) || keyCode(escKey)
    %           KbReleaseWait;
    %           break;
    %       end
    %   end
    %   RestrictKeysForKbCheck([]);
    % =====================================================================
    % >>> 여기에 TODO 5 코드를 직접 작성하세요 <<<


    % 정상 종료 시 OS 우선순위, 커서, PTB 창 원복
    Priority(0);
    ShowCursor;
    sca;

catch info
    % [Why] 에러 발생 시에도 전체 화면과 키 잠금이 남지 않도록 반드시 안전 해제합니다.
    Priority(0);
    RestrictKeysForKbCheck([]);
    ShowCursor;
    sca;
    rethrow(info);
end
