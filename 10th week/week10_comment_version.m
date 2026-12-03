% 1. 본인이 원하는 사진 5장을 준비해주세요.
% 2. 첫 화면에 사진 목록 5장을 보여주세요.
% 3. 키보드를 누르면 1장씩 랜덤한 순서로 보여주세요.

%% =========================================================================
% [10주차 과제 완성본 — 다이어트 + 구술 리뷰 대비 Line-by-Line 해설판]
% 각 줄마다 [역할 / 왜 / 대안 / 선택 이유]를 달아두었습니다.
% =========================================================================

%% [Part 1] 기본 세팅 및 Windows 초기화
clear;     % [역할] 작업공간의 모든 변수 삭제 | [왜] 이전 실험 변수가 남아 충돌하는 것 방지 | [대안] clearvars(특정 변수만 삭제) | [선택] 실험 시작 시 완전히 비우고 시작하는 게 가장 안전
clc;       % [역할] 명령 창 화면 지우기 | [왜] 이전 에러/로그와 새 실행 출력을 구분 | [대안] 생략 가능 | [선택] 디버깅 가독성 확보
close all; % [역할] 열린 MATLAB figure 창 모두 닫기 | [왜] 백그라운드 그래프 창이 메모리를 점유하는 것 방지 | [대안] close(특정 창) | [선택] 일괄 정리
sca;       % [역할] Screen('CloseAll')의 축약어, 열린 PTB 창 전부 닫기 | [왜] 이전 실행이 에러로 멈춰 화면이 남아있을 때 복구 | [대안] Screen('CloseAll') | [선택] 짧고 표준 관용구

subjectID   = 'S01'; % [역할] 피험자 식별자 문자열 | [왜] 결과 CSV 파일명이 덮어씌워지지 않게 구분 | [대안] input/inputdlg로 매번 입력받기 | [선택] 최소 구현에선 하드코딩이 빠르고 창 가림 실수 없음
isDebugMode = true;  % [역할] 연습/실전 모드 스위치 | [왜] 한 줄만 true/false로 바꿔 연습(Sync 완화)과 본 실험(엄격 검사)을 전환 | [대안] 아래 SkipSyncTests 숫자를 매번 직접 고치기 | [선택] 실수 방지용 스위치

rng('shuffle'); % [역할] 현재 시각으로 난수 시드 섞기 | [왜] MATLAB은 재시작마다 시드 0으로 고정돼 같은 순서만 나옴 | [대안] rng(고정숫자) | [선택] 피험자마다 다른 랜덤 순서 보장
seedInfo = rng; % [역할] 방금 섞인 현재 시드/상태 구조체 저장 | [왜] 추후 CSV의 seedInfo.Seed로 rng(시드)를 호출해 동일 순서 재현 | [대안] s = rng('shuffle') | [선택] rng('shuffle') 반환값은 셔플 '이전' 상태이므로 반드시 두 줄로 분리

if isDebugMode
    Screen('Preference', 'SkipSyncTests', 1); % [역할] 연습 모드: Sync 경고 완화 | [왜] 일반 모니터/듀얼 화면에서 Sync 실패로 창이 안 열리는 것 방지 | [대안] 2(완전 생략) | [선택] Windows는 1로도 창이 잘 열리며 기본 타이밍 로그 유지
else
    Screen('Preference', 'SkipSyncTests', 0); % [역할] 실전 모드: 정밀 주사율 Sync 검사 | [왜] 본 실험에서는 프레임 드랍 없는 정확한 타이밍 검증 필요 | [대안] 1 | [선택] 본 실험 타이밍 신뢰도 확보
end

PsychDefaultSetup(1); % [역할] 키 이름 OS 통일(UnifyKeyNames) + 0~255 색상 체계 유지 | [왜] Mac/Windows 키 이름 차이 해결 | [대안] PsychDefaultSetup(2) 또는 KbName('UnifyKeyNames') 단독 호출 | [선택] (2)는 색상이 0~1 소수로 바뀌어 헷갈리므로 익숙한 0~255를 쓰는 (1) 선택

