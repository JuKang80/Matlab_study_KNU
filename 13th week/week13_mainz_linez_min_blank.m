% 13주차 최소 구현 연습본 (빈칸 채우기) - 원본: week13_mainz_linez_min.m
% 규칙: __ 는 변수명, ___ 는 값·수식·함수 인자 (참고: boilerplate/Boilerplate_IntelMac.m)

clear; clc; close all; sca;

% OS별 최소 환경 설정 (Intel Mac 창 모드 / Windows 전체 화면)
if ismac
    Screen('Preference', 'SkipSyncTests', 2);
    Screen('Preference', 'TextRenderer', 0);
    Screen('Preference', 'VisualDebugLevel', 1);
    Screen('Preference', 'ConserveVRAM', 64);
    openWindowRect = [0, 0, 1280, 800];
else
    Screen('Preference', 'SkipSyncTests', 1);
    openWindowRect = [];
end
PsychDefaultSetup(1);

try
    %% 1. 화면 및 키보드 설정
    __ = ___;                       % [화면 번호] Screen('Screens') 목록 중 최대 번호
    __ = ___;                       % [흰색 밝기] 해당 화면의 최대 밝기 인덱스 (WhiteIndex)
    __ = ___;                       % [검은색 밝기] 해당 화면의 최소 밝기 인덱스 (BlackIndex)
    __ = ___;                       % [배경 회색] 흰색의 절반 밝기
    [__, __] = Screen('OpenWindow', ___, ___, openWindowRect); % [창 핸들, 창 영역] 배경색으로 창 열기
    Screen('BlendFunction', ___, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA'); % [알파 블렌딩] 선·원 부드럽게 표시
    HideCursor;

    [__, __] = ___(___);            % [화면 중심 x, y(px)] 창 영역 중심 좌표 함수 (RectCenter)
    __ = KbName(___);               % [종료 키 코드] ESC 키 이름 문자열
    KbReleaseWait;
    RestrictKeysForKbCheck(___);    % [허용 키 제한] 종료 키만 감지하도록 등록

    %% 2. 자극 파라미터 설정 (세로 사인파 6개 + 빨간 공 6개 + 검은 X 3개)
    __ = ___;                       % [짧은 반변(px)] 화면 중심 x, y 중 작은 값 (min)
    __ = ___;                       % [무대 반폭(px)] 짧은 반변의 약 80% 비율
    __ = ___;                       % [사인파 1주기(px)] 짧은 반변 비례로 잡는 한 주기 길이 (round 활용)
    __ = ___;                       % [사인파 진폭(px)] 곡선이 기준선에서 좌우로 흔들리는 폭
    __ = ___;                       % [흰 선 굵기(px)] DrawLines 선 두께
    __ = ___;                       % [빨간 공 반지름(px)] FillOval 원의 반지름
    __ = ___;                       % [공 왕복 각속도(rad/s)] 사인파 왕복 속도 (1이면 약 6.3초/왕복)
    __ = [___, ___, ___];           % [빨간 공 색] RGB 0~255 (순수 빨강)
    __ = ___ + [___] * ___;         % [세로 기준선 6개 x(px)] 화면 중심 기준 좌우 대칭 비율 6개 * 무대 반폭
    __ = ___ : ___ : ___;           % [세로 오프셋 벡터(px)] -무대 반폭 ~ +무대 반폭, 일정 간격(px) 샘플링
    __ = ___;                       % [사인파 가로 변위(px)] 세로 오프셋에 주기·진폭을 반영한 사인파 값
    __ = ___;                       % [선의 화면 y 좌표(px)] 화면 세로 중심 기준 세로 좌표
    __ = [___, ___, ___];           % [검은 X 3개 y 좌표(px)] 위 끝·중앙·아래 끝
    __ = ___;                       % [검은 X 반폭(px)] 대각선 길이가 공 반지름의 절반이 되도록 sqrt(2) 보정
    __ = ___;                       % [시작 시각(초)] PTB 시간 함수(GetSecs)로 기준 시각 저장

    %% 3. 애니메이션 루프 (ESC로 종료)
    while true
        __ = ___;                   % [경과 시간 t(초)] 현재 GetSecs - 시작 시각
        __ = ___;                   % [공 중심 y(px)] 화면 세로 중심 기준 무대 반폭으로 sin 왕복
        Screen('FillRect', ___, ___); % [배경 채우기] 창 전체를 중간 회색으로 초기화

        % 흰 사인파 선 6개와 직선 왕복 빨간 공 6개
        for k = 1:numel(___)        % [기준선 6개 반복]
            __ = [___; ___];        % [곡선 점 좌표 2xN(px)] 1행: k번째 기준선 x + 가로 변위, 2행: 화면 y
            __ = zeros(2, ___);     % [선분 행렬 사전 할당] 점 N개 -> (N-1)개 선분, 열 수 2*(N-1)
            __(:, ___) = __(:, ___); % [선분 시작점] 홀수 열에 1~(끝-1)번째 점 복사
            __(:, ___) = __(:, ___); % [선분 끝점] 짝수 열에 2~마지막 점 복사
            Screen('DrawLines', ___, ___, ___, ___); % [흰 사인파 선] 선분 행렬, 선 굵기, 흰색
            __ = [___, ___, ___, ___]; % [공 외접 사각형(px)] k번째 기준선 x, 공 y 중심 기준 반지름 확장 [L, T, R, B]
            Screen('FillOval', ___, ___, ___); % [빨간 공 그리기] 공 색, 외접 사각형
        end

        % 중앙 세로축 검은 X 응시점 3개
        for k = 1:numel(___)        % [X 응시점 3개 반복]
            __ = [___, ___, ___, ___; ...
                  ___, ___, ___, ___]; % [X 두 대각선 2x4(px)] 중앙 x, k번째 y 기준 반폭만큼 교차
            Screen('DrawLines', ___, ___, ___, ___); % [검은 X 그리기] 얇은 선 굵기(px), 검은색
        end
        Screen('Flip', ___);        % [화면 갱신] 백버퍼를 모니터에 표시

        [~, ~, __] = KbCheck;       % [키 상태 배열] 현재 눌린 키 감지
        if ___                      % [ESC 입력 확인] 종료 키가 눌렸는지 검사
            break;
        end
    end

    %% 4. 정상 종료
    RestrictKeysForKbCheck([]); ShowCursor; sca;
catch info
    RestrictKeysForKbCheck([]); ShowCursor; sca;
    rethrow(info);
end
