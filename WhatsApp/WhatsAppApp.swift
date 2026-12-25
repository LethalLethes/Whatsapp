import SwiftUI
import WebKit
import UIKit

@main
struct WhatsAppApp: App {
    var body: some Scene {
        WindowGroup {
            WhatsAppRootView()
                .preferredColorScheme(.dark)
        }
    }
}

struct WhatsAppRootView: View {
    @State private var reloadID = UUID()

    private func clearSession() {
        let store = WKWebsiteDataStore.default()
        store.removeData(
            ofTypes: WKWebsiteDataStore.allWebsiteDataTypes(),
            modifiedSince: Date.distantPast
        ) {
            DispatchQueue.main.async {
                reloadID = UUID()
            }
        }
    }

    var body: some View {
        TabView {
            WhatsAppBrowserScreen(reloadID: $reloadID)
                .tabItem {
                    Label("Chats", systemImage: "message.fill")
                }

            SettingsView(
                reload: { reloadID = UUID() },
                clearSession: clearSession
            )
            .tabItem {
                Label("Settings", systemImage: "gearshape.fill")
            }
        }
        .tint(Color(red: 0.13, green: 0.78, blue: 0.38))
    }
}

struct WhatsAppBrowserScreen: View {
    @Binding var reloadID: UUID
    @State private var webView: WKWebView?
    @State private var isLoading = true
    @State private var loadError: String?

    var body: some View {
        NavigationStack {
            ZStack {
                WhatsAppWebView(
                    reloadID: reloadID,
                    webView: $webView,
                    isLoading: $isLoading,
                    loadError: $loadError
                )
                .ignoresSafeArea(edges: .bottom)

                if let loadError {
                    VStack(spacing: 14) {
                        Image(systemName: "wifi.exclamationmark")
                            .font(.system(size: 38))
                            .foregroundStyle(.secondary)
                        Text("WhatsApp Web could not load")
                            .font(.headline)
                        Text(loadError)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                        Button {
                            self.loadError = nil
                            reloadID = UUID()
                        } label: {
                            Label("Try again", systemImage: "arrow.clockwise")
                                .fontWeight(.semibold)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Color(red: 0.13, green: 0.78, blue: 0.38))
                    }
                    .padding(24)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(.regularMaterial)
                }
            }
            .navigationTitle("WhatsApp")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 8) {
                        Text("WhatsApp")
                            .font(.headline)
                        if isLoading {
                            ProgressView()
                                .controlSize(.small)
                        }
                    }
                }

                ToolbarItemGroup(placement: .bottomBar) {
                    Button {
                        webView?.goBack()
                    } label: {
                        Image(systemName: "chevron.left")
                    }
                    .disabled(!(webView?.canGoBack ?? false))
                    .accessibilityLabel("Back")

                    Button {
                        webView?.goForward()
                    } label: {
                        Image(systemName: "chevron.right")
                    }
                    .disabled(!(webView?.canGoForward ?? false))
                    .accessibilityLabel("Forward")

                    Spacer()

                    Button {
                        loadError = nil
                        reloadID = UUID()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .accessibilityLabel("Reload WhatsApp")
                }
            }
        }
    }
}

struct WhatsAppWebView: UIViewRepresentable {
    let reloadID: UUID
    @Binding var webView: WKWebView?
    @Binding var isLoading: Bool
    @Binding var loadError: String?

    func makeCoordinator() -> Coordinator {
        Coordinator(
            lastReloadID: reloadID,
            onLoading: { value in isLoading = value },
            onError: { value in loadError = value }
        )
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        config.defaultWebpagePreferences.preferredContentMode = .desktop

        let view = WKWebView(frame: .zero, configuration: config)
        view.navigationDelegate = context.coordinator
        view.uiDelegate = context.coordinator
        view.allowsBackForwardNavigationGestures = true
        view.scrollView.keyboardDismissMode = .interactive
        view.scrollView.contentInsetAdjustmentBehavior = .never
        view.customUserAgent = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"

        webView = view
        view.load(URLRequest(url: URL(string: "https://web.whatsapp.com/")!))
        return view
    }

    func updateUIView(_ view: WKWebView, context: Context) {
        context.coordinator.onLoading = { value in isLoading = value }
        context.coordinator.onError = { value in loadError = value }

        guard context.coordinator.lastReloadID != reloadID else { return }
        context.coordinator.lastReloadID = reloadID
        loadError = nil
        view.load(URLRequest(url: URL(string: "https://web.whatsapp.com/")!))
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        var lastReloadID: UUID
        var onLoading: (Bool) -> Void
        var onError: (String?) -> Void

        init(
            lastReloadID: UUID,
            onLoading: @escaping (Bool) -> Void,
            onError: @escaping (String?) -> Void
        ) {
            self.lastReloadID = lastReloadID
            self.onLoading = onLoading
            self.onError = onError
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            onLoading(true)
            onError(nil)
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            onLoading(false)
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            handle(error)
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            handle(error)
        }

        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            onLoading(false)
            onError("The web content process stopped. Reload the page to continue.")
        }

        private func handle(_ error: Error) {
            let nsError = error as NSError
            if nsError.code == NSURLErrorCancelled { return }
            onLoading(false)
            onError(error.localizedDescription)
        }

        func webView(
            _ webView: WKWebView,
            createWebViewWith configuration: WKWebViewConfiguration,
            for navigationAction: WKNavigationAction,
            windowFeatures: WKWindowFeatures
        ) -> WKWebView? {
            guard navigationAction.targetFrame == nil else { return nil }
            webView.load(navigationAction.request)
            return nil
        }
    }
}

struct SettingsView: View {
    let reload: () -> Void
    let clearSession: () -> Void
    @State private var showingClearConfirmation = false

    var body: some View {
        NavigationStack {
            List {
                Section("Pairing") {
                    Label("Link this iPhone as a companion device", systemImage: "qrcode")
                        .font(.subheadline)
                    Text("Open WhatsApp on your main phone → Settings → Linked Devices → Link a Device, then scan the QR code shown in the Chats tab.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("Session") {
                    Button(action: reload) {
                        Label("Reload WhatsApp Web", systemImage: "arrow.clockwise")
                    }

                    Button(role: .destructive) {
                        showingClearConfirmation = true
                    } label: {
                        Label("Clear login session", systemImage: "trash")
                    }

                    Text("Your login session is stored in this app's persistent WebKit website data. Clearing it signs you out.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("Build") {
                    LabeledContent("Device architecture", value: "arm64")
                    LabeledContent("Minimum iOS", value: "16.0")
                    LabeledContent("Voice/video calls", value: "Not included")
                }

                Section("About") {
                    Text("This app displays the official WhatsApp Web service inside WKWebView. Messages, chat sync, QR pairing and supported media are provided by WhatsApp Web. Compatibility and available features depend on WhatsApp and iOS WebKit.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Settings")
            .confirmationDialog(
                "Clear the WhatsApp login session?",
                isPresented: $showingClearConfirmation,
                titleVisibility: .visible
            ) {
                Button("Clear session", role: .destructive, action: clearSession)
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("You will need to link this iPhone again by scanning a new QR code.")
            }
        }
    }
}
