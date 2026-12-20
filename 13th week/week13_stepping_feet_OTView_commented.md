# 13주차 선택 과제 해석본 ① — Stepping feet `OTView.j` (한글 주석 + 퓨어 JS 대응)

- 원본: <https://michaelbach.de/ot/mot-feetLin/capp/OTView.j> (2026-12-20 다시 받아서 원문 그대로 인용, 5,842 bytes)
- 상속: `OTView : MBIllus02` — 공용 프레임워크 `MBIllus02.j`가 `cgc`, `animationTimeStamp_s`, `animationTimeDelta_s`, `contrast2Hi:`, `contrast2Lo:`, `stampCopyright`, `drawRectDone_NextAnimationDelayedByFrames:` 같은 걸 미리 준비해 둔다.
- 읽는 법: 각 절은 ① 원문 코드 → ② 한 줄씩 해설 → ③ "퓨어 JS로 쓰면 이 코드" 순서다. 원문 블록은 한 글자도 안 바꾸고 그대로 옮겼다.

## 0. 30초 Objective-J → 퓨어 JS 문법 치트시트

| Objective-J | 퓨어 JS로 치면 | 읽는 법 |
|---|---|---|
| `@implementation OTView: MBIllus02` | `class OTView extends MBIllus02` | "MBIllus02를 상속한 OTView 클래스 시작". `@end`가 클래스 닫는 `}` |
| `- (void) drawRect: (CGRect) dirtyRect` | `drawRect(dirtyRect)` | `-`는 인스턴스 메서드, `+`는 static 메서드. 반환 타입 `(void)`는 표시일 뿐 |
| `[obj method: arg]` | `obj.method(arg)` | 대괄호 메시지 호출 = 그냥 메서드 호출! `[obj method: a second: b]`는 `obj.method(a, b)` |
| `[self setFoo: val]` | `this.foo = val` | setter 호출. `@accessors`가 붙은 필드면 자동으로 생긴다 |
| `[self foo]` | `this.foo` | getter 호출 |
| `CGContextFillRect(cgc, CGRectMake(x, y, w, h))` | `ctx.fillRect(x, y, w, h)` | 사각형 채우기. C 함수처럼 생겼지만 그냥 캔버스 2D API |
| `CPColor` | CSS/RGB 색상 객체 (`0~1` 정규화 범위) | `[CPColor colorWithRed: r green: g blue: b alpha: a]` → `rgba(r*255, g*255, b*255, a)` |
| `BOOL` / `YES` / `NO` | `boolean` / `true` / `false` | 참·거짓 |
| `float foo @accessors;` | `foo;` (일반 필드) | `@accessors`가 getter `foo`와 setter `setFoo:`를 만들어 준다 |
| `- (id) initWithFrame: (CGRect) theFrame` | `constructor(theFrame)` | 생성자. `id`는 "아무 객체" 반환 타입 |
| `self` / `super` | `this` / `super` | 똑같다 |
| `@import <MBIllus02.j>` | `import { MBIllus02 } from './MBIllus02.js'` | 부모 클래스가 있는 파일 불러오기 |
| `@end` | `}` | 클래스 정의 끝 |
| `CGContextBeginPath` / `MoveToPoint` / `AddLineToPoint` / `ClosePath` / `FillPath` | `ctx.beginPath()` / `moveTo()` / `lineTo()` / `closePath()` / `fill()` | 경로 그리기 5형제, 이름만 다르고 똑같다 |
| `[color set]` | `ctx.fillStyle = color` | 이 색을 현재 채우기 색으로 지정 |
| `const` / `let` / `for` / `while` / `switch` / `===` | 똑같음 | Objective-J는 JS에 문법을 얹은 거라 제어문은 그대로 쓴다 |
| `animationTimeStamp_s` / `animationTimeDelta_s` | `this.animationTimeStamp_s` / `this.animationTimeDelta_s` | 부모 `MBIllus02`가 매 프레임 넣어 주는 현재 시각(초)과 직전 프레임과의 차(초) |

### 0-1. 아래 퓨어 JS 코드의 공통 약속

원문과 최대한 1:1로 맞추려고 이름은 거의 그대로 두고 `this.`만 붙였다.

- `cgc` → `ctx` (Canvas 2D 컨텍스트)
- `self` → `this`
- 부모가 주는 값도 `this.animationTimeStamp_s`, `this.animationTimeDelta_s`, `this.xm`, `this.ym`처럼 그대로 쓴다.
- 색만 예외: `CPColor` 대신 CSS 색 문자열을 쓴다.
- 좌표계: 캔버스와 똑같이 왼쪽 위가 `(0, 0)`, y는 아래로 갈수록 커진다.