try % [역할] 본 실험 중 에러/ESC 발생 시 catch로 안전 복구 | [왜] 창이 열린 채 멈추면 마우스/키보드가 잠길 수 있음 | [대안] try 없이 작성 | [선택] PTB 실험에서는 화면 복구와 데이터 보존을 위해 필수

    screens      = Screen('Screens');        % [역할] 연결된 모니터 번호 목록 조회 | [왜] 단일/듀얼 모니터 번호를 동적으로 얻기 위함 | [대안] 0 하드코딩 | [선택] 보조 모니터 연결 환경 대응
    screenNumber = max(screens);             % [역할] 가장 큰 번호의 모니터 선택 | [왜] 보조(실험용) 모니터가 보통 1, 2번으로 잡힘 | [대안] min(screens) | [선택] 실험용 외부 모니터 우선 선택 표준
    white        = WhiteIndex(screenNumber); % [역할] 해당 모니터의 흰색 값(보통 255) 조회 | [왜] 모니터 색 깊이에 따라 자동 맞춤 | [대안] 255 직접 입력 | [선택] 하드웨어 호환성
    gray         = white / 2;                % [역할] 중간 회색 배경값 계산 | [왜] 흰/검은 배경은 눈부심과 잔상(교란 변인)을 유발 | [대안] [128 128 128] | [선택] white 기준 비율로 깔끔하게 계산

    [window, windowRect] = Screen('OpenWindow', screenNumber, gray); % [역할] 회색 전체 화면 창 열기 | [왜] 실제 자극을 그릴 창 핸들(window)과 해상도(windowRect) 획득 | [대안] [0 0 1280 800] 창 모드 | [선택] Windows 본 실험 표준은 전체 화면
    Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA'); % [역할] 알파(투명도) 블렌딩 활성화 | [왜] 텍스트 테두리 안티에일리어싱과 PNG 투명 배경 깨짐 방지 | [대안] 생략 | [선택] 글자·이미지 품질 확보
    Screen('TextSize', window, 24); % [역할] 안내 문구 기본 글자 크기 설정 | [왜] 기본값이 너무 작거나 OS마다 다름 | [대안] DrawFormattedText마다 크기 변경 | [선택] 한 번에 통일
    HideCursor;                     % [역할] 마우스 커서 숨기기 | [왜] 화면 위 커서가 피험자 시선을 끄는 교란 변인 제거 | [대안] ShowCursor 유지 | [선택] 키보드 과제이므로 커서 숨김이 표준

    screenWidth  = windowRect(3);            % [역할] 화면 가로 픽셀 수 | [왜] 창 크기에 비례한 배치 계산 | [대안] 1920 하드코딩 | [선택] 어떤 해상도에서도 깨지지 않게 동적 계산
    screenHeight = windowRect(4);            % [역할] 화면 세로 픽셀 수 | [왜] 상동 | [대안] 1080 하드코딩 | [선택] 상동
    [centerX, centerY] = RectCenter(windowRect); % [역할] 화면 정중앙 좌표 | [왜] 응시점·원형 배치·사진 중앙 정렬 기준점 | [대안] [screenWidth/2, screenHeight/2] | [선택] PTB 내장 함수가 의도가 더 명확
    frameTime = Screen('GetFlipInterval', window); % [역할] 1프레임 갱신 시간(예: 60Hz -> 0.0167초) | [왜] 예약 Flip 시 반 프레임 앞당겨 프레임 밀림 방지 | [대안] 고정 WaitSecs | [선택] 화면 갱신 주기에 딱 맞춘 정밀 타이밍

    %% [Part 2] 경로 설정 -> 사진 정중앙 크롭 & 사전 로딩 -> 실험/기록 변수 준비
    % [쉬운 이해] MATLAB에서 10th week 폴더를 열어두고 F5로 실행하면 그냥 'images', 'data'만 써도 알아서 현재 폴더 안의 폴더를 찾습니다.
    imageFolder = 'images'; % [역할] 사진이 들어있는 상대 폴더 경로 | [왜] 현재 작업 폴더(10th week) 기준으로 바로 찾기 때문 | [대안] fileparts(mfilename('fullpath')) | [선택] 훨씬 짧고 직관적
    saveFolder  = 'data';   % [역할] 결과 CSV 저장 폴더 경로 | [왜] 코드와 결과 파일 분리 | [대안] 현재 폴더에 바로 저장 | [선택] 폴더 정리 용이
    if ~isfolder(saveFolder) % [역할] data 폴더가 없으면 자동 생성 | [왜] 없는 폴더에 writetable 시 에러 발생 | [대안] 수동으로 폴더 만들기 | [선택] 실행 편의성
        mkdir(saveFolder);
    end

    % [역할] png/jpg/jpeg 파일 목록 스캔 | [왜] 3가지 대표 이미지 확장자 모두 지원 | [대안] '*.jpg'만 스캔 | [선택] 어떤 사진을 넣어도 동작하도록 확장
    % [주의] dir()는 세로 열 벡터이므로 세미콜론(;)으로 세로 결합해야 함 (쉼표 , 로 가로 결합 시 행 수 불일치 에러)
    imageFiles = [dir(fullfile(imageFolder, '*.png')); ...
                  dir(fullfile(imageFolder, '*.jpg')); ...
                  dir(fullfile(imageFolder, '*.jpeg'))];
    if isempty(imageFiles) % [역할] 사진 0장일 때 즉시 명확한 에러 출력 | [왜] 빈 루프가 도는 대신 원인을 바로 알림 | [대안] assert | [선택] 한글 에러 메시지가 직관적
        error('images 폴더에 사진이 없습니다: %s', imageFolder);
    end

    [~, sortOrder] = sort({imageFiles.name}); % [역할] 파일명 알파벳/숫자순 정렬 | [왜] OS 파일시스템마다 dir() 반환 순서가 다름 | [대안] 정렬 생략 | [선택] 재현성과 사진번호 일관성 확보
    imageFiles = imageFiles(sortOrder);       % [역할] 정렬된 순서대로 목록 재배치 | [왜] 상동 | [대안] 상동 | [선택] 상동
    imageCount = length(imageFiles);          % [역할] 불러온 사진 총 개수 | [왜] 5장이든 20장이든 자동으로 동작하게 확장 | [대안] 5 하드코딩 | [선택] 개수 변화에 견고한 코드

    for i = 1:imageCount % [역할] 실험 시작 전 모든 사진을 정중앙 정사각형으로 크롭 후 GPU 텍스처로 사전 로딩
        imageNames{i} = imageFiles(i).name; % [역할] CSV 기록용 파일명 저장
        imageData     = imread(fullfile(imageFolder, imageFiles(i).name)); % [왜] 디스크 읽기는 느리므로 루프 밖에서 미리 수행 | [대안] 매 시행마다 imread | [선택] 프레임 드랍 방지
        [origHeight, origWidth, ~] = size(imageData);
        % [역할] 원본 정중앙(origWidth/2, origHeight/2)에 짧은 변(minSide) 크기의 정사각형 자를 틀(cropBox) 계산
        % [왜] 행렬 슬라이싱(+1/-1) 대신 이미 쓰는 CenterRectOnPoint를 재사용하면 코드가 짧고 설명이 직관적임
        % [대안] imageData(startY:..., startX:..., :) 직접 슬라이싱 또는 imcrop(툴박스 필요)
        minSide      = min(origHeight, origWidth);
        cropBox(i,:) = CenterRectOnPoint([0, 0, minSide, minSide], origWidth / 2, origHeight / 2);
        imageTextures(i) = Screen('MakeTexture', window, imageData); % [왜] 원본 전체를 GPU 텍스처로 올리고 그릴 때 cropBox만 잘라 씀
    end

    randomOrder   = randperm(imageCount); % [역할] 1~imageCount를 중복 없이 무작위 섞기 | [왜] 순서 효과 통제 및 모든 사진 1회씩 보장 | [대안] 루프 안 randi | [선택] randi는 같은 사진이 중복 출현할 수 있음
    spaceKey      = KbName('space');      % [역할] 스페이스바 키 코드 조회 | [왜] 숫자 키코드(예: 32/49)는 OS마다 다름 | [대안] 숫자 직접 입력 | [선택] OS 독립적
    escKey        = KbName('ESCAPE');     % [역할] ESC 키 코드 조회 | [왜] 언제든 안전하게 실험 중단 | [대안] 중단 키 없음 | [선택] 전체화면 잠김 방지 필수 안전장치
    fixationCross = [-15, 15, 0, 0; 0, 0, -15, 15]; % [역할] 중앙(+) 십자선 2개 선분 좌표 | [왜] DrawLines용 2x4 행렬 규격 | [대안] DrawFormattedText('+') | [선택] 폰트 렌더링 오차 없이 정확한 정중앙 선분
    trialResults  = struct([]);           % [역할] 결과 기록용 빈 구조체 | [왜] 열 이름표로 기록해 열 순서 실수 방지 | [대안] 숫자 행렬(zeros) | [선택] 문자열(파일명)과 숫자를 함께 표로 저장하기 좋음

    KbReleaseWait; % [역할] 시작 전 눌려 있던 키가 떼어질 때까지 대기 | [왜] 실행 단축키(F5/Enter) 잔여 입력이 첫 화면을 바로 넘기는 것 방지 | [대안] WaitSecs(0.5) | [선택] 고정 시간 대기보다 정확하고 빠름

    %% [Part 3] 첫 화면: Visual Search 원형 배치 & 키 입력 대기
    Screen('FillRect', window, gray); % [역할] 백버퍼 전체를 회색으로 칠해 이전 잔상 지우기 | [왜] 깨끗한 도화지 준비 | [대안] Flip 시 자동 지우기 | [선택] 명시적 초기화가 가독성 좋음

    circleRadius  = min(screenWidth, screenHeight) * 0.28; % [역할] 원 반지름 = 짧은 변의 28% | [왜] 16:9 화면에서도 위아래가 안 잘리고 6시 방향 사진과 하단 문구가 안 겹침 | [대안] 고정 픽셀(300) | [선택] 해상도 무관 비율 배치
    spacePerImage = (2 * pi * circleRadius) / imageCount;  % [역할] 원 둘레를 사진 수로 나눈 1장당 할당 간격 | [왜] 사진이 많아질수록 1장당 공간을 줄여 겹침 방지 | [대안] 2*r*sin(pi/N) 현의 길이 | [선택] 둘레 나누기가 직관적이고 설명이 쉬움
    thumbSize     = min(floor(min(screenWidth, screenHeight) * 0.18), floor(spacePerImage * 0.65)); % [역할] 모든 사진이 똑같이 쓸 정사각형 한 변 크기 | [왜] 이미 정중앙 크롭을 했으므로 모든 사진이 찌그러짐 없이 100% 동일 크기로 제시됨

    % [4주차 패턴 + PTB 표준] linspace로 0~360도를 N등분하고, 겹치는 끝점(360도 == 0도) 제거 후 cosd/sind로 한 번에 좌표 계산
    angles      = linspace(0, 360, imageCount + 1); % [역할] 0~360도를 N+1개 각도로 균등 분할 | [왜] 4주차 도(degree) 단위 패턴 그대로 재사용 | [대안] for문 안 (i-1)*360/N | [선택] 한 줄로 각도 배열 생성
    angles(end) = [];                               % [역할] 마지막 끝점(360도) 제거 | [왜] 0도와 360도는 같은 위치라 안 빼면 첫 사진과 마지막 사진이 겹침 | [대안] 1:end-1 인덱싱 | [선택] PTB 커뮤니티 가장 표준적인 관용구
    imageX      = centerX + circleRadius * cosd(angles); % [역할] 모든 사진의 X좌표 한 번에 계산 | [왜] 도(degree) 단위 cosd로 라디안 변환 없이 직관적 | [대안] cos(deg2rad(angles)) | [선택] 4주차 cosd/sind 패턴과 통일
    imageY      = centerY + circleRadius * sind(angles); % [역할] 모든 사진의 Y좌표 한 번에 계산 | [왜] 상동 | [대안] 상동 | [선택] 상동

    for i = 1:imageCount % [역할] 모든 사진을 동일한 thumbSize x thumbSize 크기로 원형 위치에 그리기
        targetBox = CenterRectOnPoint([0, 0, thumbSize, thumbSize], imageX(i), imageY(i)); % [역할] 정사각형 박스를 (imageX(i), imageY(i)) 중심에 배치
        Screen('DrawTexture', window, imageTextures(i), cropBox(i, :), targetBox); % [역할] 4번째 인자(cropBox)로 정중앙 정사각형만 잘라 targetBox에 그림
    end

    DrawFormattedText(window, 'Press SPACE to start (ESC to exit)', 'center', round(screenHeight * 0.93), white); % [역할] 하단 안내 문구 그리기 | [왜] 원형 사진과 안 겹치게 하단 배치
    Screen('Flip', window); % [역할] 백버퍼에 그린 원형 목록+안내문을 실제 모니터에 동시 출력 | [왜] 다 그린 뒤 한 번만 Flip해야 깜빡임 없음 | [대안] 루프 안 Flip | [선택] 동시 제시 필수

    waitForSpace(spaceKey, escKey); % [역할] 파일 맨 아래 로컬 함수 호출 | [왜] Part 3과 Part 4의 중복 키 대기 코드를 1줄로 줄임 | [대안] 인라인 while 루프 | [선택] 가독성·유지보수 향상

    %% [Part 4] 메인 실험 루프: 랜덤 순서로 1장씩 제시 & 반응시간 기록
    singleSize = round(min(screenWidth, screenHeight) * 0.60); % [역할] 단독 제시 시 모든 사진이 똑같이 쓸 정사각형 크기(화면 짧은 변의 60%)
    singleBox  = CenterRectOnPoint([0, 0, singleSize, singleSize], centerX, centerY); % [역할] 정중앙 고정 박스 (매 시행 동일한 위치·크기)

    for trial = 1:imageCount
        KbReleaseWait;                       % [역할] 시행 시작 전 키 잔여 입력 방지 | [왜] 이전 시행 키가 남아있으면 RT가 0초대로 기록됨 | [대안] 생략 | [선택] 데이터 오염 방지
        currentImageIdx = randomOrder(trial); % [역할] 이번 시행에 보여줄 사진 번호 꺼내기 | [왜] 사전 섞인 순서표 사용 | [대안] 즉석 randi | [선택] 중복 없는 랜덤 보장

        Screen('FillRect', window, gray);
        Screen('DrawLines', window, fixationCross, 3, white, [centerX, centerY]); % [역할] 중앙 응시점(+) 그리기 | [왜] 다음 사진 전 시선 고정 | [대안] 응시점 생략 | [선택] 인지실험 표준 절차
        fixStartTime = Screen('Flip', window); % [역할] 응시점 출력 시각 기록 | [왜] 정확히 0.5초 뒤 사진을 띄우기 위한 기준 시각 | [대안] GetSecs | [선택] Flip 반환값이 실제 화면 출력 시각으로 가장 정확

        Screen('FillRect', window, gray);
        Screen('DrawTexture', window, imageTextures(currentImageIdx), cropBox(currentImageIdx, :), singleBox); % [역할] 정중앙 정사각형(cropBox)만 잘라 singleBox에 그림
        DrawFormattedText(window, sprintf('%d / %d - Press SPACE for next (ESC to exit)', trial, imageCount), ...
            'center', round(screenHeight * 0.90), white);
        imageStartTime = Screen('Flip', window, fixStartTime + 0.5 - 0.5 * frameTime); % [역할] 0.5초 후 사진 출력 예약 Flip | [왜] -0.5*frameTime으로 다음 수직동기화 타이밍에 정확히 맞춤 | [대안] WaitSecs(0.5) 후 Flip | [선택] 프레임 밀림 최소화 표준 기법

        keyPressTime = waitForSpace(spaceKey, escKey); % [역할] 키가 눌린 시각 반환 | [왜] Part 3과 동일한 대기 로직 재사용
        reactionTime = keyPressTime - imageStartTime;  % [역할] 반응시간 = 키 눌린 시각 - 실제 사진 출력 시각

        % [역할] 이번 시행 결과를 구조체(영문 필드명)로 기록 | [왜] MATLAB 구조체 필드명은 영문/숫자/_만 허용되므로 영문으로 기록하고 CSV 저장 시 한글 열 이름으로 바꿈
        trialResults(trial).subjectID    = string(subjectID);
        trialResults(trial).randSeed     = seedInfo.Seed;
        trialResults(trial).trialNum     = trial;
        trialResults(trial).imageNum     = currentImageIdx;
        trialResults(trial).imageName    = string(imageNames{currentImageIdx});
        trialResults(trial).reactionTime = reactionTime;
    end

    %% [Part 5] 종료 안내 화면 & 정상 결과 저장 & 자원 해제
    Screen('FillRect', window, gray);
    DrawFormattedText(window, 'Experiment Finished! Thank you.', 'center', 'center', white);
    Screen('Flip', window);
    WaitSecs(1.5); % [역할] 종료 안내 1.5초 유지 | [왜] 종료 화면은 반응시간 측정과 무관하므로 WaitSecs가 가장 단순

    saveCsv(trialResults, saveFolder, subjectID, ''); % [역할] 정상 완료 CSV 저장 (로컬 함수 호출)

    RestrictKeysForKbCheck([]); % [역할] 키 제한 해제
    fclose('all');              % [역할] 열린 파일 핸들 모두 닫기
    sca;                        % [역할] PTB 화면 및 텍스처 메모리 해제
    ShowCursor;                 % [역할] 숨긴 마우스 커서 복구

