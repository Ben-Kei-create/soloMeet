import SwiftUI
import UIKit
import UserNotifications

struct SettingsView: View {
    @Environment(\.openURL) private var openURL
    @State private var notificationsEnabled = false
    @State private var authorizationStatus: UNAuthorizationStatus = .notDetermined
    @State private var showNotificationAlert = false
    @State private var showDeniedAlert = false
    @State private var isSyncingToggle = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("通知設定")
                            .font(.system(size: 18, weight: .bold, design: .default))
                            .padding(.horizontal, 16)

                        VStack(spacing: 12) {
                            Toggle(isOn: $notificationsEnabled) {
                                HStack(spacing: 12) {
                                    Image(systemName: "bell.fill")
                                        .font(.system(size: 16))
                                        .foregroundColor(SoloMeetColors.coffeeBrown)
                                        .frame(width: 24)

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("通知を有効化")
                                            .font(.system(size: 16, weight: .semibold, design: .default))

                                        Text("朝と夜にリマインダーを受け取ります")
                                            .font(.system(size: 12, weight: .regular, design: .default))
                                            .foregroundColor(.secondary)
                                    }
                                }
                            }
                            .onChange(of: notificationsEnabled) { _, newValue in
                                guard !isSyncingToggle else { return }
                                handleNotificationToggle(newValue)
                            }

                            Divider()

                            if notificationsEnabled {
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack {
                                        Text("朝の通知時刻")
                                            .font(.system(size: 14, weight: .semibold, design: .default))

                                        Spacer()

                                        Text("7:00")
                                            .font(.system(size: 14, weight: .regular, design: .default))
                                            .foregroundColor(.secondary)
                                    }

                                    HStack {
                                        Text("夜の通知時刻")
                                            .font(.system(size: 14, weight: .semibold, design: .default))

                                        Spacer()

                                        Text("18:00")
                                            .font(.system(size: 14, weight: .regular, design: .default))
                                            .foregroundColor(.secondary)
                                    }

                                    Button(action: {
                                        showNotificationAlert = true
                                    }) {
                                        HStack {
                                            Image(systemName: "checkmark.circle.fill")
                                                .font(.system(size: 14))
                                                .foregroundColor(.green)

                                            Text("通知設定を確認")
                                                .font(.system(size: 14, weight: .semibold, design: .default))

                                            Spacer()
                                        }
                                        .padding(12)
                                        .background(Color(.systemGray6))
                                        .cornerRadius(8)
                                    }
                                    .alert("通知設定", isPresented: $showNotificationAlert) {
                                        Button("確認") { }
                                    } message: {
                                        Text("朝7時と夜6時に、端末内のローカル通知が配信されます。")
                                    }
                                }
                            }
                        }
                        .padding(16)
                        .background(Color.white)
                        .cornerRadius(12)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("アプリについて")
                            .font(.system(size: 18, weight: .bold, design: .default))
                            .padding(.horizontal, 16)

                        VStack(spacing: 12) {
                            SettingsInfoRowView(
                                title: "アプリバージョン",
                                value: "1.0.0"
                            )

                            Divider()

                            SettingsInfoRowView(
                                title: "開発者",
                                value: "GiveTex"
                            )

                            Divider()

                            Button {
                                if let url = URL(string: "https://www.givetex.org/apps/solomeet/privacy/") {
                                    openURL(url)
                                }
                            } label: {
                                SettingsInfoRowView(
                                    title: "プライバシーポリシー",
                                    value: "表示",
                                    isLink: true
                                )
                            }
                        }
                        .padding(16)
                        .background(Color.white)
                        .cornerRadius(12)
                    }

                    Spacer()
                }
                .padding(16)
            }
            .background(Color(#colorLiteral(red: 0.98, green: 0.96, blue: 0.92, alpha: 1)))
            .navigationTitle("設定")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear(perform: refreshNotificationState)
            .alert("通知がオフです", isPresented: $showDeniedAlert) {
                Button("設定を開く") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        openURL(url)
                    }
                }
                Button("閉じる", role: .cancel) {
                    isSyncingToggle = true
                    notificationsEnabled = false
                    isSyncingToggle = false
                }
            } message: {
                Text("通知を使うには、iOSの設定でソロ会議の通知を許可してください。")
            }
        }
    }

    private func refreshNotificationState() {
        NotificationManager.shared.authorizationStatus { status in
            authorizationStatus = status
            isSyncingToggle = true
            notificationsEnabled = (status == .authorized || status == .provisional)
            isSyncingToggle = false
        }
    }

    private func handleNotificationToggle(_ enabled: Bool) {
        if enabled {
            switch authorizationStatus {
            case .notDetermined:
                NotificationManager.shared.requestNotificationPermission { granted in
                    authorizationStatus = granted ? .authorized : .denied
                    isSyncingToggle = true
                    notificationsEnabled = granted
                    isSyncingToggle = false
                    if !granted {
                        showDeniedAlert = true
                    }
                }
            case .denied:
                isSyncingToggle = true
                notificationsEnabled = false
                isSyncingToggle = false
                showDeniedAlert = true
            case .authorized, .provisional, .ephemeral:
                NotificationManager.shared.scheduleNotifications()
            @unknown default:
                break
            }
        } else if authorizationStatus == .authorized || authorizationStatus == .provisional {
            NotificationManager.shared.cancelAllNotifications()
        }
    }
}

struct SettingsInfoRowView: View {
    let title: String
    let value: String
    let isLink: Bool

    init(title: String, value: String, isLink: Bool = false) {
        self.title = title
        self.value = value
        self.isLink = isLink
    }

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 14, weight: .regular, design: .default))
                .foregroundColor(.black)

            Spacer()

            if isLink {
                HStack(spacing: 4) {
                    Text(value)
                        .font(.system(size: 14, weight: .regular, design: .default))
                        .foregroundColor(.blue)

                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.blue)
                }
            } else {
                Text(value)
                    .font(.system(size: 14, weight: .regular, design: .default))
                    .foregroundColor(.secondary)
            }
        }
    }
}

#Preview {
    SettingsView()
}
