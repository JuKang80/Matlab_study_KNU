# 13주차 선택 과제 해석본 ② — Mainz-Linez `OTView.j` (한글 주석 + 퓨어 JS 대응)

- 원본: <https://michaelbach.de/ot/mot-MainzLinez/capp/OTView.j> (2026-12-20 다시 받아서 원문 그대로 인용, 3,646 bytes)
- 상속: `OTView : MBIllus02` — 공용 프레임워크 `MBIllus02.j`가 `xm`, `ym`(뷰 중앙), `animationTimeStamp_s`, `cgc`, `strokeXAtX:y:size:`, `fillCircleAtX:y:radius:`, `sineWaveGivenAngle:`, `drawRectDone_NextAnimationDelayedByFrames:` 같은 걸 미리 준비해 둔다.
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
| `CGContextSetFillColor(cgc, color)` / `CGContextSetStrokeColor(cgc, color)` | `ctx.fillStyle = color` / `ctx.strokeStyle = color` | 채우기 색·선 색 지정 |
| `CGContextBeginPath` / `MoveToPoint` / `AddLineToPoint` / `StrokePath` | `ctx.beginPath()` / `moveTo()` / `lineTo()` / `stroke()` | 경로를 선으로 그리기. 이름만 다르고 똑같다 |
| `CGContextTranslateCTM(cgc, x, y)` | `ctx.translate(x, y)` | 좌표계 원점 옮기기 |
| `CGContextScaleCTM(cgc, 1, -1)` | `ctx.scale(1, -1)` | 좌표계 축 배율. `-1`이면 y축 뒤집기 |
| `CGContextRotateCTM(cgc, rad)` | `ctx.rotate(rad)` | 좌표계 회전(라디안) |
| `[MBIllus02 sineWaveGivenAngle: x]` | `MBIllus02.sineWaveGivenAngle(x)` | 클래스(static) 메서드 호출. 실제 구현은 `Math.sin(x)` 한 줄 |
| `[[[theEvent charactersIgnoringModifiers] characterAtIndex: 0] uppercaseString]` | `theEvent.key.toUpperCase()` | 안쪽 대괄호부터 차례대로 꺼내는 중첩 메시지 호출 |
| `PI` | `Math.PI` | 원주율 상수 |
| `const` / `let` / `for...of` / `switch` / `===` | 똑같음 | Objective-J는 JS에 문법을 얹은 거라 제어문은 그대로 쓴다 |
| `animationTimeStamp_s` / `animationTimeDelta_s` | `this.animationTimeStamp_s` / `this.animationTimeDelta_s` | 부모 `MBIllus02`가 매 프레임 넣어 주는 현재 시각(초)과 직전 프레임과의 차(초) |

### 0-1. 아래 퓨어 JS 코드의 공통 약속

원문과 최대한 1:1로 맞추려고 이름은 거의 그대로 두고 `this.`만 붙였다.

- `cgc` → `ctx` (Canvas 2D 컨텍스트)
- `self` → `this`
- 부모가 주는 값도 `this.animationTimeStamp_s`, `this.animationTimeDelta_s`, `this.xm`, `this.ym`처럼 그대로 쓴다.
- 색만 예외: `CPColor` 대신 CSS 색 문자열을 쓴다.
- 좌표계: 캔버스와 똑같이 왼쪽 위가 `(0, 0)`, y는 아래로 갈수록 커진다. `drawRect:` 안에서 `ctx.scale(1, -1)`로 뒤집는 부분은 원문과 똑같이 따라 한다.

```js
const rgba = (r, g, b, a = 1) =>
  `rgba(${Math.round(r * 255)}, ${Math.round(g * 255)}, ${Math.round(b * 255)}, ${a})`;
```

---

## 1. 파일 맨 위: History · import · 클래스 선언과 필드

