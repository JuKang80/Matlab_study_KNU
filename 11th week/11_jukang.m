clear; 
clc; 
close all; 
sca;

rng('shuffle');
seedInfo = rng; 

% OS별 환경 설정 (Intel Mac 개발용 / Windows 제출·실행용)
if ismac && strcmp(computer('arch'), 'maci64')
    % Intel Mac 전용 PTB 호환 설정 (창 모드 기본)
    Screen('Preference', 'SkipSyncTests', 2);
    Screen('Preference', 'TextRenderer', 0);
    Screen('Preference', 'VisualDebugLevel', 1);
    Screen('Preference', 'ConserveVRAM', 64);
    openWindowRect = [0, 0, 1280, 800]; % 전체 화면 테스트 시 []로 변경
    % 추가 Intel Mac 전용 설정은 여기에 작성
elseif ispc
    % Windows 전용 설정 (제출/실행 환경, 전체 화면 기본)
    Screen('Preference', 'SkipSyncTests', 1);
    openWindowRect = [];
    % 추가 Windows 전용 설정은 여기에 작성
else
    % 기타 OS(Apple Silicon Mac, Linux 등) 안전 폴백 설정
    Screen('Preference', 'SkipSyncTests', 1);
    openWindowRect = [];
end

PsychDefaultSetup(1); 

try 
    % 화면, 색 설정
    screens      = Screen('Screens');       
    screenNumber = max(screens);             
    white        = WhiteIndex(screenNumber); 
    black        = BlackIndex(screenNumber); 
    gray         = white / 2;   

    [window, windowRect] = Screen('OpenWindow', screenNumber, gray, openWindowRect); 

    screenHeight = windowRect(4); % 화면 세로 
    screenWidth = windowRect(3); % 화면 가로
    [centerX, centerY] = RectCenter(windowRect);
    centerX = round(centerX); % 정수 계산이 깔끔해 보여서 round를 통해 정수로 반올림했다. 
    centerY = round(centerY); % 정수로 반올림 

    % Masking 자극에 대한 값 설정 

    simulusSize = 400; % 마스킹 원의 지름 길이 
    cellSize = 9; % 개별 흑백 사각형 한 칸의 가로 길이
    radius = simulusSize / 2; % 마스킹 원 반지름 
    blackProbability = 0.5; 
    




    % 마지막 종료 부분에 대한 처리 
    ShowCursor; 
    sca;
    fprintf('Masking 자극 저장 완료'); % 굳이 어디에 저장했고 시드가 뭔지 언급하지 않아도 될것 같다. 
catch info
    Priority(0); % 이건 왜 존재하는거지? 
    RestrictKeysForKbCheck([]);
    ShowCursor;
    sca;
    rethrow(info);
end
