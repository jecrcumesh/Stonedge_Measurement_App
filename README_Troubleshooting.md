# Stonedge Measurement App - Troubleshooting Guide

## iPhone App Closes After USB Is Disconnected

### Symptoms

-   App runs while connected to the Mac.
-   App immediately closes after the USB cable is disconnected.
-   `flutter run`, `flutter run --release`, or Xcode **Run** appears to
    succeed, but the app will not stay open.

### Root Cause

The app is installed with an Apple Development certificate that has
**not yet been trusted** on the iPhone.

------------------------------------------------------------------------

## Installation Procedure

### 1. Clean the project

``` bash
flutter clean
flutter pub get
```

### 2. Verify Flutter

``` bash
flutter doctor -v
```

### 3. List connected devices

``` bash
flutter devices
```

Example:

``` text
iPhone (2) • 00008150-001A15940261401C • ios
```

### 4. Install directly to the device

``` bash
flutter run --release -d "iPhone (2)"
```

or

``` bash
flutter run --release -d <DEVICE_ID>
```

------------------------------------------------------------------------

## Trust the Developer Certificate

On the iPhone:

**Settings → General → VPN & Device Management**

Select the developer profile (for example **Display Stonedge (Personal
Team)**).

Tap:

**Trust "Display Stonedge"**

Confirm the trust dialog.

After trusting the profile:

-   Disconnect the USB cable.
-   Launch **Stonedge Measurement** from the Home Screen.

------------------------------------------------------------------------

## Working Xcode Configuration

-   Automatically manage signing: Enabled
-   Team: Display Stonedge (Personal Team)
-   Provisioning Profile: Xcode Managed Profile
-   Signing Certificate: Apple Development
-   Bundle Identifier: `com.thestonedge.measurement`

------------------------------------------------------------------------

## Reinstallation Steps

If the problem returns:

1.  Delete the app from the iPhone.
2.  Run:

``` bash
flutter clean
flutter pub get
flutter run --release -d "iPhone (2)"
```

3.  Trust the developer profile again from:

**Settings → General → VPN & Device Management**

------------------------------------------------------------------------

## Common Warnings

### `TUIKeyplane.right.width == -1.5`

This is an Apple keyboard Auto Layout warning and can be ignored. It is
unrelated to the app.

------------------------------------------------------------------------

## Recommended Development Workflow

``` bash
flutter analyze
flutter run
```

For release testing:

``` bash
flutter clean
flutter pub get
flutter run --release -d "iPhone (2)"
```

------------------------------------------------------------------------

## Notes

-   If the Apple ID, Team, or provisioning profile changes, the
    developer profile may need to be trusted again.
-   A Release build should continue running after the USB cable is
    disconnected once the developer profile is trusted.