```
/* History
   =======

 2026-03-28 omit `MDBColorWell`
 2026-02-04 use `MDBColorWell`
 2025-10-31 add `isBallsFront` ordering
 2025-10-30 add `offset` control
 2025-10-21 add background control
 2025-10-15 more interactions and associated controls
 2025-10-10 continue
 2025-09-22 start
*/


@import <MBIllus02.j>


@implementation OTView: MBIllus02 {
    float speed @accessors;
    float angle @accessors;
    float amplitude @accessors;
    float period @accessors;
    float radius @accessors;
    float lineWidth @accessors;
    float offset @accessors;
    BOOL isLineVisible @accessors;
    BOOL isBallsFront @accessors;
    CPColor colorLines @accessors;
    CPColor colorBall @accessors;
    CPColor colorBack @accessors;
    float size;
}
```

**한 줄씩 해설**

- `/* History ... */` — 2025-09-22 start부터 2026-03-28 omit `MDBColorWell`까지 적어 둔 변경 기록 주석. `MDBColorWell`은 색 선택 UI 위젯인데 최근 버전에서 뺐다는 기록이고, 코드 동작과는 상관없다.
- `@import <MBIllus02.j>` — 부모 클래스 `MBIllus02`가 들어 있는 파일을 불러온다. 부모가 `cgc`, `xm`, `ym`, `animationTimeStamp_s`, `strokeXAtX:y:size:`, `fillCircleAtX:y:radius:` 같은 걸 물려준다.
- `@implementation OTView: MBIllus02 {` — "MBIllus02를 상속한 OTView 클래스" 시작. 중괄호 안은 인스턴스 필드 목록이다.
- `float speed @accessors;` — 공 운동의 각속도 계수. 공식에서 `speed / 60` rad/s로 쓰인다. 기본 60이면 1 rad/s.
- `float angle @accessors;` — 무대 전체 회전 각도(도). 기본 90.
- `float amplitude @accessors;` — 사인파 선의 진폭(px). 기본 20.
- `float period @accessors;` — 사인파 한 주기 길이(px). `reset`에서 `2 * round(xm / 5)`로 정한다.
- `float radius @accessors;` — 빨간 공의 반지름(px, 기본 15). 검은 X 표시 크기 기준으로도 쓴다.
- `float lineWidth @accessors;` — 선 굵기(px, 기본 5).
- `float offset @accessors;` — 공 중심을 자기 선의 기준선에서 y 방향으로 얼마나 옮길지(px). 기본 0.
- `BOOL isLineVisible @accessors;` — 선 보이기 토글.
- `BOOL isBallsFront @accessors;` — 공을 선 앞(위)에 그릴지 토글.
- `CPColor colorLines @accessors;` — 선 색.
- `CPColor colorBall @accessors;` — 공 색.
- `CPColor colorBack @accessors;` — 배경 색.
- `float size;` — `@accessors` 없음. 무대 반폭(px). `reset`에서 `xm * 0.8`로 정한다.

**퓨어 JS로 쓰면 이 코드**

```js
import { MBIllus02 } from './MBIllus02.js';

class OTView extends MBIllus02 {
  // @accessors 필드 → 그냥 일반 필드
  speed = 60;
  angle = 90;
  amplitude = 20;
  period = 0;          // reset()에서 2 * Math.round(this.xm / 5)
  radius = 15;
  lineWidth = 5;
  offset = 0;
  isLineVisible = true;
  isBallsFront = true;
  colorLines = rgba(1, 1, 1, 1);      // [CPColor whiteColor]
  colorBall = rgba(1, 0, 0, 1);       // [CPColor redColor]
  colorBack = rgba(0.5, 0.5, 0.5, 1); // colorWithWhite: 0.5 alpha: 1

  // @accessors 없음
  size = 0;            // reset()에서 this.xm * 0.8
}
```

---

## 2. `initWithFrame:` — 생성자

```
- (id) initWithFrame: (CGRect) theFrame { //console.info("OTView>initWithFrame");
    self = [super initWithFrame: theFrame];
    if (self) {
        [self reset];
    }
    return self;
}
```

**한 줄씩 해설**

