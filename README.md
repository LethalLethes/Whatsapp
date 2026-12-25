# WhatsApp for iOS — starter

A SwiftUI starter project for a linked-device-style WhatsApp client.

## Build an iOS device IPA

1. Open the **Actions** tab in this repository.
2. Select **Build iOS IPA**.
3. Press **Run workflow**.
4. When the run finishes, open its Artifacts section and download **WhatsApp-unsigned-IPA**.
5. Sign the IPA with your own certificate and provisioning profile before installing it on an iPhone.

The workflow builds for a physical iOS device using the **arm64** architecture. This is the correct distributable architecture for an arm64e-capable A13 device.

## Current status

This commit provides the SwiftUI starter interface and an unsigned IPA build workflow. It is **not yet a working WhatsApp client**: QR pairing, the linked-device protocol, message synchronization, sending, media transfer, and secure session storage have not been implemented. The QR screen is currently a placeholder.

Voice and video calling are outside the initial scope.