```js
const rgba = (r, g, b, a = 1) =>
  `rgba(${Math.round(r * 255)}, ${Math.round(g * 255)}, ${Math.round(b * 255)}, ${a})`;
```

---

## 1. 파일 맨 위: History · import · 클래스 선언과 필드

```
/*	History
	=======

 2026-05-17 add ©
 2026-04-29 add autoShapeSwitch
 2026-04-27 add wiggling
 2026-04-17 attempt at wiggling
 2026-02-07 var→const/let
 2022-06-16 new framworks reference, no compiling
 2021-07-27 new Frameworks import
 2021-01-14 switched ot drawRectDone_NextAnimationDelayedByFrames, added option for hiding controls (for Technorama)
 2017-06-06 updated GUI, slight shifts
 2014-01-02 updated
 2012-03-17 started
*/


@import <MBIllus02.j>


@implementation OTView: MBIllus02 {
    float lightnessFootDark @accessors;
    float lightnessFootLight @accessors;
    BOOL move @accessors;
    BOOL contrastHi @accessors;
    BOOL autoShapeSwitch @accessors;
    int barsPerFoot @accessors;
    int speed @accessors;
    int selector @accessors;
    int selectorShape @accessors;
	float contentWidth,contentHeight;
	float feetPos,feetHeight, feetWidth;
	int polarity;
	float contrastHiValue, autoShapeSwitchTime;
	CPColor colorFootDark, colorFootLight;
}
```

**한 줄씩 해설**

- `/* History ... */` — 2012-03-17 started부터 2026-05-17 add ©까지 "이 파일이 언제 어떻게 바뀌었는지" 적어 둔 변경 기록 주석. 코드 동작과는 상관없다.
- `@import <MBIllus02.j>` — 부모 클래스 `MBIllus02`가 들어 있는 파일을 불러온다. 부모가 `cgc`, `animationTimeStamp_s`, `xm`, `ym` 같은 걸 물려준다.
- `@implementation OTView: MBIllus02 {` — "MBIllus02를 상속한 OTView 클래스" 시작. 중괄호 안은 인스턴스 필드 목록이다.
- `float lightnessFootDark @accessors;` — 어두운 발의 명도(0~100). `@accessors` 덕분에 `setLightnessFootDark:` 세터와 `lightnessFootDark` 게터가 자동으로 생긴다.
- `float lightnessFootLight @accessors;` — 밝은 발의 명도(0~100).
- `BOOL move @accessors;` — 발을 움직일지 여부.
- `BOOL contrastHi @accessors;` — 격자 "고대비" 토글.
- `BOOL autoShapeSwitch @accessors;` — 5초마다 Step ↔ Wiggle 자동 전환할지.
- `int barsPerFoot @accessors;` — 발 하나당 격자 막대 개수.
- `int speed @accessors;` — 이동 속도 계수(실제 속도는 `speed * 10` px/s).
- `int selector @accessors;` — 색 조합 선택(0 파랑–노랑, 1 빨강–초록, 2 흑백).
- `int selectorShape @accessors;` — 모양 선택(0 직사각형 Step, 1 평행사변형 Wiggle).
- `float contentWidth,contentHeight;` — 뷰의 가로·세로 크기. 생성자에서 한 번 저장해 두고 쭉 쓴다.
- `float feetPos,feetHeight, feetWidth;` — 발 왼쪽 x 좌표, 발 높이(24), 발 폭(모양에 따라 60 또는 30).
- `int polarity;` — 이동 방향(`+1` 오른쪽, `-1` 왼쪽).
- `float contrastHiValue, autoShapeSwitchTime;` — 고대비일 때 쓸 격자 대비값, 마지막으로 모양을 자동 전환한 시각.
- `CPColor colorFootDark, colorFootLight;` — 두 발의 색. `drawRect:`에서 매 프레임 계산한다.

**퓨어 JS로 쓰면 이 코드**

```js
import { MBIllus02 } from './MBIllus02.js';

class OTView extends MBIllus02 {
  // @accessors 필드 → 그냥 일반 필드. this.foo로 읽고 쓰면 된다
  lightnessFootDark = 0;
  lightnessFootLight = 0;
  move = true;
  contrastHi = true;
  autoShapeSwitch = true;
  barsPerFoot = 8;
  speed = 2;
  selector = 0;
  selectorShape = 0;

  // @accessors 없는 내부용 필드 (값은 reset()과 drawRect()에서 채워진다)
  contentWidth = 0;
  contentHeight = 0;
  feetPos = 0;
  feetHeight = 24;
  feetWidth = 30;
  polarity = 1;
  contrastHiValue = 0.9;
  autoShapeSwitchTime = 0;
  colorFootDark = null;
  colorFootLight = null;
}
```