- `- (id) initWithFrame: (CGRect) theFrame {` — 생성자. 뷰의 위치와 크기가 담긴 사각형 `theFrame`을 받는다.
- `self = [super initWithFrame: theFrame];` — 부모 `MBIllus02`의 생성자를 먼저 실행. 부모가 `viewWidth`, `viewHeight`, `xm = viewWidth/2`, `ym = viewHeight/2`, `running` 같은 걸 세팅한다.
- `if (self) {` — 초기화가 성공했으면.
- `[self reset];` — 기본값 세팅.
- `}` — if 블록 끝.
- `return self;` — 초기화된 객체를 돌려준다.
- `}` — 메서드 끝.

**퓨어 JS로 쓰면 이 코드**

```js
constructor(theFrame) {
  super(theFrame); // 부모가 viewWidth, viewHeight, xm, ym을 세팅
  this.reset();
  // JS 생성자는 return this;를 따로 쓰지 않는다
}
```

---

## 3. `reset` — 기본값 세팅

```
- (void) reset { //console.info("OTView>reset");
    [self setColorBack: [CPColor colorWithWhite: 0.5 alpha: 1]];
    [self setSpeed: 60];
    [self setAngle: 90];
    [self setAmplitude: 20];
    [self setIsLineVisible: YES];
    [self setIsBallsFront: YES];
    [self setLineWidth: 5];
    [self setRadius: 15];
    [self setOffset: 0];
    [self setPeriod: 2 * Math.round(xm / 5)];
    [self setColorLines: [CPColor whiteColor]];
    [self setColorBall: [CPColor redColor]];
    [self setRunning: YES];
    size = xm * 0.8;
}
```

**한 줄씩 해설**

- `- (void) reset {` — 모든 값을 기본값으로 되돌린다. 화면의 Reset 버튼도 이 메서드를 부른다.
- `[self setColorBack: [CPColor colorWithWhite: 0.5 alpha: 1]];` — 배경 = 회색 0.5(0~1 범위라 255로 치면 약 128).
- `[self setSpeed: 60];` — 속도 계수 60 → 공 각속도 `60/60 = 1` rad/s.
- `[self setAngle: 90];` — 무대를 90도 회전 → 회전 전 가로선이 화면에서는 세로선 6개로 보인다.
- `[self setAmplitude: 20];` — 사인파 진폭 20px.
- `[self setIsLineVisible: YES];` — 선 먼저 보이게.
- `[self setIsBallsFront: YES];` — 공을 선 앞에 그리게.
- `[self setLineWidth: 5];` — 선 굵기 5px.
- `[self setRadius: 15];` — 공 반지름 15px.
- `[self setOffset: 0];` — 공을 자기 선 위에 정확히 놓게.
- `[self setPeriod: 2 * Math.round(xm / 5)];` — 사인파 한 주기. 뷰 가로 절반(`xm`) 기준으로 정한다. 예: 뷰 폭 800 → `xm = 400` → `2 * round(400/5) = 160px`.
- `[self setColorLines: [CPColor whiteColor]];` — 선 = 흰색 `(1, 1, 1)`.
- `[self setColorBall: [CPColor redColor]];` — 공 = 빨강 `(1, 0, 0)`.
- `[self setRunning: YES];` — 애니메이션 루프 켬. `running`은 부모 `MBIllus02`의 필드다.
- `size = xm * 0.8;` — 무대 반폭. 예: `xm = 400` → `size = 320px`. 선·공·X 배치 범위의 기준이 된다.
- `}` — 메서드 끝.

**퓨어 JS로 쓰면 이 코드**

```js
reset() {
  this.colorBack = rgba(0.5, 0.5, 0.5, 1);
  this.speed = 60;
  this.angle = 90;
  this.amplitude = 20;
  this.isLineVisible = true;
  this.isBallsFront = true;
  this.lineWidth = 5;
  this.radius = 15;
  this.offset = 0;
  this.period = 2 * Math.round(this.xm / 5);
  this.colorLines = rgba(1, 1, 1, 1);
  this.colorBall = rgba(1, 0, 0, 1);
  this.running = true;
  this.size = this.xm * 0.8;
}
```

---

## 4. `keyDown:` — 키보드 입력

