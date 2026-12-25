import SwiftUI
import WebKit
import UIKit

@main
struct WhatsAppApp: App {
    var body: some Scene {
        WindowGroup {
            WhatsAppRootView().preferredColorScheme(.dark)
        }
    }
}

struct WhatsAppRootView: View {
    @State private var reloadID = UUID()

    var body: some View {
        TabView {
            WhatsAppBrowserScreen(reloadID: $reloadID)
                .tabItem { Label("WhatsApp", systemImage: "message.fill") }
            SettingsView(reload: { reloadID = UUID() })
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
        }
        .tint(Color(red: 0.13, green: 0.78, blue: 0.38))
    }
}

struct WhatsAppBrowserScreen: View {
    @Binding var reloadID: UUID

    var body: some View {
        NavigationStack {
            WhatsAppWebView(reloadID: reloadID)
                .ignoresSafeArea(edges: .bottom)
                .navigationTitle("WhatsApp")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button { reloadID = UUID() } label: {
                            Image(systemName: "arrow.clockwise")
                        }
                        .accessibilityLabel("Reload WhatsApp Web")
                    }
                }
        }
    }
}

struct WhatsAppWebView: UIViewRepresentable {
    let reloadID: UUID

    func makeCoordinator() -> Coordinator { Coordinator(lastReloadID: reloadID) }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        config.defaultWebpagePreferences.preferredContentMode = .desktop

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.keyboardDismissMode = .interactive
        webView.customUserAgent = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"
        webView.load(URLRequest(url: URL(string: "https://web.whatsapp.com/")!))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        guard context.coordinator.lastReloadID != reloadID else { return }
        context.coordinator.lastReloadID = reloadID
        webView.load(URLRequest(url: URL(string: "https://web.whatsapp.com/")!))
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        var lastReloadID: UUID

        init(lastReloadID: UUID) { self.lastReloadID = lastReloadID }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            print("WhatsApp Web navigation failed: \(error.localizedDescription)")
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            print("WhatsApp Web load failed: \(error.localizedDescription)")
        }

        func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                     for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            guard navigationAction.targetFrame == nil else { return nil }
            webView.load(navigationAction.request)
            return nil
        }
    }
}

struct SettingsView: View {
    let reload: () -> Void

    var body: some View {
        NavigationStack {
            List {
                Section("Pairing") {
                    Text("Open the WhatsApp tab. If a QR code appears, scan it from your primary phone: WhatsApp → Settings → Linked Devices → Link a Device.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Section("Session") {
                    Button(action: reload) {
                        Label("Reload WhatsApp Web", systemImage: "arrow.clockwise")
                    }
                    Text("The login session uses WebKit's persistent website data store on this iPhone.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Section("Build") {
                    LabeledContent("Architecture", value: "arm64")
                    LabeledContent("Minimum iOS", value: "16.0")
                    LabeledContent("Voice/video calls", value: "Not included")
                }
                Section("Implementation") {
                    Text("This app embeds the official WhatsApp Web website. Pairing, chats, messaging and supported media depend on WhatsApp Web compatibility with iOS WebKit; this app does not implement WhatsApp's private linked-device protocol.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Settings")
        }
    }
}
