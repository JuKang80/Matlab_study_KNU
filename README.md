# Matlab_study_KNU

KNU MATLAB · Psychtoolbox-3(PTB-3) 인지실험 스터디 과제와 실습 코드를 정리한 저장소입니다.
정답 코드를 모으는 곳이 아니라, 주차별 자극 제시·반응 측정·데이터 저장 실험 코드를 직접 구현하고 기록합니다.
AI 협업 및 힌트 규칙은 [AGENTS.md](AGENTS.md)를 먼저 확인하세요.

## 폴더 구조

| 경로 | 내용 |
|---|---|
| `1st week/` ~ `10th week/` | 1~10주차 수업 자료 및 실습 `.m` 파일 |
| `11th week/` ~ `14th week/` | 11~14주차 과제 코드, OS별 뼈대, 자가 구현 가이드(`.md`) |
| [boilerplate/](boilerplate/) | OS별 PTB-3 기본 템플릿 3종(CrossOS·Windows·IntelMac)과 [데이터 저장 가이드](boilerplate/DataSaving_Guide.m) |
| [demo/](demo/) | 참고용 로컬 데모 4종(색 변별, 색상표, Flanker) |
| [AGENTS.md](AGENTS.md) | 스터디 레포 전용 AI 규칙 및 참고 출발점 |

## 로컬 실행 방법

1. MATLAB과 [Psychtoolbox-3](http://psychtoolbox.org/)를 설치합니다.
2. MATLAB에서 이 저장소 루트 폴더를 현재 작업 디렉터리로 엽니다.
3. OS 공통 기본 뼈대인 [Boilerplate_CrossOS.m](boilerplate/Boilerplate_CrossOS.m) 또는 실행할 주차 폴더의 `.m` 파일을 열어 실행합니다.
4. macOS에서는 키보드 입력을 받기 위해 최초 1회 **시스템 설정 > 개인정보 보호 및 보안 > 손쉬운 사용 / 입력 모니터링**에 MATLAB을 허용해야 합니다.

## 환경 및 주의사항

- **밝기 스케일 차이**: 수업 과제와 `boilerplate/`는 `PsychDefaultSetup(1)`(0~255 밝기) 기준이며, `demo/` 4개 파일은 `PsychDefaultSetup(2)`(0~1 밝기)를 사용합니다.
- **OS별 PTB-3 설정**: Windows와 Intel Mac은 화면 동기화 및 창 모드 설정이 다릅니다. OS별 기본 설정은 [boilerplate/](boilerplate/)의 템플릿을 참고하세요.
- **비공개 로컬 파일 제외**: 원논문·수업 PDF, 로컬 자극 이미지, 실제 참가자 데이터(`.csv`, `.mat`)는 [.gitignore](.gitignore)로 커밋에서 제외됩니다.

## 참고 자료 및 라이선스

- Psychtoolbox-3 공식 문서: <http://psychtoolbox.org/> (확인일: 2027-01-01)
- 전체 레포 공통 문서 정책(SSOT): <https://github.com/JuKang80/wiki/blob/main/AGENTS.md> (기준일: 2027-01-01)
- 라이선스: 별도 `LICENSE` 파일이 없는 개인 학습·과제 기록용 저장소입니다.