```
- (void) keyDown: (CPEvent)theEvent { //console.info("otView>keyDown");
    switch([[[theEvent charactersIgnoringModifiers] characterAtIndex: 0] uppercaseString]) {
        case CPUpArrowFunctionKey:
        case CPRightArrowFunctionKey:
        case CPDownArrowFunctionKey:
        case CPLeftArrowFunctionKey:
        case " ": [self setIsLineVisible: !isLineVisible]; break;
        case "B": [self setIsBallsFront: !isBallsFront];
        default: [super keyDown: theEvent];
    }
}
```

**한 줄씩 해설**

- `- (void) keyDown: (CPEvent)theEvent {` — 키가 눌리면 Cappuccino가 이 메서드를 불러 준다.
- `switch([[[theEvent charactersIgnoringModifiers] characterAtIndex: 0] uppercaseString]) {` — 안쪽 대괄호부터 읽으면: `theEvent.charactersIgnoringModifiers`(수정키 무시한 입력 문자) → `characterAtIndex: 0`(첫 글자) → `uppercaseString`(대문자). 즉 "누른 키를 대문자로 바꿔서 switch". 웹 `KeyboardEvent`라면 `theEvent.key.toUpperCase()`에 해당한다.
- `case CPUpArrowFunctionKey:` — ↑ 화살표 키 상수. 아래 세 줄(→, ↓, ←)도 같은 묶음이다.
- `case CPRightArrowFunctionKey:` — → 화살표.
- `case CPDownArrowFunctionKey:` — ↓ 화살표.
- `case CPLeftArrowFunctionKey:` — ← 화살표.
- `case " ": [self setIsLineVisible: !isLineVisible]; break;` — 화살표 4개와 스페이스바는 선 보이기/숨기기 토글. `!isLineVisible`은 getter로 현재 값을 읽어 반전한다.
- `case "B": [self setIsBallsFront: !isBallsFront];` — B(대문자로 바꿨으니 소문자 b도) → 공/선 앞뒤 순서 토글. 여기엔 `break`가 없어서 아래 `default:`로 흘러간다(그래서 `super keyDown:`도 같이 실행됨).
- `default: [super keyDown: theEvent];` — 그 외 키는 부모의 기본 처리로 넘긴다.
- `}` — switch 끝, 메서드 끝.

**퓨어 JS로 쓰면 이 코드**

```js
keyDown(theEvent) {
  // 원문: [[[theEvent charactersIgnoringModifiers] characterAtIndex: 0] uppercaseString]
  // 브라우저 KeyboardEvent에서는 보통 theEvent.key.toUpperCase()
  const key = theEvent.key.toUpperCase();
  switch (key) {
    case 'ARROWUP':    // CPUpArrowFunctionKey
    case 'ARROWRIGHT': // CPRightArrowFunctionKey
    case 'ARROWDOWN':  // CPDownArrowFunctionKey
    case 'ARROWLEFT':  // CPLeftArrowFunctionKey
    case ' ':
      this.isLineVisible = !this.isLineVisible;
      break;
    case 'B':
      this.isBallsFront = !this.isBallsFront;
      // 원문에 break가 없어서 아래 default(super.keyDown)까지 이어진다
    default:
      super.keyDown(theEvent);
  }
}
```

---

## 5. `drawOneLineAtY:` — 사인파 선 하나 그리기

```
- (void) drawOneLineAtY: (float) y {
    if (!isLineVisible) return;
    CGContextBeginPath(cgc);
    CGContextSetLineWidth(cgc, lineWidth);
    CGContextSetStrokeColor(cgc, colorLines)
    CGContextMoveToPoint(cgc, -size, y);
    for (let x = -size; x < size; x += 2) {
        const d = amplitude * Math.sin(Math.PI * 2 * (x % period)/period)
        CGContextAddLineToPoint(cgc, x, y + d);
    }
    CGContextStrokePath(cgc);
}
```

**한 줄씩 해설**