---

## 2. `initWithFrame:` — 생성자

```
- (id) initWithFrame: (CGRect) theFrame {	//console.info("OTView>initWithFrame");
    self = [super initWithFrame: theFrame];
    if (self) {
     	contentWidth = CGRectGetWidth(theFrame);  contentHeight = CGRectGetHeight(theFrame);
		[self reset];
	}
    return self;
}
```

**한 줄씩 해설**

- `- (id) initWithFrame: (CGRect) theFrame {` — 생성자. 뷰의 위치와 크기가 담긴 사각형 `theFrame`을 받는다.
- `self = [super initWithFrame: theFrame];` — 부모 `MBIllus02`의 생성자를 먼저 실행한다. 부모가 `viewWidth`, `xm`, `ym`, `running` 같은 걸 세팅한다.
- `if (self) {` — 초기화가 성공했으면(객체가 있으면) 아래를 실행.
- `contentWidth = CGRectGetWidth(theFrame); contentHeight = CGRectGetHeight(theFrame);` — 사각형에서 폭과 높이만 꺼내 `contentWidth`, `contentHeight`에 저장.
- `[self reset];` — 모든 상태를 기본값으로 맞추는 `reset` 호출.
- `}` — if 블록 끝.
- `return self;` — 초기화된 객체를 돌려준다.
- `}` — 메서드 끝.

**퓨어 JS로 쓰면 이 코드**

```js
constructor(theFrame) {
  super(theFrame); // 부모 MBIllus02 생성자 실행
  this.contentWidth = theFrame.w;  // CGRectGetWidth(theFrame)
  this.contentHeight = theFrame.h; // CGRectGetHeight(theFrame)
  this.reset();
  // JS 생성자는 return this;를 따로 쓰지 않는다
}
```

---

## 3. `reset` — 기본값 세팅

```
- (void) reset { //console.info("OTView>reset");
	feetPos = 0;  feetWidth = 2 * 3 * 5;  feetHeight = 24;	polarity = 1;
	[self setContrastHi: YES];
    [self setAutoShapeSwitch: YES];
    [self setSelector: 0];
    [self setSelectorShape: 0];
    [self selectorDidChange];
    [self selectorShapeDidChange];
	[self setMove: YES];
	[self setRunning: YES];
    autoShapeSwitchTime = animationTimeStamp_s;
}
```

**한 줄씩 해설**

- `- (void) reset {` — 초기값 세팅. 화면의 Reset 버튼도 이 메서드를 부른다.
- `feetPos = 0; feetWidth = 2 * 3 * 5; feetHeight = 24; polarity = 1;` — 발은 x=0에서 시작, 처음 폭은 `2*3*5 = 30`, 높이 24, 방향은 오른쪽(`+1`).
- `[self setContrastHi: YES];` — 격자 고대비 켬.
- `[self setAutoShapeSwitch: YES];` — 5초마다 자동 모양 전환 켬.
- `[self setSelector: 0];` — 색 조합 0(파랑–노랑).
- `[self setSelectorShape: 0];` — 모양 0(Step 직사각형).
- `[self selectorDidChange];` — 색 조합이 바뀌었을 때 할 일(명도·대비값 설정)을 실행.
- `[self selectorShapeDidChange];` — 모양이 바뀌었을 때 할 일(폭·막대 수·속도 설정)을 실행.
- `[self setMove: YES];` — 이동 켬.
- `[self setRunning: YES];` — 애니메이션 루프 켬. `running`은 부모 `MBIllus02`의 필드다.
- `autoShapeSwitchTime = animationTimeStamp_s;` — 지금 시각을 "마지막 자동 전환 시각"에 저장. 여기서부터 5초 뒤 첫 전환.
- `}` — 메서드 끝.

**퓨어 JS로 쓰면 이 코드**

```js
reset() {
  this.feetPos = 0;
  this.feetWidth = 2 * 3 * 5; // 30
  this.feetHeight = 24;
  this.polarity = 1;

  this.contrastHi = true;
  this.autoShapeSwitch = true;
  this.selector = 0;
  this.selectorShape = 0;
  this.selectorDidChange();
  this.selectorShapeDidChange();
  this.move = true;
  this.running = true;
  this.autoShapeSwitchTime = this.animationTimeStamp_s;
}
```

---

## 4. `selectorShapeDidChange` — Step ↔ Wiggle 설정

