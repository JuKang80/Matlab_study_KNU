%% =========================================================================
% [12주차 과제 — 주석 전용 수도코드 힌트 (스스로 생각하며 구현하기)]
%
% [과제 요구사항] (마감: 2026-12-15 화)
%   1. 기울어진 사각형 사인파 격자: 약 20도 기울어진 정사각형 사인파 격자 구현
%   2. 기울어진 원형 사인파 격자: 약 20도 기울어진 원형 사인파 격자(하드 엣지 원형) 구현
%
% [이 파일의 목적]
%   - 실행 가능한 MATLAB 코드는 한 줄도 넣지 않은 순수 주석(%) 설계도입니다.
%   - 각 단계의 [핵심 흐름]을 읽고, [참고 위치]의 본인 기존 코드·공식 데모를 보며
%     week12_windows.m / week12_intelmac.m / week12_crossos.m 또는 빈 파일(week_12_jukang.m)에
%     직접 코드를 작성해 보세요.
% =========================================================================

%% [Step 1] 환경 초기화, 창 열기, 기본 색상·좌표·키 준비
% [핵심 흐름]
%   1. 이전 작업공간 변수, 명령 창, figure 창, 열린 PTB 창을 모두 초기화한다.
%   2. OS에 맞는 PTB 환경 설정(Intel Mac: 4종 호환 세팅 + 창 모드 / Windows: 전체 화면)을 적용한다.
%   3. PsychDefaultSetup(1)으로 키 이름 통일과 0~255 밝기 체계를 유지한다.
%   4. TRY 블록 안에서 다음 기본값을 준비한다.
%      - 연결된 모니터 목록 중 사용할 모니터 선택
%      - 흰색(white), 검정(black), 중간 회색(gray = white / 2) 밝기값 구하기
%      - 회색 배경으로 PTB 창 열기 -> 알파 블렌딩·글자 크기 설정 -> 커서 숨김 -> 우선순위 상향
%      - 창 가로/세로 크기와 화면 정중앙 좌표(centerX, centerY) 구하기
%      - 종료/전환용 키(SPACE, ESC) 번호를 구하고 눌려 있던 잔여 키 입력을 비우기
%
% [참고 위치]
%   - 바로 가져다 쓸 12주차 OS별 스타터:
%       12th week/week12_crossos.m  (L21-69: OS 분기 + 창 열기 + 색상/좌표/키 설정)
%       12th week/week12_windows.m  (L21-54: Windows 전용 기본 설정)
%       12th week/week12_intelmac.m (L21-58: Intel Mac 전용 4종 세팅 + 창 모드)
%   - 원본 보일러플레이트:
%       boilerplate/Boilerplate_CrossOS.m (L13-77, L92-107)
%   - 이전 주차 본인 코드:
%       11th week/jukang_11.m (L1-50, L81-84)

