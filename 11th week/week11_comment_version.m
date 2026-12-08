% 1. 흰 배경에 검은색 사각형이 랜덤하게 배치되어있는 masking 자극을 만드세요.
% 2. Masking 자극의 전체적인 모양을 원으로 만드세요.
% 3. 자극을 사진으로 저장하세요.

%% =========================================================================
% [11주차 과제 — 학습용 (구술 리뷰 대비 Line-by-Line 해설판, Windows 기준)]
% 각 줄과 설계 결정마다 [역할 / 왜 / 대안 / 선택]을 달아두었습니다.
%
% [핵심 실험 설계 이유 요약]
%   1. 회색 배경(gray): 흰/검은 배경은 눈부심과 잔상(교란 변인)을 유발하므로
%      중립 회색 위에 원형 자극을 올려 자극 경계와 대비를 안정적으로 유지합니다.
%   2. 격자(cellSize) + 원 거리 조건(dx^2 + dy^2 <= radius^2):
%      알파 마스크나 복잡한 이미지 합성 없이, 기존 주차에서 익숙한 이중 for문과
%      Screen('FillRect')만으로 참고 이미지와 동일한 픽셀 블록 원형 Masking을 구현합니다.
%   3. Screen('Flip') 직후 Screen('GetImage') + PNG 저장:
%      Flip 전에는 백버퍼에만 그려져 있어 빈 화면이 캡처됩니다. 반드시 Flip 후
%      자극 정사각형 영역(captureRect)만 잘라 무손실 PNG로 저장해 경계 번짐을 막습니다.
% =========================================================================

%% [Part 1] 기본 환경 초기화 및 Windows 설정
clear;     % [역할] 작업공간 변수 전부 삭제 | [왜] 이전 실행 변수가 남아 충돌하는 것 방지 | [대안] clearvars | [선택] 실험 시작 시 완전 초기화가 안전
clc;       % [역할] 명령 창 로그 지우기 | [왜] 이전 출력과 새 실행 로그 구분 | [대안] 생략 가능 | [선택] 디버깅 가독성 확보
close all; % [역할] 열린 MATLAB figure 창 닫기 | [왜] 백그라운드 그래프 창 메모리 점유 방지 | [대안] close | [선택] 일괄 정리
sca;       % [역할] Screen('CloseAll') 축약어, 열린 PTB 창 전부 닫기 | [왜] 이전 에러로 남은 창 복구 | [대안] Screen('CloseAll') | [선택] 짧은 표준 관용구

isDebugMode = true; % [역할] 연습/실전 모드 스위치 | [왜] 한 줄만 바꿔 Sync 검사 강도 전환 | [대안] 아래 숫자를 매번 직접 수정 | [선택] 실수 방지용 스위치

rng('shuffle'); % [역할] 현재 시각 기준으로 난수 시드 초기화 | [왜] MATLAB은 재시작마다 시드 0으로 고정돼 매번 똑같은 랜덤 사각형만 생성됨 | [대안] rng(고정숫자) | [선택] 실행할 때마다 새로운 랜덤 Masking 자극 생성
seedInfo = rng; % [역할] 방금 섞인 시드 정보 보관 | [왜] 추후 동일한 Masking 패턴을 재현해야 할 때 seedInfo.Seed로 복원 가능 | [대안] 생략 | [선택] 연구 재현성(Reproducibility) 확보

if isDebugMode
    Screen('Preference', 'SkipSyncTests', 1); % [역할] 연습 모드: Sync 경고 완화 | [왜] 일반/듀얼 모니터에서 Sync 실패로 창이 안 열리는 것 방지 | [대안] 2(완전 생략) | [선택] Windows에서는 1로도 창이 잘 열리며 기본 진단 로그 유지
else
    Screen('Preference', 'SkipSyncTests', 0); % [역할] 실전 모드: 정밀 주사율 동기화 검사 | [왜] 본 실험 환경에서 타이밍 신뢰도 검증 | [대안] 1 | [선택] Windows 표준 검증
end

PsychDefaultSetup(1); % [역할] 키 이름 OS 통일(UnifyKeyNames) + 0~255 색상 체계 유지 | [왜] OS별 키 이름 차이 해결 | [대안] PsychDefaultSetup(2) | [선택] (2)는 색상이 0~1 소수로 바뀌어 헷갈리므로 익숙한 0~255 체계인 (1) 선택