- `- (void) drawOneLineAtY: (float) y {` — 기준선 `y`에서 가로로 뻗는 사인파 선 하나를 그린다.
- `if (!isLineVisible) return;` — 선 숨김 상태면 아무것도 안 그리고 빠져나온다.
- `CGContextBeginPath(cgc);` — 새 경로 시작(`ctx.beginPath()`).
- `CGContextSetLineWidth(cgc, lineWidth);` — 선 굵기 5px(`ctx.lineWidth = lineWidth`).
- `CGContextSetStrokeColor(cgc, colorLines)` — 선 색 = 흰색(`ctx.strokeStyle = colorLines`). 줄 끝 세미콜론이 빠졌는데 Objective-J는 상관없다.
- `CGContextMoveToPoint(cgc, -size, y);` — 시작점 `(-size, y)`로 이동. 시작점은 진폭 0인 기준선 위다.
- `for (let x = -size; x < size; x += 2) {` — x를 `-size`부터 2px 간격으로 `size` 직전까지 돌린다.
- `const d = amplitude * Math.sin(Math.PI * 2 * (x % period)/period)` — 세로 변위 `d = 진폭 × sin(2π × x / period)`. `x % period`로 주기를 맞춘다. (JS 나머지 연산은 음수에서도 부호가 남지만 사인이 주기 함수라 결과는 같다.)
- `CGContextAddLineToPoint(cgc, x, y + d);` — 점 `(x, y + d)`로 선을 이어 간다.
- `}` — for 끝.
- `CGContextStrokePath(cgc);` — 경로를 선으로 그린다(`ctx.stroke()`).
- `}` — 메서드 끝.

**퓨어 JS로 쓰면 이 코드**

```js
drawOneLineAtY(y) {
  if (!this.isLineVisible) return;
  ctx.beginPath();
  ctx.lineWidth = this.lineWidth;
  ctx.strokeStyle = this.colorLines;
  ctx.moveTo(-this.size, y);
  for (let x = -this.size; x < this.size; x += 2) {
    const d = this.amplitude * Math.sin(Math.PI * 2 * (x % this.period) / this.period);
    ctx.lineTo(x, y + d);
  }
  ctx.stroke();
}
```

---

## 6. `drawLineAndBallAtY:` — 선 하나 + 공 하나

```
- (void) drawLineAndBallAtY: (float) y {
    if (isBallsFront)  [self drawOneLineAtY: y];
    CGContextSetFillColor(cgc, colorBall);
//    const ballPos = radius + (size - 2 * radius) * [MBIllus02 triangleWaveGivenAngle: speed / 60 * animationTimeStamp_s];
    const ballPos = size * [MBIllus02 sineWaveGivenAngle: speed / 60 * animationTimeStamp_s];
    [self fillCircleAtX: ballPos y: y + offset radius: radius];
    if (!isBallsFront)  [self drawOneLineAtY: y];
}
```

**한 줄씩 해설**

- `- (void) drawLineAndBallAtY: (float) y {` — 기준선 `y` 하나를 맡아서 (경우에 따라) 선을 먼저 그리고, 빨간 공을 그리고, (경우에 따라) 선을 나중에 그린다. 공 6개와 선 6개가 모두 이 함수로 그려진다.
- `if (isBallsFront) [self drawOneLineAtY: y];` — 공이 선 앞이면 선을 먼저 그린다.
- `CGContextSetFillColor(cgc, colorBall);` — 채우기 색 = 빨강(`ctx.fillStyle = colorBall`).
- `// const ballPos = radius + (size - 2 * radius) * [MBIllus02 triangleWaveGivenAngle: ...];` — 주석 처리된 예전 대안: 삼각파로 직선 왕복. 지금은 안 쓴다.
- `const ballPos = size * [MBIllus02 sineWaveGivenAngle: speed / 60 * animationTimeStamp_s];` — 공의 x 위치 = `size × sin(speed/60 × t)`. 기본 speed 60이면 `sin(t)`라서 각속도 1 rad/s, 한 왕복 2π ≈ 6.28초. `[MBIllus02 메서드]`는 클래스(static) 메서드 호출 → `MBIllus02.sineWaveGivenAngle(...)`이고, 구현은 `return Math.sin(angleInRad);` 한 줄이다.
- `[self fillCircleAtX: ballPos y: y + offset radius: radius];` — 중심 `(ballPos, y + offset)`, 반지름 15인 원을 채운다. 부모 `MBIllus02`의 메서드다.
- `if (!isBallsFront) [self drawOneLineAtY: y];` — 공이 선 뒤면 공 다음에 선을 그려서 선이 위에 오게 한다.
- `}` — 메서드 끝.

