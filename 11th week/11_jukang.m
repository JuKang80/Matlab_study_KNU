clear; 
clc; 
close all; 
sca;

rng('shuffle');
seedInfo = rng; 

screen('preference', 'SkipSyncTests', 1); 

PsychDefaultSetup(1); 

try 
    % 화면, 색 설정
    screens      = Screen('Screens');       
    screenNumber = max(screens);             
    white        = WhiteIndex(screenNumber); 
    black        = BlackIndex(screenNumber); 
    gray         = white / 2;   

    [window, windowRect] = Screen('OpenWindow', screenNumber, gray); 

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
