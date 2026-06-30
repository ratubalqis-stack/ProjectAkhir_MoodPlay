#!/bin/bash
# Download dan install Flutter
git clone https://github.com/flutter/flutter.git -b stable
export PATH="$PATH:`pwd`/flutter/bin"
flutter doctor
# Build web
flutter build web --release