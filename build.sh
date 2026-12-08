#!/bin/bash
# GridCraft 한글 입력 수정판 빌드 (맥, Apple Silicon)
#
# 공식 GridCraft 소스와, GridCraft가 쓰는 winit(맥 입력을 앱에 넘기는 라이브러리)을 받아
# patches/ 의 수정을 적용하고 "GridCraft Hangul.app" 을 만듭니다.
#
#   bash build.sh            # 최신 정식 버전
#   bash build.sh v0.20.0    # 특정 버전(태그)이나 커밋
#
# 결과: dist/GridCraft-Hangul-<버전>-macos-arm64.zip
# 소스와 빌드 캐시는 $WORK(기본 ~/gridcraft-hangul)에 둡니다. 다시 실행하면 바뀐 부분만 빌드해요.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
WORK="${WORK:-$HOME/gridcraft-hangul}"
DIST="$HERE/dist"
SRC="$WORK/src"
WINIT="$WORK/winit"
GRIDCRAFT_REPO=https://github.com/storytold/gridcraft.git
WINIT_REPO=https://github.com/storytold/winit.git
# The commits patches/ were made against: their files let a patch merge into newer code.
GRIDCRAFT_BASE=44e40fd606f821a810d902dae104b74cb99406e0
WINIT_BASE=a517b3846ee8457d84ee4975110bfda6797c44dc

step() { printf '\n==> %s\n' "$*"; }
fail() { printf '\n[오류] %s\n' "$*" >&2; exit 1; }

[ "$(uname -s)" = "Darwin" ] || fail "맥에서 실행하는 스크립트예요."
[ "$(uname -m)" = "arm64" ] || fail "Apple Silicon(M1 이후) 맥용이에요."
mkdir -p "$WORK" "$DIST"

# 개발 도구 ---------------------------------------------------------------------------------------
if ! xcode-select -p >/dev/null 2>&1; then
  step "개발 도구(Xcode 명령줄 도구) 설치 창을 띄웁니다."
  xcode-select --install || true
  fail "설치 창에서 '설치'를 눌러 끝낸 뒤, 이 스크립트를 다시 실행해 주세요."
fi
if ! command -v cargo >/dev/null 2>&1 && [ -f "$HOME/.cargo/env" ]; then
  . "$HOME/.cargo/env"
fi
if ! command -v cargo >/dev/null 2>&1; then
  step "Rust를 설치합니다 (사용자 폴더 ~/.cargo, ~/.rustup 에만 설치돼요)."
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal
  . "$HOME/.cargo/env"
elif command -v rustup >/dev/null 2>&1; then
  rustup update stable --no-self-update >/dev/null
fi

# 버전 고르기 -------------------------------------------------------------------------------------
REF="${1:-}"
if [ -z "$REF" ]; then
  REF="$(git ls-remote --tags --refs "$GRIDCRAFT_REPO" 'v*' | awk '{print $2}' | sed 's#refs/tags/##' \
    | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -1)"
  [ -n "$REF" ] || fail "GridCraft 정식 버전을 찾지 못했어요."
fi
step "GridCraft $REF 을 받습니다."

# checkout REPO URL DIR REF BASE: REF's files in DIR, with BASE's for a three-way merge.
checkout() {
  local url="$1" dir="$2" ref="$3" base="$4"
  if [ ! -d "$dir/.git" ]; then
    git init -q "$dir"
    git -C "$dir" remote add origin "$url"
  fi
  git -C "$dir" fetch -q --depth 1 origin "$base"
  if git -C "$dir" ls-remote --exit-code --tags origin "refs/tags/$ref" >/dev/null 2>&1; then
    git -C "$dir" fetch -q --depth 1 origin "refs/tags/$ref"
  else
    git -C "$dir" fetch -q --depth 1 origin "$ref"
  fi
  git -C "$dir" checkout -q --force FETCH_HEAD
  git -C "$dir" clean -fdq
}

# apply_patch DIR PATCH NAME: a three-way merge, so code that moved around it doesn't stop it.
apply_patch() {
  local dir="$1" patch="$2" name="$3"
  if ! git -C "$dir" apply -3 "$patch"; then
    git -C "$dir" diff --name-only --diff-filter=U >&2 || true
    fail "$name 수정이 이 버전의 코드와 맞지 않아요. patches/ 를 이 버전에 맞게 고쳐야 해요."
  fi
}