%% [Step 2] 1번 자극: 기울어진 사각형 사인파 격자 만들기
% [핵심 흐름: 파라미터 -> 2D 좌표 -> cos 밝기 -> 텍스처 등록 -> 회전 그리기]
%   1. 자극 파라미터 5개를 정한다.
%      - 정사각형 한 변 길이(예: 300 px)와 반지름(한 변의 절반, 예: 150 px)
%      - 흰줄 1개 + 검은줄 1개(= 1주기)가 차지하는 픽셀 폭(예: 40 px)
%      - 기울기 각도(약 20도; 시계 방향 +20, 반대 방향이면 -20)
%      - 회색 중심에서 흰색/검정으로 변하는 최대 밝기 진폭(white - gray)
%   2. 중심이 (0, 0)이 되도록 -반지름 ~ +반지름 범위의 2차원 좌표 행렬(x, y)을 만든다.
%   3. 코사인(cos) 함수로 사인파 밝기 행렬을 만든다.
%      - x가 1주기 픽셀 폭만큼 움직일 때 각도가 2*pi(한 바퀴) 돌게 계산한다.
%      - cos 결과(-1 ~ +1)에 최대 밝기 진폭을 곱하고 중간 회색을 더해 0~255 밝기로 맞춘다.
%   4. 완성된 사각형 밝기 행렬을 GPU 텍스처로 등록한다 (Screen MakeTexture).
%   5. 자극을 놓을 위치 사각형(CenterRectOnPoint)을 계산한 뒤,
%      Screen DrawTexture의 4번째 인자는 [](전체 사용)로 비우고
%      6번째 인자에 회전 각도(20도)를 넣어 사각형 틀째 기울여 그린다.
%
% [참고 위치]
%   - 공식 PsychDemos (MATLAB 명령창에서 실행):
%       edit DriftDemo2  -> meshgrid + gray + inc*cos(...) + MakeTexture + DrawTexture 회전 인자
%       edit GratingDemo -> white/black/gray/inc를 이용한 가장 단순한 사인파 명암 수식
%       Screen MakeTexture? / Screen DrawTexture? -> 함수 인자 순서 확인
%   - 이전 주차 본인 코드:
%       11th week/jukang_11.m  (L90: meshgrid로 2차원 좌표 행렬 생성)
%       10th week/week10_Jukang.m (L58-59: CenterRectOnPoint + MakeTexture, L84-85/L95/L106: DrawTexture)

%% [Step 3] 2번 자극: 기울어진 원형 사인파 격자 만들기
% [핵심 흐름: 원 바깥만 회색 덮기 1줄 아이디어]
%   1. 1번에서 만든 사각형 사인파 밝기 행렬을 새 변수로 그대로 복사한다.
%   2. 중심 (0, 0)에서 거리 제곱이 반지름 제곱보다 큰 픽셀(원 바깥 영역)을
%      배경색과 똑같은 중간 회색(gray)으로 한 줄에 덮어쓴다.
%      - 제곱근(sqrt)을 쓰지 않고 제곱 비교를 쓰며, 행렬 원소별 제곱(.^)을 사용한다.
%      - 원 바깥이 배경과 같은 회색이므로 회전해도 사각형 모서리가 보이지 않는다.
%   3. 원형 밝기 행렬을 GPU 텍스처로 등록한다 (Screen MakeTexture).
%   4. 1번과 똑같이 위치 사각형을 정하고 DrawTexture의 6번째 인자(20도)로 회전해 그린다.
%   5. (비교 대안 메모) 만약 배경이 단색 회색이 아니거나 두 자극이 겹쳐야 한다면,
%      원 안=불투명(255), 원 밖=투명(0)인 알파 채널을 만들어 밝기 행렬과 2채널로 합친다.
%
% [참고 위치]
%   - 이전 주차 본인 코드 (핵심 원형 거리 제곱 판정):
%       11th week/jukang_11.m (L101: 원 안쪽 판정 식; 12주차는 반대로 원 바깥에 gray 대입)
%   - 이전 주차 본인 코드 (텍스처 등록 및 그리기):
%       10th week/week10_Jukang.m (L58-59, L84-85, L106)
%   - 공식 PsychDemos:
%       edit DriftDemo2         -> 6번째 인자로 텍스처 회전 그리기
%       edit AlphaImageTutorial -> 알파 마스크(투명도) 대안이 필요할 때만 참고