```
- (void) selectorShapeDidChange { //console.info("otView>selectorShapeDidChange");
    switch (selectorShape) {
        default: //rect
            feetWidth = 2 * 3 * 5 * 2;
            [self setBarsPerFoot: 8];
            [self setSpeed: 2];
            break;
        case 1: //wiggle
            feetWidth = 2 * 3 * 5;
            [self setBarsPerFoot: 4];
            [self setSpeed: 1.5];
            break;
    }
}
```

**한 줄씩 해설**

- `- (void) selectorShapeDidChange {` — 모양(`selectorShape`)이 바뀔 때 폭·막대 수·속도를 다시 맞춘다.
- `switch (selectorShape) {` — 모양 번호로 분기.
- `default: //rect` — 0(기본값) = Step 직사각형.
- `feetWidth = 2 * 3 * 5 * 2;` — 폭 60(막대 8개 × 7.5px).
- `[self setBarsPerFoot: 8];` — 발 하나당 막대 8개.
- `[self setSpeed: 2];` — 속도 계수 2 → 초당 20px.
- `break;` — switch 빠져나오기.
- `case 1: //wiggle` — 1 = Wiggle 평행사변형.
- `feetWidth = 2 * 3 * 5;` — 폭 30(막대 4개 × 7.5px).
- `[self setBarsPerFoot: 4];` — 발 하나당 막대 4개.
- `[self setSpeed: 1.5];` — 속도 계수 1.5 → 초당 15px.
- `break;` — switch 빠져나오기.
- `}` — switch 끝, 메서드 끝.

**퓨어 JS로 쓰면 이 코드**

```js
selectorShapeDidChange() {
  switch (this.selectorShape) {
    default: // 0 = Step (직사각형)
      this.feetWidth = 2 * 3 * 5 * 2; // 60
      this.barsPerFoot = 8;
      this.speed = 2;
      break;
    case 1: // 1 = Wiggle (평행사변형)
      this.feetWidth = 2 * 3 * 5; // 30
      this.barsPerFoot = 4;
      this.speed = 1.5;
      break;
  }
}
```

---

## 5. `selectorDidChange` — 색 조합별 명도와 대비값

```
- (void) selectorDidChange { //console.info("otView>selectorDidChange");
    switch (selector) {
        default: //0 = blue-yellow
        case 2:  //b/w
            [self setLightnessFootLight: 97];  [self setLightnessFootDark: 65];
            contrastHiValue = 0.9;
            break;
        case 1: //red-green
            [self setLightnessFootLight: 95];  [self setLightnessFootDark: 30];
            contrastHiValue = 0.65;
            break;
    }
}
```

**한 줄씩 해설**

- `- (void) selectorDidChange {` — 색 조합(`selector`)이 바뀔 때 두 발의 명도와 고대비 값을 정한다.
- `switch (selector) {` — 색 조합 번호로 분기.
- `default: //0 = blue-yellow` — 0 = 파랑–노랑. 여기엔 `break`가 없어서 바로 아래 `case 2:` 코드로 일부러 흘러간다(fall-through).
- `case 2: //b/w` — 2 = 흑백. 0과 같은 값을 같이 쓴다.
- `[self setLightnessFootLight: 97]; [self setLightnessFootDark: 65];` — 밝은 발 명도 97, 어두운 발 명도 65.
- `contrastHiValue = 0.9;` — 고대비일 때 격자 대비 0.9.
- `break;` — switch 빠져나오기.
- `case 1: //red-green` — 1 = 빨강–초록.
- `[self setLightnessFootLight: 95]; [self setLightnessFootDark: 30];` — 밝은 발 명도 95, 어두운 발 명도 30.
- `contrastHiValue = 0.65;` — 고대비일 때 격자 대비 0.65(초록 대비 조금 낮춤).
- `break;` — switch 끝.
- `}` — 메서드 끝.

**퓨어 JS로 쓰면 이 코드**

```js
selectorDidChange() {
  switch (this.selector) {
    default: // 0 = 파랑–노랑
    case 2:  // 2 = 흑백 (default에서 break 없이 일부러 이어짐)
      this.lightnessFootLight = 97;
      this.lightnessFootDark = 65;
      this.contrastHiValue = 0.9;
      break;
    case 1: // 1 = 빨강–초록
      this.lightnessFootLight = 95;
      this.lightnessFootDark = 30;
      this.contrastHiValue = 0.65;
      break;
  }
}
```

---

## 6. `drawFeetAt:` — 발 두 개 그리기 (Step / Wiggle)

