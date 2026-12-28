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
SDKMANAGER="$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager"
AVD_NAME="Medium_Phone_API_36"
SYSTEM_IMAGE="system-images;android-36;google_apis;arm64-v8a"
export ANDROID_HOME JAVA_HOME

if [ ! -d "$JAVA_HOME" ]; then
    warning "JDK 17 not found at $JAVA_HOME (mise install java). Skipping Android setup."
    exit 0
fi

# An old setup linked cmdline-tools/latest to the Homebrew folder. Remove only that link,
# so that sdkmanager does not write into the Homebrew folder.
if [ -L "$ANDROID_HOME/cmdline-tools/latest" ]; then
    info "Removing old symlink $ANDROID_HOME/cmdline-tools/latest"
    rm "$ANDROID_HOME/cmdline-tools/latest"
fi

# The Homebrew sdkmanager installs a copy of cmdline-tools into the SDK. After that, the SDK uses its own copy.
if [ ! -x "$SDKMANAGER" ]; then
    if ! command -v sdkmanager >/dev/null 2>&1; then
        warning "sdkmanager not found (brew install --cask android-commandlinetools). Skipping Android setup."
        exit 0
    fi
    info "Installing cmdline-tools into $ANDROID_HOME"
    mkdir -p "$ANDROID_HOME"
    yes | sdkmanager --sdk_root="$ANDROID_HOME" --licenses >/dev/null
    sdkmanager --sdk_root="$ANDROID_HOME" "cmdline-tools;latest"
fi
export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/emulator:$PATH"

info "Accepting Android licenses and installing SDK packages"
yes | sdkmanager --licenses >/dev/null
sdkmanager \
    "emulator" \
    "platform-tools" \
    "platforms;android-36" \
    "build-tools;36.0.0" \
    "$SYSTEM_IMAGE"

if emulator -list-avds | grep -q "^${AVD_NAME}$"; then
    success "AVD already exists: $AVD_NAME"
else
    echo no | avdmanager create avd -n "$AVD_NAME" -k "$SYSTEM_IMAGE" -d "medium_phone"
    success "Created AVD: $AVD_NAME"
fi
