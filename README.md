# GridCraft 한글 입력 수정판 (비공식)

[GridCraft](https://github.com/storytold/gridcraft)(ArtCraft의 엑셀 대체 프로그램)의 맥 버전에서 한글을 칠 때 **다음 글자가 앞 글자를 덮어쓰거나 글자가 사라지는 문제**를 고친 비공식 빌드예요.

> 이 저장소는 GridCraft·ArtCraft 개발진과 관계없는 개인 수정판이에요. 공식 버전에 이 문제가 고쳐지면 공식 GridCraft를 쓰시면 돼요.

## 내려받기

1. 오른쪽 **Releases**에서 가장 최신 항목의 `GridCraft-Hangul-…-macos-arm64.zip`을 내려받아요.
2. 압축을 풀어 나온 **GridCraft Hangul** 앱을 응용 프로그램 폴더로 옮겨요.
3. 처음 열 때 "열 수 없음" 경고가 뜨면 **시스템 설정 → 개인정보 보호 및 보안** 맨 아래의 **그래도 열기**를 눌러요. Apple 인증(유료 개발자 계정)을 받지 않은 앱이라서 한 번은 이렇게 열어야 해요.

- **Apple Silicon(M1 이후) 맥 전용**이에요. 인텔 맥과 윈도우용은 아직 없어요.
- 공식 GridCraft와 **따로 설치**돼요. Dock에서는 "GridCraft 한글"로 보여요.
- 앱 안에서 업데이트하라는 안내가 떠도 **받지 마세요.** 공식판으로 바뀌면서 수정이 사라질 수 있어요. 새 버전은 이 저장소의 Releases에서 받으세요.

## 새 버전은 어떻게 나오나요

GitHub Actions가 매일 공식 GridCraft에 새 정식 버전이 나왔는지 확인해요. 새 버전이 나오면 그 소스에 `patches/`의 수정을 적용해 맥용 앱을 빌드하고 Releases에 올려요.

공식 코드가 크게 바뀌어 수정이 맞지 않으면 그 버전 빌드는 실패하고 Issues에 알림이 올라와요. 그동안에도 이전 수정판은 계속 받을 수 있어요.

## 무엇을 고쳤나요

맥의 한글 입력기는 조합 중 표시를 쓰지 않고, 키를 칠 때마다 "앞 글자를 지우고 새 음절을 넣어라"라는 신호를 보낼 때가 있어요. 여기서 두 가지 문제가 겹쳤어요.

1. **winit**(맥 입력을 앱에 넘기는 라이브러리): 새 음절을 시작하는 자음(예: "한글"의 ㄱ)을 버렸어요. 그 뒤 "ㄱ을 지우고 '그'를 넣어라"가 오면 앱은 ㄱ 대신 "한"을 지웠어요. 이게 덮어쓰기의 원인이에요. 한글은 항상 입력기 신호로 넘기도록 고쳤어요 (`patches/winit.patch`).
2. **GridCraft**: 셀을 선택만 하고 한글을 치면, 한 글자가 끝나는 순간 편집창으로 넘어가면서 입력기를 끊어 버렸어요. 이제 조합이 끝날 때까지 그리드가 입력을 잡고 있다가 엔터·스페이스·백스페이스 같은 키에서 편집창으로 넘겨요 (`patches/gridcraft.patch`).

`patches/gridcraft-tests.patch`는 이 동작을 확인하는 GridCraft 테스트예요. 앱 빌드에는 쓰지 않아요.

## 직접 빌드하기

Apple Silicon 맥의 터미널에서:

```sh
git clone https://github.com/132wsa-dev/gridcraft-hangul.git
cd gridcraft-hangul
bash build.sh            # 최신 정식 버전
bash build.sh v0.20.0    # 특정 버전
```

필요한 개발 도구(Xcode 명령줄 도구, Rust)가 없으면 스크립트가 설치를 안내해요. 결과는 `dist/` 폴더에 생겨요.

## 문제 제보

한글 입력이 여전히 이상하면 터미널에서 진단 기록을 남겨 Issues에 첨부해 주세요.

```sh
GRIDCRAFT_IME_LOG=1 "/Applications/GridCraft Hangul.app/Contents/MacOS/GridCraft" 2> ~/Desktop/gridcraft-ime-log.txt
```

입력한 글자와 누른 키 이름만 기록돼요.

## 라이선스

GridCraft는 MIT 또는 Apache-2.0, winit은 Apache-2.0 라이선스예요. 이 저장소의 수정과 스크립트도 같은 조건(MIT 또는 Apache-2.0)으로 배포해요. `LICENSE-MIT`, `LICENSE-APACHE`를 보세요. 빌드된 앱에는 GridCraft의 NOTICE·ATTRIBUTION과 winit 라이선스가 함께 들어 있어요.

---

**English:** Unofficial macOS build of [GridCraft](https://github.com/storytold/gridcraft) that fixes Korean (Hangul) input, where each syllable overwrote the one before. A GitHub Actions workflow applies `patches/` to each new upstream stable release and publishes an Apple Silicon build under Releases. Not affiliated with the GridCraft or ArtCraft developers.