```
- (void) drawFeetAt: (float) _feetPos {
    if (selectorShape === 0) {
        [colorFootDark set];
        CGContextFillRect(cgc, CGRectMake(_feetPos, contentHeight - 80 - feetHeight, feetWidth, feetHeight));
        [colorFootLight set];
        CGContextFillRect(cgc, CGRectMake(_feetPos, 80, feetWidth, feetHeight));
        return;
    } else {
        const h = 5 * feetHeight;
        const deltaV = 26;
        const deltaH = feetWidth /3;
        const w = feetWidth / 2;
        [colorFootDark set];
        CGContextBeginPath(cgc);
        CGContextMoveToPoint(cgc, _feetPos, contentHeight - deltaV);
        CGContextAddLineToPoint(cgc, _feetPos + w, contentHeight - deltaV);
        CGContextAddLineToPoint(cgc, _feetPos + w + deltaH, contentHeight - deltaV - h);
        CGContextAddLineToPoint(cgc, _feetPos + deltaH, contentHeight - deltaV - h);
        CGContextClosePath(cgc);
        CGContextFillPath(cgc);
        
        [colorFootLight set];
        CGContextBeginPath(cgc);
        CGContextMoveToPoint(cgc, _feetPos, deltaV + h);
        CGContextAddLineToPoint(cgc, _feetPos + w, deltaV + h);
        CGContextAddLineToPoint(cgc, _feetPos + w + deltaH, deltaV);
        CGContextAddLineToPoint(cgc, _feetPos + deltaH, deltaV);
        CGContextClosePath(cgc);
        CGContextFillPath(cgc);
    }
}
```

**한 줄씩 해설**

- `- (void) drawFeetAt: (float) _feetPos {` — x 위치 `_feetPos`를 받아서 두 발을 그린다. 모양이 0이면 직사각형, 1이면 평행사변형.
- `if (selectorShape === 0) {` — Step(직사각형) 모양.
- `[colorFootDark set];` — 채우기 색을 어두운 발 색으로 설정(`ctx.fillStyle = colorFootDark`).
- `CGContextFillRect(cgc, CGRectMake(_feetPos, contentHeight - 80 - feetHeight, feetWidth, feetHeight));` — 어두운 발(파랑) 사각형. x는 `_feetPos`, y는 `contentHeight - 80 - 24`라서 아래쪽 가장자리에서 80px 띄운 자리. (좌표는 위가 0이라 y가 클수록 아래다.)
- `[colorFootLight set];` — 이제 밝은 발 색으로.
- `CGContextFillRect(cgc, CGRectMake(_feetPos, 80, feetWidth, feetHeight));` — 밝은 발(노랑) 사각형. y=80이라 위쪽 가장자리에서 80px 띄운 자리.
- `return;` — Step은 여기서 끝내고 아래 `else`는 안 탄다.
- `} else {` — Wiggle(평행사변형) 모양.
- `const h = 5 * feetHeight;` — 평행사변형의 세로 높이 = 5 × 24 = 120px.
- `const deltaV = 26;` — 화면 가장자리에서 26px 띄운다.
- `const deltaH = feetWidth /3;` — 위·아래 변이 가로로 10px(30/3) 기울어진다.
- `const w = feetWidth / 2;` — 변의 가로 폭 15px(30/2).
- `[colorFootDark set];` — 어두운 발 색 선택.
- `CGContextBeginPath(cgc);` — 새 경로 시작(`ctx.beginPath()`).
- `CGContextMoveToPoint(cgc, _feetPos, contentHeight - deltaV);` — 첫 꼭짓점: 왼쪽 아래 구석(x=`_feetPos`, y=`contentHeight - 26`).
- `CGContextAddLineToPoint(cgc, _feetPos + w, contentHeight - deltaV);` — 오른쪽으로 `w`=15px.
- `CGContextAddLineToPoint(cgc, _feetPos + w + deltaH, contentHeight - deltaV - h);` — 오른쪽+기울기 지점, 위로 `h`=120px.
- `CGContextAddLineToPoint(cgc, _feetPos + deltaH, contentHeight - deltaV - h);` — 왼쪽+기울기 지점.
- `CGContextClosePath(cgc);` — 첫 점으로 이어 닫아서 사각형 완성(`ctx.closePath()`).
- `CGContextFillPath(cgc);` — 경로 안을 채운다(`ctx.fill()`).
- `[colorFootLight set];` — 밝은 발 색 선택.
- `CGContextBeginPath(cgc);` — 새 경로 시작.
- `CGContextMoveToPoint(cgc, _feetPos, deltaV + h);` — 첫 꼭짓점: 왼쪽 위쪽(y=26+120=146).
- `CGContextAddLineToPoint(cgc, _feetPos + w, deltaV + h);` — 오른쪽으로 15px.
- `CGContextAddLineToPoint(cgc, _feetPos + w + deltaH, deltaV);` — 오른쪽+기울기 지점, 위로 올라가 y=26.
- `CGContextAddLineToPoint(cgc, _feetPos + deltaH, deltaV);` — 왼쪽+기울기 지점, y=26.
- `CGContextClosePath(cgc);` — 닫기.
- `CGContextFillPath(cgc);` — 채우기.
- `}` — else 끝, 메서드 끝.

