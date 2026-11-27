#!/bin/bash
# Arguments:
# $1 = path to the repo
# $2 = flavor
# $3 = main file name
# $4 = build name
# $5 = build number

# Check if the first argument (path to repo) is provided
if [ -z "$1" ]; then
  echo "Error: Path to the Flutter project is required." >&2
  exit 1
fi

# Navigate to the Flutter project directory
echo "Navigating to project directory: $1"
cd "$1" || { echo "Error: Directory $1 not found."; exit 1; }

# Verify that pubspec.yaml exists
if [ ! -f "pubspec.yaml" ]; then
  echo "Error: No pubspec.yaml file found in the directory $1." >&2
  exit 1
fi

# Run `flutter pub get`
echo "Running flutter pub get..."
flutter pub get

# Build APK
echo "Building APK..."
echo "Flavor: $2"
echo "Main file: $3"
echo "Build name: $4"
echo "Build number: $5"

flutter build apk --release --flavor "$2" -t "lib/$3" --build-name "$4" --build-number "$5" --split-per-abi