# GridCraft 한글 입력 수정판 (비공식)

[GridCraft](https://github.com/storytold/gridcraft)(ArtCraft의 엑셀 대체 프로그램)의 맥 버전에서 한글을 입력할 때 **다음 글자가 앞 글자를 덮어쓰거나 글자가 사라지는 문제**를 고친 비공식 빌드입니다.

> 이 저장소는 GridCraft·ArtCraft 개발진과 관계없는 개인 수정판입니다. 공식 버전에서 이 문제가 해결되면 공식 GridCraft를 사용하시기 바랍니다.

## 내려받기

1. 오른쪽 **Releases**에서 가장 최신 항목의 `GridCraft-Hangul-…-macos-arm64.zip`을 내려받습니다.
2. 압축을 풀고, 나온 **GridCraft Hangul** 앱을 응용 프로그램 폴더로 옮깁니다.
3. 처음 열 때 "열 수 없음" 경고가 나타나면 **시스템 설정 → 개인정보 보호 및 보안** 맨 아래의 **그래도 열기**를 누릅니다. Apple 인증(유료 개발자 계정)을 받지 않은 앱이라 처음 한 번은 이렇게 열어야 합니다.

- **Apple Silicon(M1 이후) 맥 전용**입니다. 인텔 맥용과 윈도우용은 아직 제공하지 않습니다.
- 공식 GridCraft와 **별도로 설치**됩니다. Dock에는 "GridCraft 한글"로 표시됩니다.
- 앱 안에서 업데이트 안내가 나타나도 **설치하지 마십시오.** 공식판으로 바뀌면서 수정 사항이 사라질 수 있습니다. 새 버전은 이 저장소의 Releases에서 받으시기 바랍니다.

## 새 버전 배포 방식

GitHub Actions가 매일 공식 GridCraft의 새 정식 버전을 확인합니다. 새 버전이 나오면 해당 소스에 `patches/`의 수정 사항을 적용해 맥용 앱을 빌드하고 Releases에 올립니다.

공식 코드가 크게 바뀌어 수정 사항이 맞지 않으면 해당 버전의 빌드는 실패하고 Issues에 알림이 등록됩니다. 이 경우에도 이전 수정판은 계속 내려받을 수 있습니다.

## 수정 내용

맥의 한글 입력기는 조합 중 표시를 사용하지 않고, 키를 누를 때마다 "앞 글자를 지우고 새 음절을 넣으라"는 신호를 보내는 경우가 있습니다. 여기서 두 가지 문제가 겹쳤습니다.

1. **winit**(맥 입력을 앱에 전달하는 라이브러리): 새 음절을 시작하는 자음(예: "한글"의 ㄱ)이 버려졌습니다. 이후 "ㄱ을 지우고 '그'를 넣으라"는 신호가 오면 앱은 ㄱ 대신 "한"을 지웠고, 이것이 덮어쓰기의 원인이었습니다. 한글은 항상 입력기 신호로 전달하도록 수정했습니다 (`patches/winit.patch`).
2. **GridCraft**: 셀을 선택만 한 상태에서 한글을 입력하면, 한 글자가 완성되는 순간 편집창으로 넘어가면서 입력기가 끊어졌습니다. 이제 조합이 끝날 때까지 그리드가 입력을 유지하다가 엔터·스페이스·백스페이스 등의 키에서 편집창으로 넘깁니다 (`patches/gridcraft.patch`).

`patches/gridcraft-tests.patch`는 이 동작을 확인하는 GridCraft 테스트이며, 앱 빌드에는 사용하지 않습니다.

## 직접 빌드하기

Apple Silicon 맥의 터미널에서 다음을 실행합니다.

```sh
git clone https://github.com/132wsa-dev/gridcraft-hangul.git
cd gridcraft-hangul
bash build.sh            # 최신 정식 버전
bash build.sh v0.20.0    # 특정 버전
```

필요한 개발 도구(Xcode 명령줄 도구, Rust)가 없으면 스크립트가 설치를 안내합니다. 결과물은 `dist/` 폴더에 생성됩니다.

## 문제 제보

한글 입력에 여전히 문제가 있으면 터미널에서 진단 기록을 남겨 Issues에 첨부해 주시기 바랍니다.

```sh
GRIDCRAFT_IME_LOG=1 "/Applications/GridCraft Hangul.app/Contents/MacOS/GridCraft" 2> ~/Desktop/gridcraft-ime-log.txt
```

입력한 글자와 누른 키 이름만 기록됩니다.

## 라이선스

GridCraft는 MIT 또는 Apache-2.0, winit은 Apache-2.0 라이선스입니다. 이 저장소의 수정 사항과 스크립트도 같은 조건(MIT 또는 Apache-2.0)으로 배포합니다. 자세한 내용은 `LICENSE-MIT`, `LICENSE-APACHE`를 참고하시기 바랍니다. 빌드된 앱에는 GridCraft의 NOTICE·ATTRIBUTION과 winit 라이선스가 함께 포함되어 있습니다.

---

**English:** Unofficial macOS build of [GridCraft](https://github.com/storytold/gridcraft) that fixes Korean (Hangul) input, where each syllable overwrote the one before. A GitHub Actions workflow applies `patches/` to each new upstream stable release and publishes an Apple Silicon build under Releases. Not affiliated with the GridCraft or ArtCraft developers.