try % [역할] 실행 중 에러 또는 ESC 중단 시 catch 블록으로 안전 복구 | [왜] PTB 전체 화면이 열린 채 멈추면 마우스/키보드가 잠길 수 있음 | [대안] try 없이 작성 | [선택] PTB 실험 필수 안전장치

    % ---------------------------------------------------------------------
    % 1-1. 모니터, 색상 및 화면 창 설정
    % ---------------------------------------------------------------------
    screens      = Screen('Screens');        % [역할] 연결된 모니터 번호 목록 조회 | [왜] 단일/듀얼 모니터 환경에 동적 대응 | [대안] 0 하드코딩 | [선택] 보조 모니터 연결 대응
    screenNumber = max(screens);             % [역할] 가장 큰 번호의 모니터 선택 | [왜] 실험용 외부 모니터가 보통 높은 번호로 잡힘 | [대안] min(screens) | [선택] 실험실 표준
    white        = WhiteIndex(screenNumber); % [역할] 모니터 흰색 값(보통 255) 조회 | [왜] 모니터 색 깊이에 자동 맞춤 | [대안] 255 직접 입력 | [선택] 하드웨어 호환성
    black        = BlackIndex(screenNumber); % [역할] 모니터 검은색 값(보통 0) 조회 | [왜] 상동 | [대안] 0 직접 입력 | [선택] 상동
    gray         = white / 2;                % [역할] 중간 회색 배경값 계산 | [왜] 참고 이미지의 회색 배경 재현 + 눈부심/잔상 교란 변인 제거 | [대안] [128 128 128] | [선택] white 기준 비율로 명확하게 정의

    [window, windowRect] = Screen('OpenWindow', screenNumber, gray); % [역할] 회색 전체 화면 창 열기 | [왜] 자극을 그릴 창 핸들(window)과 해상도(windowRect) 확보 | [대안] 창 모드 [0 0 1280 800] | [선택] Windows 제출 표준은 전체 화면

    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA'); % [역할] 알파 블렌딩 활성화 | [왜] 안내 문구 글자 테두리를 부드럽게 렌더링 | [대안] 생략 | [선택] 텍스트 가독성 확보
    Screen('TextSize', window, 24); % [역할] 안내 문구 기본 글자 크기 지정 | [왜] 기본 글꼴 크기가 OS/모니터마다 달라 너무 작게 나올 수 있음 | [대안] 호출마다 지정 | [선택] 한 곳에서 통일 관리
    HideCursor;                     % [역할] 마우스 커서 숨기기 | [왜] 커서가 자극 위에 올라가 함께 캡처되거나 시선을 방해하는 것 방지 | [대안] ShowCursor 유지 | [선택] 자극 캡처 오염 방지 필수

    Priority(MaxPriority(window));  % [역할] MATLAB/PTB 프로세스 우선순위 상향 | [왜] OS 백그라운드 작업 간섭 최소화(종료 시 Priority(0) 원복) | [대안] 생략 | [선택] Windows 보일러플레이트 표준 유지

    screenHeight = windowRect(4); % [역할] 화면 세로 픽셀 수 추출 | [왜] 하단 안내 문구가 화면 밖으로 잘리지 않게 위치 제한 | [대안] 1080 하드코딩 | [선택] 모든 해상도 대응
    [centerX, centerY] = RectCenter(windowRect); % [역할] 화면 정중앙 좌표 계산 | [왜] 원형 Masking 자극을 화면 중앙에 정확히 배치 | [대안] [windowRect(3)/2, windowRect(4)/2] | [선택] PTB 내장 함수가 의도가 명확
    centerX = round(centerX); % [역할] 중심 X 좌표를 정수로 반올림 | [왜] 0.5 픽셀 오차로 사각형 격자 경계가 흐려지거나 GetImage 좌표 에러가 나는 것 방지 | [대안] floor | [선택] 가장 가까운 정수 픽셀 정렬
    centerY = round(centerY); % [역할] 중심 Y 좌표를 정수로 반올림 | [왜] 상동 | [대안] floor | [선택] 상동

    %% [Part 2] Masking 자극 파라미터, 저장 폴더 및 키 설정
    % [설계 이유]
    %   - stimSize(400)가 cellSize(8)로 나누어떨어져야(50x50 격자) 가장자리 여백 없이 대칭적인 원이 됩니다.
    %   - blackProb(0.5)는 흰색과 검은색 비율을 50:50으로 맞춰 시각 차폐(Masking) 시 밝기 편향을 없앱니다.
    stimSize  = 400;          % [역할] 원형 Masking 자극의 지름(픽셀) | [왜] 화면에서 충분히 크면서 50x50 격자가 깔끔하게 보이는 크기 | [대안] 300, 500 | [선택] cellSize(8)의 정수배
    cellSize  = 8;            % [역할] 개별 흑백 사각형 1칸의 한 변 길이(픽셀) | [왜] 참고 이미지처럼 격자 무늬가 또렷하게 보이도록 설정 | [대안] 4(더 촘촘), 10(더 큼) | [선택] 참고 이미지 밀도와 유사
    radius    = stimSize / 2; % [역할] 원형 Masking 자극의 반지름(200px) | [왜] 중심에서 각 셀까지의 거리를 반지름과 비교해 원 안쪽만 채우기 위함 | [대안] stimSize * 0.5 | [선택] 수학적 직관성
    blackProb = 0.5;          % [역할] 각 사각형이 검은색이 될 확률(50%) | [왜] 흰 배경과 검은 사각형이 균등하게 섞여 특정 밝기 편향을 방지 | [대안] 0.3~0.7 조절 가능 | [선택] 표준 이진 노이즈(Binary Noise) 비율
    padding   = 40;           % [역할] 저장할 이미지에서 원 바깥 회색 여백(픽셀) | [왜] 참고 이미지처럼 회색 정사각형 프레임 안에 원이 여유 있게 담기도록 함 | [대안] 0(원에 딱 맞춤) | [선택] 참고 이미지 비율 재현

    % [역할] 원형 자극을 감싸는 정사각형 캡처 영역 [left, top, right, bottom] 계산
    % [왜] 전체 모니터(1920x1080)가 아니라 자극 영역(480x480)만 잘라 저장해야 추후 실험에서 자극 이미지로 바로 재사용 가능
    captureHalf = radius + padding;
    captureRect = round([centerX - captureHalf, centerY - captureHalf, ...
                         centerX + captureHalf, centerY + captureHalf]);

    % [역할] 자극을 구성할 정사각형 격자의 좌상단 시작 좌표 및 칸 수 계산
    % [왜] 화면 정중앙을 기준으로 좌우/상하 대칭되게 격자를 깔기 위함
    gridLeft   = centerX - radius;
    gridTop    = centerY - radius;
    numCells   = stimSize / cellSize; % 400 / 8 = 50칸 (가로 50칸 x 세로 50칸)

    % [역할] 저장 폴더(images) 자동 생성
    % [왜] 코드 파일과 생성된 자극 이미지를 분리 관리하고, 폴더가 없을 때 imwrite 에러 방지
    saveFolder = fullfile(pwd, 'images');
    if ~isfolder(saveFolder)
        mkdir(saveFolder);
    end

    % [역할] 종료 대기용 키 코드 정의
    % [왜] 저장 후 사용자가 화면으로 자극을 눈으로 확인한 뒤 원하는 시점에 안전하게 닫도록 함
    spaceKey = KbName('space');
    escKey   = KbName('ESCAPE');
    KbReleaseWait; % [역할] 시작 전 눌린 키 잔여 입력 제거 | [왜] 실행 직후 의도치 않게 창이 닫히는 것 방지

    %% [Part 3] 원형 Masking 자극 생성 (이중 for 루프 + 원 거리 조건)
    % [역할] 배경을 회색으로 초기화
    % [왜] 원 바깥쪽 영역이 깔끔한 회색으로 유지되도록 밑바탕을 먼저 칠함
    Screen('FillRect', window, gray);

    % [구술 리뷰 핵심 — 왜 이중 for 루프 + 거리 조건을 선택했는가?]
    %   - 대안 1: 흰 원(FillOval) 위에 검은 사각형만 그린 뒤 원 밖을 알파 마스크로 가리기 -> 텍스처/알파 설정이 복잡함
    %   - 대안 2: rects(4xN), colors(3xN) 행렬에 모아 Screen('FillRect') 1회 일괄 호출 -> 실시간 애니메이션 시 빠름
    %   - 선택 이유: 자극을 1회만 그려 캡처하는 과제이므로, 기존 주차에서 익숙한 이중 for 루프로
    %     각 칸의 중심이 원 안에 있는지(dx^2 + dy^2 <= radius^2) 판정해 흰/검 사각형을 채우는 방식이
    %     가장 읽기 쉽고 참고 이미지의 픽셀 블록 원형 경계와 정확히 일치합니다.
    for row = 1:numCells
        for col = 1:numCells
            % 현재 셀의 좌상단(x1, y1)과 우하단(x2, y2) 픽셀 좌표 계산
            x1 = gridLeft + (col - 1) * cellSize;
            y1 = gridTop  + (row - 1) * cellSize;
            x2 = x1 + cellSize;
            y2 = y1 + cellSize;

            % 현재 셀의 중심 좌표 계산
            % [왜] 셀 모서리가 아니라 '셀 중심'을 기준으로 원 내부 여부를 판정해야 상하좌우 대칭이 정확히 맞음
            cellCenterX = (x1 + x2) / 2;
            cellCenterY = (y1 + y2) / 2;

            % 원 중심으로부터의 거리 제곱 계산 (피타고라스 정리)
            % [왜] sqrt(dx^2 + dy^2) <= radius 와 수학적으로 동일하면서 불필요한 제곱근 연산을 줄임
            dx = cellCenterX - centerX;
            dy = cellCenterY - centerY;

            if (dx^2 + dy^2) <= (radius^2)
                % 원 내부 셀인 경우: 50% 확률로 검은색 사각형 또는 흰색 배경 사각형 결정
                % [왜] 흰 배경(white) 위에 검은 사각형(black)이 랜덤하게 배치된 Masking 효과 생성
                if rand < blackProb
                    cellColor = black;
                else
                    cellColor = white;
                end

                % 결정된 색으로 해당 격자 칸 사각형 그리기
                Screen('FillRect', window, cellColor, [x1, y1, x2, y2]);
            end
            % 원 바깥쪽 셀은 아무것도 그리지 않아 회색 배경(gray)이 그대로 유지됨
        end
    end

    %% [Part 4] 화면 제시(Flip) -> 자극 영역 캡처(GetImage) -> PNG 사진 저장(imwrite)
    % [역할] 백버퍼에 그려둔 원형 Masking 자극을 실제 화면에 표시 (dontclear=1로 백버퍼 유지)
    % [왜 — 매우 중요!]
    %   1. Screen('GetImage')는 화면에 이미 표시된 전면 버퍼(frontBuffer)를 읽어오므로,
    %      반드시 Screen('Flip')을 먼저 호출한 뒤에 캡처해야 빈 회색 화면이 저장되지 않습니다.
    %   2. 네 번째 인자 dontclear=1을 주어야 Flip 이후에도 백버퍼에 자극이 지워지지 않고 남아,
    %      캡처 직후 아래쪽에 안내 문구만 덧붙여 다시 Flip할 때 자극이 사라지지 않습니다.
    Screen('Flip', window, [], 1);

    % [역할] 표시된 화면에서 자극 정사각형 영역(captureRect)만 RGB 이미지 행렬로 캡처
    % [왜] 전체 화면이 아닌 자극 영역만 잘라 저장해야 추후 인지실험 자극 이미지로 바로 활용 가능
    imgArray = Screen('GetImage', window, captureRect);

    % [역할] 실행 시각이 포함된 고유 파일명 생성 및 PNG 포맷으로 저장
    % [왜 1] 타임스탬프를 붙이면 여러 번 실행해도 이전에 만든 Masking 자극을 덮어쓰지 않음
    % [왜 2] JPG는 손실 압축이라 흑백 경계가 흐려지므로(아티팩트), 흑백 고대비 자극은 무손실 PNG가 표준
    timeStamp = char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
    fileName  = sprintf('masking_stim_%s.png', timeStamp);
    savePath  = fullfile(saveFolder, fileName);
    imwrite(imgArray, savePath);

    % [역할] 캡처가 끝난 뒤, 자극 아래(캡처 영역 바깥)에 저장 완료 안내 문구 표시
    % [왜] 캡처 전에 글자를 그리면 사진에 글자가 찍힐 수 있으므로, 저장 완료 후 확인용 안내만 추가
    infoText = sprintf('Saved: %s | Press SPACE or ESC to exit', fileName);
    textY    = min(captureRect(4) + 30, screenHeight - 40); % 화면 하단 잘림 방지
    DrawFormattedText(window, infoText, 'center', textY, white);
    Screen('Flip', window); % [왜] 앞선 Flip에서 dontclear=1로 유지된 자극 위에 안내 문구가 함께 표시됨

    %% [Part 5] 자극 확인 대기 및 정상 안전 종료
    % [역할] SPACE 또는 ESC 입력이 올 때까지 화면 유지
    % [왜] 저장 직후 창이 바로 닫히면 생성된 자극이 원형인지 육안으로 확인할 수 없음
    RestrictKeysForKbCheck([spaceKey, escKey]);
    while true
        [~, ~, keyCode] = KbCheck;
        if keyCode(spaceKey) || keyCode(escKey)
            KbReleaseWait;
            break;
        end
    end
    RestrictKeysForKbCheck([]);

    % [역할] 정상 종료 시 OS 우선순위, 커서, PTB 창 원복
    Priority(0);
    ShowCursor;
    sca;
    fprintf('Masking 자극 저장 완료: %s (Seed: %d)\n', savePath, seedInfo.Seed);

catch info
    % [역할] 실행 중 에러 또는 강제 중단 시 화면/키보드/우선순위 안전 복구
    % [왜] catch 블록 없이 에러가 나면 전체 화면이 닫히지 않아 키 입력이 잠길 수 있음
    Priority(0);
    RestrictKeysForKbCheck([]);
    ShowCursor;
    sca;
    rethrow(info);
end
