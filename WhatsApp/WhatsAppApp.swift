import SwiftUI

@main
struct WhatsAppApp: App {
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .preferredColorScheme(.dark)
        }
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            ChatsView()
                .tabItem { Label("Chats", systemImage: "bubble.left.and.bubble.right.fill") }
            LinkDeviceView()
                .tabItem { Label("Link device", systemImage: "qrcode.viewfinder") }
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
        }
        .tint(.green)
    }
}

struct ChatsView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView(
                "No chats yet",
                systemImage: "bubble.left.and.bubble.right",
                description: Text("Link this device to your WhatsApp account to get started.")
            )
            .navigationTitle("WhatsApp")
        }
    }
}

struct LinkDeviceView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 22) {
                Image(systemName: "qrcode.viewfinder")
                    .font(.system(size: 76, weight: .light))
                    .foregroundStyle(.green)
                Text("Link a device")
                    .font(.title2.bold())
                Text("QR pairing is not implemented in this starter build. The WhatsApp linked-device protocol and secure session handling must be added before pairing can work.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
                Text("Starter UI only")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(.green.opacity(0.15), in: Capsule())
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding()
            .navigationTitle("Link device")
        }
    }
}

struct SettingsView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Appearance") {
                    Label("Dark mode", systemImage: "moon.fill")
                    Text("The app currently uses the system dark appearance.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Section("About") {
                    LabeledContent("Version", value: "0.1.0")
                    LabeledContent("Status", value: "UI prototype")
                }
            }
            .navigationTitle("Settings")
        }
    }
}