%% [Step 4] 배치 선택(좌우 비교 vs 키 입력 순차) & 안전 종료
% [핵심 흐름: 화면 제시 방식 선택]
%   - 선택 A (한 화면 좌우 비교 — 가장 짧음):
%       화면 중앙에서 왼쪽으로 오프셋을 준 위치에 1번 사각형,
%       오른쪽으로 오프셋을 준 위치에 2번 원형을 각각 DrawTexture로 그린 뒤
%       Screen Flip을 한 번 호출하고 SPACE 또는 ESC 입력을 기다린다.
%   - 선택 B (키 입력 순차 제시 — 정중앙 단독 확인):
%       1번 사각형을 화면 정중앙에 그려 Flip -> SPACE면 다음으로, ESC면 즉시 중단(error) ->
%       2번 원형을 화면 정중앙에 그려 Flip -> SPACE 또는 ESC로 종료한다.
%
% [핵심 흐름: 키 대기 & 안전 종료]
%   1. RestrictKeysForKbCheck로 허용 키(SPACE, ESC)만 받도록 제한한다.
%   2. WHILE 루프 안에서 KbCheck로 눌린 키(keyCode)를 확인하고,
%      키가 눌리면 KbReleaseWait로 키 뗌을 기다린 뒤 루프를 빠져나온다.
%   3. 정상 종료 직전: (선택) Screen Close로 텍스처를 정리하고,
%      키 제한 해제 -> 우선순위 원복(Priority 0) -> 파일 닫기 -> 창 닫기(sca) -> 커서 표시.
%   4. CATCH 오류/중단 블록:
%      정상 종료와 똑같이 키 제한 해제, 우선순위 원복, 파일 닫기, 창 닫기, 커서 표시를
%      먼저 수행한 뒤 rethrow로 오류를 다시 보고한다.
%
% [참고 위치]
%   - 위치 사각형 배치:
%       10th week/week10_Jukang.m (L84-85: 여러 위치 배치, L95: 정중앙 배치)
%   - SPACE / ESC 종료 대기 루프:
%       12th week/week12_crossos.m  (L78-86)
%       12th week/week12_windows.m  (L63-71)
%       12th week/week12_intelmac.m (L67-75)
%       11th week/jukang_11.m       (L165-174: 단일 종료 대기)
%       10th week/week10_Jukang.m   (L148-161: ESC 즉시 중단 + SPACE 다음 진행 순차 패턴)
%   - try / catch 안전 종료 및 자원 해제:
%       12th week/week12_crossos.m        (L88-101)
%       boilerplate/Boilerplate_CrossOS.m (L204-231)
%       11th week/jukang_11.m             (L177-188)
%   - (선택) PNG 사진 저장이 필요해질 때만 참고:
%       11th week/jukang_11.m (L143-152: Flip(..., 1) -> GetImage -> imwrite)

%% [Step 5] 참고 공식 PsychDemos 모음 & 직관적 변수명 힌트
% [공식 PsychDemos 바로 열기 (MATLAB 명령창)]
%   - edit DriftDemo2         : 사인파 격자 행렬 + MakeTexture + DrawTexture 회전의 핵심 모음
%   - edit GratingDemo        : cos 사인파 명암(gray, inc) 수식만 가장 단순하게 확인
%   - edit AlphaImageTutorial : 원 바깥을 완전 투명으로 만드는 알파 마스크 대안 확인 시
%
% [직관적 변수명 힌트 — 일관되게만 맞추면 편한 이름으로 자유롭게 교체 가능]
%   - 정사각형 크기    : stimSize       -> boxSize, gratingSize, patchSize
%   - 반지름(크기/2)   : halfSize       -> radius, halfLen, r
%   - 1주기 폭(px)     : pixelsPerCycle -> cyclePx, stripeWidth, wavePx
%   - 회전 각도(도)    : angle          -> tiltDeg, rotAngle, deg
%   - 밝기 진폭        : inc            -> amp, halfRange, contrastAmp
%   - 2D 좌표 행렬     : x, y           -> gridX/gridY, coordX/coordY, dx/dy
%   - 격자 밝기 행렬   : gratingSquare / gratingCircle -> sqImg / cirImg, squareMat / circleMat
%   - GPU 텍스처 번호  : texSquare / texCircle         -> sqTex / cirTex, squareTex / circleTex
%   - 화면 위치 사각형 : rectSquare / rectCircle       -> sqRect / cirRect, squarePos / circlePos
%
% [참고 위치]
%   - 변수명 표·방법별 장단점 비교·구술 자가 점검:
%       12th week/week12_self_implementation_guide.md (Section 2-1, Section 3, Section 4-2)