catch errInfo
    % [역할] 에러/ESC 중단 시 화면·커서·키 잠금을 먼저 복구 | [왜] 화면이 멈춘 채 에러가 나면 조작 불능 방지
    RestrictKeysForKbCheck([]);
    fclose('all');
    sca;
    ShowCursor;

    % [쉬운 이해] 중간에 ESC를 누르면 위쪽 정상 저장 코드를 못 거치고 여기로 바로 점프하므로,
    %             그때까지 모은 데이터(trialResults)가 날아가지 않게 '_aborted.csv'로 한 번 더 건져냅니다.
    if exist('trialResults', 'var')
        saveCsv(trialResults, saveFolder, subjectID, '_aborted');
    end

    rethrow(errInfo); % [역할] 실제 에러 원인을 MATLAB 명령 창에 그대로 출력
end

%% [로컬 함수] 스크립트 맨 아래에 두면 별도 .m 파일 없이 본문에서 바로 호출 가능 (MATLAB R2016b+)
function pressTime = waitForSpace(spaceKey, escKey)
    RestrictKeysForKbCheck([spaceKey, escKey]); % [역할] 스페이스와 ESC만 감지하도록 키 제한
    while true
        [~, pressTime, keyCode] = KbCheck;
        if keyCode(escKey)
            error('사용자에 의해 중단되었습니다.'); % [왜] catch 블록으로 점프해 안전 종료 및 부분 데이터 저장
        end
        if keyCode(spaceKey)
            KbReleaseWait; % [왜] 누른 손이 떼어질 때까지 기다려 다음 시행으로 키가 새는 것 방지
            break;
        end
    end
    RestrictKeysForKbCheck([]);