**퓨어 JS로 쓰면 이 코드**

```js
drawFeetAt(feetPos) {
  if (this.selectorShape === 0) {
    // Step: 사각형 두 개
    ctx.fillStyle = this.colorFootDark;
    ctx.fillRect(feetPos, this.contentHeight - 80 - this.feetHeight, this.feetWidth, this.feetHeight);
    ctx.fillStyle = this.colorFootLight;
    ctx.fillRect(feetPos, 80, this.feetWidth, this.feetHeight);
    return;
  }

  // Wiggle: 평행사변형 두 개
  const h = 5 * this.feetHeight;     // 120
  const deltaV = 26;
  const deltaH = this.feetWidth / 3; // 10
  const w = this.feetWidth / 2;      // 15

  ctx.fillStyle = this.colorFootDark;
  ctx.beginPath();
  ctx.moveTo(feetPos, this.contentHeight - deltaV);
  ctx.lineTo(feetPos + w, this.contentHeight - deltaV);
  ctx.lineTo(feetPos + w + deltaH, this.contentHeight - deltaV - h);
  ctx.lineTo(feetPos + deltaH, this.contentHeight - deltaV - h);
  ctx.closePath();
  ctx.fill();

  ctx.fillStyle = this.colorFootLight;
  ctx.beginPath();
  ctx.moveTo(feetPos, deltaV + h);
  ctx.lineTo(feetPos + w, deltaV + h);
  ctx.lineTo(feetPos + w + deltaH, deltaV);
  ctx.lineTo(feetPos + deltaH, deltaV);
  ctx.closePath();
  ctx.fill();
}
```

---

## 7. `drawRect:` — 프레임마다 불리는 메인 루프

```
- (void) drawRect: (CGRect) dirtyRect {	//console.info("drawRect");
	[super drawRect: dirtyRect];

    const gratingContrast = [self contrastHi] ? contrastHiValue : 0.1;
    const l = [self contrast2Hi: gratingContrast];
    const colorBarLight = [CPColor colorWithRed: l green: l blue: l alpha: 1.0];
    const colorBarDark = [CPColor colorWithWhite: [self contrast2Lo: gratingContrast] alpha: 1.0];
    switch (selector) {
        default:	// 0
            colorFootLight = [CPColor colorWithRed: lightnessFootLight/100 green: lightnessFootLight/100 blue: 0 alpha: 1];
            colorFootDark = [CPColor colorWithRed: 0 green: 0 blue: lightnessFootDark/100 alpha: 1];
            break;
        case 1:
            colorFootLight = [CPColor colorWithRed: 0 green: lightnessFootLight/100 blue: 0 alpha: 1];
            colorFootDark = [CPColor colorWithRed: lightnessFootDark/100 green: 0 blue: 0 alpha: 1];
            break;
        case 2:
            colorFootLight = colorBarLight;
            colorFootDark = colorBarDark;
            break;
	}

    const barWidth = feetWidth / barsPerFoot;
    let x = 0, phase = NO;
	while (x < contentWidth) { //draw grating
		phase = !phase;
        if (phase) [colorBarDark set]; else [colorBarLight set];
        //phase ? [colorBarDark set] … [colorBarLight set];
		CGContextFillRect(cgc, CGRectMake(x, 0, barWidth, contentHeight));
		x += barWidth;
	}
	if (move) {
		feetPos += polarity * speed * animationTimeDelta_s * 10;
		if (feetPos <= 0) polarity = 1;
		if (feetPos + feetWidth > contentWidth) polarity = -1;
	}

    if (autoShapeSwitch) {
        if (animationTimeStamp_s > (autoShapeSwitchTime + 5)) {
            autoShapeSwitchTime = animationTimeStamp_s;
            [self setSelectorShape: Math.abs(1 - selectorShape)];
            [self selectorShapeDidChange];
        }
    }
    [self drawFeetAt: feetPos];

    [self stampCopyright];
    [self drawRectDone_NextAnimationDelayedByFrames: 0];
}
```

