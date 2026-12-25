# WhatsApp for iOS

A SwiftUI iPhone app that embeds WhatsApp Web in a persistent WKWebView session.

## Build a physical-device IPA

1. Open the **Actions** tab.
2. Select **Build iOS IPA** → **Run workflow**.
3. Download the **WhatsApp-unsigned-IPA** artifact after the workflow completes.
4. Sign the unsigned IPA with your own certificate and provisioning profile before installing it.

The workflow targets a physical iOS device and builds the **arm64** slice, which runs on A13/arm64e-capable devices such as iPhone SE (2020).

## Pairing

1. Install the signed app.
2. Open the WhatsApp tab and wait for https://web.whatsapp.com/.
3. If a QR code appears, on your primary phone open WhatsApp → Settings → Linked Devices → Link a Device and scan it.
4. The session is stored in WKWebView's persistent default website data store.

## Scope and limitations

This is a WebKit wrapper around the official WhatsApp Web website, not an independent implementation of WhatsApp's private linked-device protocol. Chat sync, messages and supported media are supplied by WhatsApp Web and depend on WhatsApp allowing the current iOS/WebKit environment. Voice/video calling is not included. A successful build does not guarantee that WhatsApp Web will permit pairing or every feature inside WKWebView.