end

function saveCsv(trialResults, saveFolder, subjectID, suffix)
    if isempty(trialResults) % [역할] 기록이 0건이면 빈 파일 생성 방지
        return;
    end
    resultTable = struct2table(trialResults, 'AsArray', true); % [왜] 'AsArray', true는 1행만 있어도 안전하게 표로 변환
    resultTable.Properties.VariableNames = {'피험자ID', '난수시드', '시행번호', '사진번호', '사진파일명', '반응시간_초'}; % [왜] CSV 열 이름을 보기 쉬운 한글로 변경
    timeText    = string(datetime('now', 'Format', 'yyyyMMdd_HHmmss')); % [왜] 실행 시각을 파일명에 넣어 덮어쓰기 방지
    csvFilePath = fullfile(saveFolder, sprintf('%s_result_%s%s.csv', subjectID, timeText, suffix));
    writetable(resultTable, csvFilePath, 'Encoding', 'UTF-8'); % [왜] 한글 열 이름이 깨지지 않도록 UTF-8 지정
    % [역할] 엑셀이 UTF-8 한글을 바로 인식하도록 파일 맨 앞에 BOM 3바이트(EF BB BF) 추가
    % [왜] MATLAB writetable은 BOM 없는 UTF-8을 저장해 한국어 엑셀에서 글자가 깨질 수 있음
    fid = fopen(csvFilePath, 'r');
    rawBytes = fread(fid, '*uint8');
    fclose(fid);
    fid = fopen(csvFilePath, 'w');
    fwrite(fid, [239, 187, 191], 'uint8');
    fwrite(fid, rawBytes, 'uint8');
    fclose(fid);
end