**한 줄씩 해설**

- `- (void) drawRect: (CGRect) dirtyRect {` — 매 프레임 그리는 함수. `dirtyRect`는 다시 그려야 하는 영역인데 여기선 안 쓴다.
- `[super drawRect: dirtyRect];` — 부모 `MBIllus02.drawRect:` 먼저 호출. 이 안에서 `animationTimeStamp_s`, `animationTimeDelta_s`, `cgc`가 최신 값으로 갱신된다. 그래서 꼭 먼저 불러야 한다.
- `const gratingContrast = [self contrastHi] ? contrastHiValue : 0.1;` — 고대비면 `contrastHiValue`(0.9 또는 0.65), 아니면 0.1. `[self contrastHi]`는 getter → `this.contrastHi`.
- `const l = [self contrast2Hi: gratingContrast];` — 밝은 막대 명도 = `0.5 * (1 + contrast)` (부모 메서드).
- `const colorBarLight = [CPColor colorWithRed: l green: l blue: l alpha: 1.0];` — 밝은 막대 색 = 무채색 `(l, l, l)`.
- `const colorBarDark = [CPColor colorWithWhite: [self contrast2Lo: gratingContrast] alpha: 1.0];` — 어두운 막대 색 = `0.5 * (1 - contrast)` 회색.
- `switch (selector) {` — 어떤 색 조합인지에 따라 발 색 결정.
- `default: // 0` — 0 = 파랑–노랑.
- `colorFootLight = [CPColor colorWithRed: lightnessFootLight/100 green: lightnessFootLight/100 blue: 0 alpha: 1];` — 밝은 발 = 노랑 `(0.97, 0.97, 0)`.
- `colorFootDark = [CPColor colorWithRed: 0 green: 0 blue: lightnessFootDark/100 alpha: 1];` — 어두운 발 = 파랑 `(0, 0, 0.65)`.
- `break;` — switch 빠져나오기.
- `case 1:` — 1 = 빨강–초록.
- `colorFootLight = [CPColor colorWithRed: 0 green: lightnessFootLight/100 blue: 0 alpha: 1];` — 밝은 발 = 초록 `(0, 0.95, 0)`.
- `colorFootDark = [CPColor colorWithRed: lightnessFootDark/100 green: 0 blue: 0 alpha: 1];` — 어두운 발 = 어두운 빨강 `(0.30, 0, 0)`.
- `break;` — switch 빠져나오기.
- `case 2:` — 2 = 흑백.
- `colorFootLight = colorBarLight;` — 밝은 발 = 밝은 막대 색.
- `colorFootDark = colorBarDark;` — 어두운 발 = 어두운 막대 색.
- `break;` — switch 끝.
- `}` — switch 블록 끝.
- `const barWidth = feetWidth / barsPerFoot;` — 막대 한 개의 폭. Step은 60/8, Wiggle은 30/4라서 둘 다 7.5px.
- `let x = 0, phase = NO;` — `x`는 화면 맨 왼쪽(0)부터, `phase`는 `false`로 시작.
- `while (x < contentWidth) { //draw grating` — 화면 오른쪽 끝까지 막대를 반복해서 그린다.
- `phase = !phase;` — 매번 참/거짓 뒤집기. 첫 바퀴에 `false → true`.
- `if (phase) [colorBarDark set]; else [colorBarLight set];` — `phase`가 참이면 어두운 막대, 거짓이면 밝은 막대. 첫 막대는 어둡다.
- `//phase ? [colorBarDark set] … [colorBarLight set];` — 삼항 연산자로 쓰면 이렇게 된다는 메모(주석이라 실행 안 됨).
- `CGContextFillRect(cgc, CGRectMake(x, 0, barWidth, contentHeight));` — x 위치에 폭 `barWidth`, 화면 전체 높이인 세로 막대 하나.
- `x += barWidth;` — 다음 막대 위치로 이동.
- `}` — while 끝.
- `if (move) {` — 이동이 켜져 있으면.
- `feetPos += polarity * speed * animationTimeDelta_s * 10;` — 직전 프레임과의 경과 시간(`dt`)만큼 x를 옮긴다. 속도는 `speed * 10` px/s.
- `if (feetPos <= 0) polarity = 1;` — 왼쪽 벽에 닿으면 오른쪽으로 전환.
- `if (feetPos + feetWidth > contentWidth) polarity = -1;` — 오른쪽 끝을 넘으면 왼쪽으로 전환.
- `}` — if 끝.
- `if (autoShapeSwitch) {` — 자동 모양 전환이 켜져 있으면.
- `if (animationTimeStamp_s > (autoShapeSwitchTime + 5)) {` — 마지막 전환에서 5초가 지났으면.
- `autoShapeSwitchTime = animationTimeStamp_s;` — 기준 시각을 지금으로 갱신.
- `[self setSelectorShape: Math.abs(1 - selectorShape)];` — 0 ↔ 1 토글. `abs(1-0)=1`, `abs(1-1)=0`.
- `[self selectorShapeDidChange];` — 바뀐 모양에 맞춰 폭·막대 수·속도를 다시 설정.
- `}` — if 끝.
- `}` — if 끝.
- `[self drawFeetAt: feetPos];` — 현재 위치에 두 발을 그린다.
- `[self stampCopyright];` — 구석에 © 표시(부모 메서드).
- `[self drawRectDone_NextAnimationDelayedByFrames: 0];` — 다음 프레임 예약. 부모가 `requestAnimationFrame`으로 `drawRect`를 다시 불러 준다.
- `}` — 메서드 끝.

