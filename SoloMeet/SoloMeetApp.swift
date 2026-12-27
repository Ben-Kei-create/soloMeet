import SwiftUI
import SwiftData

@main
struct SoloMeetApp: App {
    let modelContainer: ModelContainer

    init() {
        let schema = Schema([
            HabitTask.self,
            MeetingLog.self,
            UserProfile.self,
            CoffeeTip.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            modelContainer = try ModelContainer(for: schema, configurations: [modelConfiguration])
            initializeSampleData()
            refreshDailyState()
        } catch {
            fatalError("Could not initialize ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(modelContainer)
                .onAppear {
                    NotificationManager.shared.clearBadge()
                    NotificationManager.shared.authorizationStatus { status in
                        if status == .notDetermined {
                            NotificationManager.shared.requestNotificationPermission()
                        } else if status == .authorized || status == .provisional {
                            NotificationManager.shared.scheduleNotifications()
                        }
                    }
                }
        }
    }

    private func initializeSampleData() {
        let context = ModelContext(modelContainer)

        let fetchDescriptor = FetchDescriptor<HabitTask>()
        let existingTasks = try? context.fetch(fetchDescriptor)

        guard existingTasks?.isEmpty ?? true else { return }

        let sampleTasks = [
            HabitTask(
                title: "朝の瞑想",
                goal: "心を整えて1日をスタート",
                maxim: "今この瞬間に集中する",
                frequency: .daily,
                currentStreak: 0,
                status: .pending
            ),
            HabitTask(
                title: "読書",
                goal: "月3冊の本を読む",
                maxim: "知識は無限の力",
                frequency: .daily,
                currentStreak: 0,
                status: .pending
            ),
            HabitTask(
                title: "運動",
                goal: "健康的な体を保つ",
                maxim: "体が資本",
                frequency: .daily,
                currentStreak: 0,
                status: .pending
            )
        ]

        sampleTasks.forEach { context.insert($0) }

        let userProfile = UserProfile(totalBeans: 0, isPremium: false)
        context.insert(userProfile)

        CoffeeTipsDatabase.tips.forEach { tipData in
            let tip = CoffeeTip(
                id: tipData.id,
                title: tipData.title,
                content: tipData.content,
                category: tipData.category,
                isUnlocked: false
            )
            context.insert(tip)
        }

        do {
            try context.save()
        } catch {
            print("Failed to save sample data: \(error)")
        }
    }

    private func refreshDailyState() {
        let context = ModelContext(modelContainer)
        let tasks = (try? context.fetch(FetchDescriptor<HabitTask>())) ?? []
        tasks.forEach { $0.refreshForNewDay() }

        if let profile = try? context.fetch(FetchDescriptor<UserProfile>()).first {
            profile.lastLoginDate = Date()
            profile.currentStreak = tasks.map(\.currentStreak).max() ?? 0
            profile.totalTasksCompleted = (try? context.fetch(FetchDescriptor<MeetingLog>()))?
                .filter(\.successStatus)
                .count ?? profile.totalTasksCompleted
        }

        do {
            try context.save()
        } catch {
            print("Failed to refresh daily state: \(error)")
        }
    }
}
