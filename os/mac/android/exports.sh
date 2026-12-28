#!/usr/bin/env sh

# Android SDK for React Native builds. Android Studio is not necessary.
export ANDROID_HOME="$HOME/Library/Android/sdk"
export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/emulator:$ANDROID_HOME/platform-tools:$PATH"

# JDK from mise (java = "zulu-17"). mise shims do not set JAVA_HOME, so set it to the fixed
# major-version symlink. In a project that pins a different JDK, `mise activate` replaces it.
if [ -z "$JAVA_HOME" ] && [ -d "${MISE_DATA_DIR:-$HOME/.local/share/mise}/installs/java/zulu-17" ]; then
    export JAVA_HOME="${MISE_DATA_DIR:-$HOME/.local/share/mise}/installs/java/zulu-17"
fi