checkout "$GRIDCRAFT_REPO" "$SRC" "$REF" "$GRIDCRAFT_BASE"
apply_patch "$SRC" "$HERE/patches/gridcraft.patch" "GridCraft"

WINIT_LINE='^winit = { git = "https://github.com/storytold/winit.git", rev = "\([0-9a-f]*\)" }$'
WINIT_REV="$(sed -n "s#$WINIT_LINE#\1#p" "$SRC/Cargo.toml")"
[ -n "$WINIT_REV" ] || fail "이 버전은 winit을 가져오는 방식이 달라서 수정을 적용할 수 없어요."
step "winit $WINIT_REV 을 받습니다."
checkout "$WINIT_REPO" "$WINIT" "$WINIT_REV" "$WINIT_BASE"
apply_patch "$WINIT" "$HERE/patches/winit.patch" "winit"
# GridCraft가 고친 winit을 쓰게 합니다.
sed -i '' "s#$WINIT_LINE#winit = { path = \"../winit\" }#" "$SRC/Cargo.toml"
grep -q '^winit = { path = "../winit" }' "$SRC/Cargo.toml" || fail "고친 winit을 연결하지 못했어요."

# 빌드 --------------------------------------------------------------------------------------------
step "빌드합니다. 처음에는 20~40분 걸리고, 다음부터는 바뀐 부분만 빌드해요."
COMMIT="$(git -C "$SRC" rev-parse HEAD)"
(
  cd "$SRC"
  export MACOSX_DEPLOYMENT_TARGET=11.0
  export GRIDCRAFT_BUILD_SHA="$COMMIT"
  cargo build --release -p gridcraft
)

# 앱 만들기 ---------------------------------------------------------------------------------------
VERSION="$(awk '/^\[/ { p = ($0 == "[workspace.package]"); next } p && $1 == "version" { gsub(/[" ]/, "", $3); print $3; exit }' "$SRC/Cargo.toml")"
STAGE="$WORK/stage"
APP="$STAGE/GridCraft Hangul.app"
step "GridCraft Hangul.app ($VERSION) 을 만듭니다."
rm -rf "$STAGE"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$SRC/target/release/gridcraft" "$APP/Contents/MacOS/GridCraft"
cp "$SRC/assets/app-icon/gridcraft.icns" "$APP/Contents/Resources/GridCraft.icns"
cp "$SRC/NOTICE" "$SRC/ATTRIBUTION.md" "$SRC/LICENSE-MIT" "$SRC/LICENSE-APACHE" "$APP/Contents/Resources/"
cp "$WINIT/LICENSE" "$APP/Contents/Resources/LICENSE-winit"
PLIST="$APP/Contents/Info.plist"
sed -e "s/@VERSION@/$VERSION+hangul/g" -e "s/@SHORT_VERSION@/$VERSION/g" -e "s/@BUILD_SHA@/$COMMIT/g" \
  "$SRC/packaging/macos/Info.plist.in" > "$PLIST"
# 공식 GridCraft와 섞이지 않게 이름과 식별자를 따로 둡니다.
plutil -replace CFBundleIdentifier -string "io.github.gridcraft-hangul" "$PLIST"
plutil -replace CFBundleName -string "GridCraft Hangul" "$PLIST"
plutil -replace CFBundleDisplayName -string "GridCraft 한글" "$PLIST"
plutil -lint "$PLIST" >/dev/null
printf 'APPL????' > "$APP/Contents/PkgInfo"
ENT="$SRC/packaging/macos/entitlements.plist"
codesign --force --sign - --options runtime --timestamp=none --entitlements "$ENT" "$APP/Contents/MacOS/GridCraft"
codesign --force --sign - --options runtime --timestamp=none --entitlements "$ENT" "$APP"
codesign --verify --strict --deep "$APP"

ZIP="$DIST/GridCraft-Hangul-$VERSION-macos-arm64.zip"
rm -f "$ZIP"
ditto -c -k --keepParent "$APP" "$ZIP"
printf '%s\n' "$VERSION" > "$DIST/VERSION"
printf '%s\n' "$COMMIT" > "$DIST/GRIDCRAFT_COMMIT"

step "완료: $ZIP"
if [ -z "${CI:-}" ]; then
  echo "압축을 풀어 나온 앱을 응용 프로그램 폴더로 옮겨 쓰면 돼요."
  open -R "$ZIP"
fi