**퓨어 JS로 쓰면 이 코드**

```js
drawLineAndBallAtY(y) {
  if (this.isBallsFront) this.drawOneLineAtY(y);

  ctx.fillStyle = this.colorBall;
  // 삼각파 대안(원문에서는 주석):
  // const ballPos = this.radius + (this.size - 2 * this.radius) * MBIllus02.triangleWaveGivenAngle(this.speed / 60 * this.animationTimeStamp_s);
  const ballPos = this.size * Math.sin(this.speed / 60 * this.animationTimeStamp_s); // MBIllus02.sineWaveGivenAngle = Math.sin
  this.fillCircleAtX(ballPos, y + this.offset, this.radius);

  if (!this.isBallsFront) this.drawOneLineAtY(y);
}
```

---

## 7. `drawRect:` — 프레임마다 불리는 메인 루프

```
- (void) drawRect: (CGRect) dirtyRect { //console.info("drawRect");
    [super drawRect: dirtyRect];

    CGContextSetFillColor(cgc, colorBack);
    CGContextFillRect(cgc, [self bounds]);

    CGContextTranslateCTM(cgc, xm, ym); // origin to center
    CGContextScaleCTM(cgc, 1, -1); // positive y top
    CGContextRotateCTM(cgc, -angle * PI / 180.0);

    for (let d of [0.3, 0.6, 0.9]) {
        [self drawLineAndBallAtY: size * d];
        [self drawLineAndBallAtY: -size * d];
    }

    CGContextSetStrokeColor(cgc, [CPColor blackColor])
    CGContextSetLineWidth(cgc, 2);
    [self strokeXAtX: 0 y: 0 size: radius]
    [self strokeXAtX: size y: 0 size: radius]
    [self strokeXAtX: -size y: 0 size: radius]

    [self drawRectDone_NextAnimationDelayedByFrames: 0];
}
```

**한 줄씩 해설**

