#!/usr/bin/env sh
#
# Set up the Android SDK and a default emulator for React Native builds.
# Android Studio is not necessary. Start the emulator with: emulator -avd <name>

set -e

[ "$(uname -s)" != "Darwin" ] && exit 0

DOTFILES_ROOT=$(pwd -P)
# shellcheck source=../../../scripts/tools
. "$DOTFILES_ROOT/scripts/tools"

ANDROID_HOME="$HOME/Library/Android/sdk"
JAVA_HOME="${MISE_DATA_DIR:-$HOME/.local/share/mise}/installs/java/zulu-17"
AVD_NAME="Medium_Phone_API_36"
SYSTEM_IMAGE="system-images/android-36/google_apis/arm64-v8a"
export ANDROID_HOME JAVA_HOME

if ! command -v android >/dev/null 2>&1; then
    warning "android CLI not found (brew install --cask android-commandlinetools). Skipping Android setup."
    exit 0
fi

# An old setup linked cmdline-tools/latest to the Homebrew folder. Remove only that link,
# so that the install does not write into the Homebrew folder.
if [ -L "$ANDROID_HOME/cmdline-tools/latest" ]; then
    info "Removing old symlink $ANDROID_HOME/cmdline-tools/latest"
    rm "$ANDROID_HOME/cmdline-tools/latest"
fi

info "Installing Android SDK packages"
mkdir -p "$ANDROID_HOME"
set -- \
    "cmdline-tools/latest" \
    "emulator" \
    "platform-tools" \
    "platforms/android-36" \
    "build-tools/36.0.0" \
    "$SYSTEM_IMAGE"
android --sdk="$ANDROID_HOME" sdk install --no-downgrade "$@"

# The android CLI can return 0 when a package is not installed, so check each folder.
for package in "$@"; do
    [ -d "$ANDROID_HOME/$package" ] || fail "Android SDK package not installed: $package"
done

if "$ANDROID_HOME/emulator/emulator" -list-avds | grep -q "^${AVD_NAME}$"; then
    success "AVD already exists: $AVD_NAME"
    exit 0
fi

# avdmanager needs a JDK. In a first bootstrap, the JDK is possibly not installed yet.
if [ ! -d "$JAVA_HOME" ]; then
    warning "JDK 17 not found at $JAVA_HOME. Skipping the emulator. Run bootstrap again to create it."
    exit 0
fi

echo no | "$ANDROID_HOME/cmdline-tools/latest/bin/avdmanager" create avd \
    -n "$AVD_NAME" -k "$(echo "$SYSTEM_IMAGE" | tr '/' ';')" -d "medium_phone"
success "Created AVD: $AVD_NAME"
