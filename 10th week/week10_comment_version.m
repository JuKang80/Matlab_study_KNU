% 1. 본인이 원하는 사진 5장을 준비해주세요.

% 2. 첫 화면에 사진 목록 5장을 보여주세요.

% 3. 키보드를 누르면 1장씩 랜덤한 순서로 보여주세요.

% 기본세팅 
clear;
clc;
close all;
sca; 

subjectID = 'S01'; 
isDebugMode = true;

if isDebugMode
    Screen('Preference', 'SkipSyncTests', 1);
else
    Screen('Preference', 'SkipSyncTests', 0);
end

PsychDefaultSetup(1); % 색을 0~1로 정규화하는걸 사용 안해서 1로 세팅함

try 

    % 모니터 번호 및 색상값 정의 
    Screens = Screen('Screens');
    screenNumber = max(screens);
    White = WhiteIndex(screenNumber);
    black = BlackIndex(screenNumber);
    gray = white / 2; 

    % 실험 화면 창 열기
    [window, windowRect] = Screen('OpenWindow', screenNumber, gray);

    Screen('BlendFunction', window, 'GL-SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA'); % 알파블렌딩
    Screen('TextSize', window, 24); % 폰트 크기 
    HideCursor; % 마우스 숨기기 

    % 실험 정밀도 위해 프로세스 우선순위 상향 
    % 이거 안넣어도 되는거 아닌가 싶지만 암튼 이해가 안간다. 
    % 굳이 이거나 demo에 없는 것이면 주석처리하여 보일러플레이트에 넣어서 이런 옵션도 선택 가능하다 정도로만 넣자. 

    % 화면 해상도, 중앙 좌표 및 모니터 1프레임 시간(ifi) 저장 
    screenWidth = windowRect(3);
    screenHeight = windowRect(4); 
    [centerX, centerY] = RectCenter(windowRect); 
    ifi = Screen('GetFlipInterval', window); % 1프레임 갱신 간격

    % 실험 설정, 사진 사전 로딩, 키보드 및 결과 기록 변수 정의 
    % 파일 경로 이해못함 
    % 사진 사전 로딩도 이해못함 

    % 내가 이해한건 키 정의라 그냥 이거부터 넣음
    spaceKey = KbName('space');
    escKey = KbName('ESCAPE');

    % 중앙 음시점 좌표 미리 정의 
    fixCoords = [-15, 15, 0, 0; 0, 0, -15, 15]; 

    % 패턴 2 이해못함. 
    % 그래서 코드 안넣음 

    % 혹시 모를 실험 시작 전 눌려 있던 키 입력 방지 
    KbReleaseWait; 

    % 사진 목록 전체 제시 및 키 입력 대기 
    Screen('FillRect', window, gray);
    % 이 부분 이해못함. 그래서 안넣음. 
    % 일단 이정도까지만 구현. 나머지 디테일한거말고 큰 틀에서 데이터 저장, 결과 저장, 종료 안내 화면 등부터 나를 이해하면서 구현하게 가이드 해주고(주석달아서)
    % 그 이후 세부 구현 들어갈수 있게 하자
catch info 
    RestrictKeysForKbCheck([]);
    fclose('all');
    sca;
    ShowCursor; 

    % ESC 중단 또는 에러 발생 시 기록된 결과 저장 
    % 이 코드는 이해 못해서 넣지 않음. 이해하면서 넣을 예정

    rethrow(info);
end