**퓨어 JS로 쓰면 이 코드**

```js
drawRect(dirtyRect) {
  super.drawRect(dirtyRect); // animationTimeStamp_s, animationTimeDelta_s, ctx 갱신

  const gratingContrast = this.contrastHi ? this.contrastHiValue : 0.1;
  const l = this.contrast2Hi(gratingContrast);
  const colorBarLight = rgba(l, l, l, 1.0);
  const lDark = this.contrast2Lo(gratingContrast);
  const colorBarDark = rgba(lDark, lDark, lDark, 1.0);

  switch (this.selector) {
    default: // 0: 파랑–노랑
      this.colorFootLight = rgba(this.lightnessFootLight / 100, this.lightnessFootLight / 100, 0, 1);
      this.colorFootDark = rgba(0, 0, this.lightnessFootDark / 100, 1);
      break;
    case 1: // 빨강–초록
      this.colorFootLight = rgba(0, this.lightnessFootLight / 100, 0, 1);
      this.colorFootDark = rgba(this.lightnessFootDark / 100, 0, 0, 1);
      break;
    case 2: // 흑백
      this.colorFootLight = colorBarLight;
      this.colorFootDark = colorBarDark;
      break;
  }

  // 격자 그리기: 어두운 막대부터 번갈아
  const barWidth = this.feetWidth / this.barsPerFoot;
  let x = 0;
  let phase = false;
  while (x < this.contentWidth) {
    phase = !phase;
    ctx.fillStyle = phase ? colorBarDark : colorBarLight;
    ctx.fillRect(x, 0, barWidth, this.contentHeight);
    x += barWidth;
  }

  // 이동과 벽에서의 방향 전환
  if (this.move) {
    this.feetPos += this.polarity * this.speed * this.animationTimeDelta_s * 10;
    if (this.feetPos <= 0) this.polarity = 1;
    if (this.feetPos + this.feetWidth > this.contentWidth) this.polarity = -1;
  }

  // 5초마다 Step ↔ Wiggle 자동 전환
  if (this.autoShapeSwitch) {
    if (this.animationTimeStamp_s > this.autoShapeSwitchTime + 5) {
      this.autoShapeSwitchTime = this.animationTimeStamp_s;
      this.selectorShape = Math.abs(1 - this.selectorShape);
      this.selectorShapeDidChange();
    }
  }

  this.drawFeetAt(this.feetPos);

  this.stampCopyright();
  this.drawRectDone_NextAnimationDelayedByFrames(0);
}
```

---

## 8. `@end` — 클래스 끝

```
@end
```

**한 줄씩 해설**

- `@end` — `@implementation`으로 시작한 클래스 정의의 끝. 순수 JS의 클래스 닫는 `}`와 같다.

---

## 9. 한 장 요약

- 이 파일이 하는 일은 딱 세 가지다: ① 세로 격자를 번갈아 그린다 ② 매 프레임 `feetPos`를 같은 속도로 움직이고 벽에서 방향을 뒤집는다 ③ 두 발을 같은 `feetPos`에 그린다.
- 두 발은 **항상 같은 x 좌표**를 쓴다. 그래도 번갈아 내딛는 것처럼 보이는 건 착시고, 이 코드는 그 착시를 만들기 위한 조건(격자 대비, 발 명도, 막대 개수)만 세팅한다.
- `drawRect:` 첫 줄의 `[super drawRect:]`가 시간과 `cgc`를 준비하므로 절대 빼면 안 된다.
- 5초마다 `selectorShape`를 0↔1로 토글해서 Step과 Wiggle을 번갈아 보여 준다.
