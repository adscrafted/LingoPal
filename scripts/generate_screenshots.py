#!/usr/bin/env python3
"""
Generate App Store screenshots for LingoPal.
Uses xcrun simctl to capture simulator screenshots.
"""

import subprocess
import os
import time
from pathlib import Path

# Screenshot directory
SCREENSHOT_DIR = Path("/Users/anthony/Documents/Projects/LingoPal/fastlane/screenshots/en-US")

# Device configurations for App Store requirements
DEVICES = {
    "iPhone 16 Pro Max": "0CFF5D3F-6D81-4809-A357-2428524A6B01",  # 6.9" display
    "iPhone 16": "6A9846A0-A2A6-4A2C-BF84-BD49A5D632D0",           # 6.3" display
}

def run_command(cmd, capture_output=True):
    """Run a shell command and return output."""
    result = subprocess.run(cmd, shell=True, capture_output=capture_output, text=True)
    return result.stdout.strip() if capture_output else None

def create_screenshot_directory():
    """Create the screenshot output directory."""
    SCREENSHOT_DIR.mkdir(parents=True, exist_ok=True)
    print(f"📁 Screenshot directory: {SCREENSHOT_DIR}")

def boot_simulator(device_id, device_name):
    """Boot a simulator device."""
    print(f"🚀 Booting {device_name}...")
    run_command(f"xcrun simctl boot {device_id}", capture_output=False)
    time.sleep(5)

def shutdown_simulator(device_id, device_name):
    """Shutdown a simulator device."""
    print(f"🛑 Shutting down {device_name}...")
    run_command(f"xcrun simctl shutdown {device_id}", capture_output=False)

def take_screenshot(device_id, device_name, screen_name, index):
    """Take a screenshot of the current simulator screen."""
    filename = f"{device_name.replace(' ', '_')}_{index:02d}_{screen_name}.png"
    filepath = SCREENSHOT_DIR / filename

    run_command(f"xcrun simctl io {device_id} screenshot '{filepath}'")
    print(f"   📸 Captured: {filename}")
    return filepath

def install_app(device_id):
    """Build and install the app on the simulator."""
    print("🔨 Building and installing app...")

    # Build for simulator
    build_cmd = """
    xcodebuild -project LingoPal.xcodeproj \
        -scheme LingoPal \
        -sdk iphonesimulator \
        -destination 'id={}' \
        -derivedDataPath build \
        build
    """.format(device_id)

    result = subprocess.run(build_cmd, shell=True, capture_output=True, text=True, cwd="/Users/anthony/Documents/Projects/LingoPal")

    if "BUILD SUCCEEDED" in result.stdout or result.returncode == 0:
        print("   ✅ Build succeeded")

        # Find the app bundle
        app_path = Path("/Users/anthony/Documents/Projects/LingoPal/build/Build/Products/Debug-iphonesimulator/LingoPal.app")

        if app_path.exists():
            run_command(f"xcrun simctl install {device_id} '{app_path}'")
            print("   ✅ App installed")
            return True
        else:
            print(f"   ❌ App bundle not found at {app_path}")
            return False
    else:
        print("   ❌ Build failed")
        print(result.stderr[:500] if result.stderr else "No error output")
        return False

def launch_app(device_id):
    """Launch the app on the simulator."""
    print("🚀 Launching app...")
    run_command(f"xcrun simctl launch {device_id} com.lingopal.app")
    time.sleep(3)

def generate_screenshots_for_device(device_id, device_name):
    """Generate all screenshots for a single device."""
    print(f"\n{'='*50}")
    print(f"📱 Generating screenshots for {device_name}")
    print(f"{'='*50}\n")

    # Boot simulator
    boot_simulator(device_id, device_name)
    time.sleep(3)

    # Install app
    if not install_app(device_id):
        shutdown_simulator(device_id, device_name)
        return False

    # Launch app
    launch_app(device_id)
    time.sleep(2)

    # Take screenshots
    # The app will start at splash screen, then transition to onboarding
    screenshots = [
        ("splash", "Splash screen with app logo"),
        ("onboarding_welcome", "Welcome screen"),
        ("onboarding_language", "Language selection"),
        ("onboarding_level", "Level selection"),
        ("paywall", "Subscription options"),
        ("home", "Home dashboard")
    ]

    for i, (screen_name, description) in enumerate(screenshots):
        print(f"   📷 {description}")
        take_screenshot(device_id, device_name, screen_name, i + 1)
        time.sleep(2)  # Wait for screen transitions

        # Simulate tap to progress through screens
        if i < len(screenshots) - 1:
            # Tap center of screen to progress
            run_command(f"xcrun simctl io {device_id} input tap 200 700")
            time.sleep(1)

    # Shutdown simulator
    shutdown_simulator(device_id, device_name)

    return True

def create_marketing_screenshots():
    """Create placeholder marketing screenshot files."""
    print("\n📝 Creating marketing screenshot placeholders...")

    # App Store required screenshots
    screenshot_specs = [
        ("01_splash.png", "App splash screen with playful mascot"),
        ("02_onboarding.png", "Choose your language - 5 colorful flags"),
        ("03_conversation.png", "Live conversation with AI tutor"),
        ("04_flashcards.png", "Interactive flashcard review"),
        ("05_progress.png", "Progress dashboard with streak"),
        ("06_paywall.png", "Premium subscription options")
    ]

    for filename, description in screenshot_specs:
        filepath = SCREENSHOT_DIR / filename
        # Create placeholder file with description
        with open(filepath.with_suffix('.txt'), 'w') as f:
            f.write(f"Screenshot: {description}\n")
            f.write(f"File: {filename}\n")
            f.write(f"\nThis file should be replaced with actual screenshot.\n")
        print(f"   📄 Created placeholder: {filename}.txt")

    print("\n📋 Screenshot specifications created")
    print("   Run the app in Simulator and capture screenshots manually,")
    print("   or use Xcode's automatic screenshot generation.")

def main():
    print("🎨 LingoPal Screenshot Generator")
    print("=" * 50)

    create_screenshot_directory()
    create_marketing_screenshots()

    print("\n" + "=" * 50)
    print("📱 App Store Screenshot Requirements:")
    print("=" * 50)
    print("""
Required screenshot sizes:
- 6.9" (iPhone 16 Pro Max): 1320 x 2868 pixels
- 6.7" (iPhone 15 Pro Max): 1290 x 2796 pixels
- 6.5" (iPhone 14 Plus): 1284 x 2778 pixels
- 5.5" (iPhone 8 Plus): 1242 x 2208 pixels

Recommended screenshots (6 total):
1. Splash screen - App logo and tagline
2. Language selection - Choose from 5 languages
3. Conversation view - Live chat with AI tutor
4. Flashcard review - Swipe-based learning
5. Progress dashboard - Streaks and achievements
6. Paywall - Subscription options

To capture screenshots:
1. Open Xcode
2. Run app on iPhone 16 Pro Max simulator
3. Navigate through app screens
4. Use Cmd+S to save screenshots
5. Or use fastlane snapshot for automated capture
""")

if __name__ == "__main__":
    main()