- `- (void) drawRect: (CGRect) dirtyRect {` — 매 프레임 그리는 함수. `dirtyRect`는 다시 그려야 하는 영역인데 여기선 안 쓴다.
- `[super drawRect: dirtyRect];` — 부모 `MBIllus02.drawRect:` 먼저 호출. 이 안에서 `animationTimeStamp_s`, `cgc`가 최신 값으로 갱신된다. 그래서 꼭 먼저 불러야 한다.
- `CGContextSetFillColor(cgc, colorBack);` — 채우기 색 = 배경 회색.
- `CGContextFillRect(cgc, [self bounds]);` — 뷰 전체 크기 사각형을 배경색으로 채운다. `[self bounds]`는 `{x:0, y:0, w:viewWidth, h:viewHeight}` → `ctx.fillRect(0, 0, this.viewWidth, this.viewHeight)`.
- `CGContextTranslateCTM(cgc, xm, ym); // origin to center` — 좌표계 원점을 화면 중앙 `(xm, ym)`으로 옮긴다.
- `CGContextScaleCTM(cgc, 1, -1); // positive y top` — y축 뒤집기. 캔버스는 원래 y가 아래로 갈수록 커지는데 이제 위로 갈수록 커지게 된다(+y가 위).
- `CGContextRotateCTM(cgc, -angle * PI / 180.0);` — 회전. `angle`은 도(degree)라서 `PI / 180`으로 라디안으로 바꾸고, y축을 뒤집은 상태라 마이너스를 붙여서 화면 기준 시계 방향 회전이 된다. `PI`는 `Math.PI`.
- `for (let d of [0.3, 0.6, 0.9]) {` — `d`를 0.3, 0.6, 0.9로 바꿔 가며(JS `for...of` 그대로).
- `[self drawLineAndBallAtY: size * d];` — `+size*d` 기준선 한 줄 + 공 한 개.
- `[self drawLineAndBallAtY: -size * d];` — `-size*d` 기준선 한 줄 + 공 한 개. 합쳐서 선 6개, 공 6개.
- `}` — for 끝.
- `CGContextSetStrokeColor(cgc, [CPColor blackColor])` — 선 색을 검정으로(세미콜론 생략됨).
- `CGContextSetLineWidth(cgc, 2);` — X 표시 선 굵기 2px.
- `[self strokeXAtX: 0 y: 0 size: radius]` — 중앙 `(0, 0)`에 X 하나. 부모의 `strokeXAtX:y:size:`는 인자 `s`를 `s * 0.5 / √2`로 줄여 대각선 두 개를 그린다(`radius = 15`면 약 5.3px).
- `[self strokeXAtX: size y: 0 size: radius]` — `(+size, 0)`에 X.
- `[self strokeXAtX: -size y: 0 size: radius]` — `(-size, 0)`에 X. `angle = 90`이면 화면에서 중앙, 그 위 `size`, 그 아래 `size` 자리에 세로로 놓인다.
- `[self drawRectDone_NextAnimationDelayedByFrames: 0];` — 다음 프레임 예약. 부모가 `requestAnimationFrame`으로 `drawRect`를 다시 불러 준다.
- `}` — 메서드 끝.

**퓨어 JS로 쓰면 이 코드**

```js
drawRect(dirtyRect) {
  super.drawRect(dirtyRect); // animationTimeStamp_s, ctx 갱신

  ctx.fillStyle = this.colorBack;
  ctx.fillRect(0, 0, this.viewWidth, this.viewHeight); // [self bounds]

  // Cappuccino 뷰 프레임워크는 프레임마다 컨텍스트 변환을 관리해 주지만,
  // 순수 Canvas는 변환이 누적되므로 save/restore로 감싼다
  ctx.save();
  ctx.translate(this.xm, this.ym);           // 원점을 화면 중앙으로
  ctx.scale(1, -1);                          // y축 뒤집기: +y가 위
  ctx.rotate(-this.angle * Math.PI / 180.0); // 회전

  for (const d of [0.3, 0.6, 0.9]) {
    this.drawLineAndBallAtY(this.size * d);
    this.drawLineAndBallAtY(-this.size * d);
  }

  ctx.strokeStyle = rgba(0, 0, 0, 1); // [CPColor blackColor]
  ctx.lineWidth = 2;
  this.strokeXAtX(0, 0, this.radius);
  this.strokeXAtX(this.size, 0, this.radius);
  this.strokeXAtX(-this.size, 0, this.radius);
  ctx.restore();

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

- `drawRect:` 한 번에 하는 일: ① 회색 배경 채우기 ② 원점을 중앙으로 옮기고 y축 뒤집고 `angle`만큼 회전 ③ `d = 0.3, 0.6, 0.9`로 선 6개와 공 6개 그리기 ④ 검은 X 3개 그리기 ⑤ 다음 프레임 예약.
- 공 6개는 모두 같은 `ballPos = size * sin(speed/60 * t)`를 쓴다. 각 공의 기준선 y만 `±0.3size`, `±0.6size`, `±0.9size`로 다르다.
- 선 하나는 `x = -size`부터 2px 간격으로 점을 찍어 `y + amplitude * sin(2π x / period)`를 폴리라인 하나로 연결한 것이다.
- 키 조작: 화살표 4개 또는 스페이스 = 선 보이기 토글, B = 공/선 앞뒤 순서 토글.
- `isBallsFront` 하나로 "선 먼저 → 공" 또는 "공 먼저 → 선" 순서가 뒤집힌다. `isLineVisible = false`면 공 6개만 남아서 전부 직선으로 왕복하는 게 그대로 보인다.
