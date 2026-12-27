import SwiftUI
import SwiftData
import UIKit

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var tasks: [HabitTask]
    @Query private var userProfiles: [UserProfile]

    @State private var showProgressDialog = false
    @State private var selectedTaskIndex = 0
    @State private var selectedTab: TabType = .home

    enum TabType {
        case home
        case tasks
        case tips
        case profile
    }

    var currentTask: HabitTask? {
        guard !tasks.isEmpty else { return nil }
        return tasks[selectedTaskIndex % tasks.count]
    }

    var progress: Double {
        guard !tasks.isEmpty else { return 0 }
        let done = tasks.filter { $0.status == .completed || $0.status == .partial }.count
        return Double(done) / Double(tasks.count)
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            homeView
                .tabItem {
                    Label("ホーム", systemImage: "cup.and.saucer.fill")
                }
                .tag(TabType.home)

            TaskListView()
                .tabItem {
                    Label("タスク", systemImage: "checklist")
                }
                .tag(TabType.tasks)

            CoffeeTipsView()
                .tabItem {
                    Label("豆知識", systemImage: "book.fill")
                }
                .tag(TabType.tips)

            UserProfileView()
                .tabItem {
                    Label("プロフィール", systemImage: "person.fill")
                }
                .tag(TabType.profile)
        }
        .accentColor(SoloMeetColors.coffeeBrown)
    }

    private var homeView: some View {
        ZStack {
            backgroundGradient
                .ignoresSafeArea()

            VStack(spacing: 0) {
                topSection
                    .padding(.top, 40)
                    .padding(.horizontal, 20)

                Spacer()

                coffeeCupSection
                    .frame(height: 300)

                Spacer()
            }
        }
        .sheet(isPresented: $showProgressDialog) {
            ProgressDialogView(
                task: currentTask,
                isPresented: $showProgressDialog,
                onComplete: handleTaskCompletion
            )
        }
        .onAppear {
            tasks.forEach { $0.refreshForNewDay() }
            if selectedTaskIndex >= tasks.count {
                selectedTaskIndex = 0
            }
        }
    }

    private var topSection: some View {
        VStack(alignment: .center, spacing: 16) {
            if let task = currentTask {
                VStack(spacing: 8) {
                    Text(task.goal)
                        .font(.system(size: 24, weight: .bold, design: .default))
                        .foregroundColor(SoloMeetColors.coffeeBrown)
                        .lineLimit(3)
                        .tracking(0.5)

                    Text("「\(task.maxim)」")
                        .font(.system(size: 14, weight: .light, design: .default))
                        .foregroundColor(SoloMeetColors.coffeeBrown.opacity(0.8))
                        .italic()
                }
                .frame(maxWidth: .infinity)
                .padding(16)
                .background(SoloMeetColors.cream.opacity(0.7))
                .cornerRadius(12)
            } else {
                VStack(spacing: 8) {
                    Text("タスクがありません")
                        .font(.system(size: 22, weight: .bold, design: .default))
                        .foregroundColor(SoloMeetColors.coffeeBrown)

                    Text("タスクタブから追加して、朝の会議を始めましょう。")
                        .font(.system(size: 14, weight: .regular, design: .default))
                        .foregroundColor(SoloMeetColors.coffeeBrown.opacity(0.8))
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(16)
                .background(SoloMeetColors.cream.opacity(0.7))
                .cornerRadius(12)
            }
        }
    }

    private var coffeeCupSection: some View {
        VStack {
            ZStack {
                CoffeeCupShape()
                    .stroke(SoloMeetColors.coffeeBrown, lineWidth: 2)

                CoffeeCupShape()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                SoloMeetColors.lightBrown,
                                SoloMeetColors.darkBrown
                            ]),
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .mask(alignment: .bottom) {
                        GeometryReader { geo in
                            Rectangle()
                                .frame(height: geo.size.height * progress)
                                .frame(maxHeight: .infinity, alignment: .bottom)
                        }
                    }
            }
            .frame(width: 120, height: 140)
            .onTapGesture {
                guard currentTask != nil else { return }
                showProgressDialog = true
                impactHaptic()
            }
            .accessibilityLabel("コーヒーカップ")
            .accessibilityHint("タップして今日の進捗を記録します")

            Text("\(Int(progress * 100))% 完了")
                .font(.system(size: 16, weight: .semibold, design: .default))
                .foregroundColor(SoloMeetColors.coffeeBrown)
                .padding(.top, 12)

            if currentTask != nil {
                Text("カップをタップして進捗を記録")
                    .font(.system(size: 13, weight: .regular, design: .default))
                    .foregroundColor(SoloMeetColors.coffeeBrown.opacity(0.7))
                    .padding(.top, 4)
            }
        }
    }

    private var backgroundGradient: some View {
        let hour = Calendar.current.component(.hour, from: Date())
        let colors: [Color] = hour < 12
            ? [Color(red: 0.98, green: 0.96, blue: 0.92), Color(red: 0.94, green: 0.91, blue: 0.86)]
            : hour < 18
            ? [Color(red: 0.96, green: 0.93, blue: 0.88), Color(red: 0.91, green: 0.87, blue: 0.80)]
            : [Color(red: 0.88, green: 0.82, blue: 0.75), Color(red: 0.80, green: 0.72, blue: 0.62)]

        return LinearGradient(
            gradient: Gradient(colors: colors),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private func handleTaskCompletion(success: Bool, failureReason: String?) {
        guard let task = currentTask else { return }

        if success {
            let alreadyRecordedToday = task.isCompletedToday
            if !alreadyRecordedToday {
                if task.status != .partial {
                    task.status = .completed
                }
                if let last = task.lastCompletedDate, Calendar.current.isDateInYesterday(last) {
                    task.currentStreak += 1
                } else {
                    task.currentStreak = max(task.currentStreak, 0) + 1
                }
                task.lastCompletedDate = Date()

                let log = MeetingLog(date: Date(), successStatus: true)
                modelContext.insert(log)

                if let profile = userProfiles.first {
                    profile.totalTasksCompleted += 1
                    profile.totalBeans += 1
                    profile.currentStreak = tasks.map(\.currentStreak).max() ?? task.currentStreak
                    profile.lastLoginDate = Date()
                }
            }
        } else {
            task.status = .pending
            let log = MeetingLog(date: Date(), successStatus: false, failureReason: failureReason)
            modelContext.insert(log)
        }

        do {
            try modelContext.save()
        } catch {
            print("Failed to save task completion: \(error)")
        }

        if tasks.count > 1 {
            selectedTaskIndex = (selectedTaskIndex + 1) % tasks.count
        }
    }

    private func impactHaptic() {
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
    }
}

struct CoffeeCupShape: Shape {
    func path(in rect: CGRect) -> Path {
        let topPadding: CGFloat = 10
        let bottomPadding: CGFloat = 15
        return Path(
            roundedRect: CGRect(
                x: rect.minX,
                y: rect.minY + topPadding,
                width: rect.width,
                height: rect.height - topPadding - bottomPadding
            ),
            cornerRadius: 8
        )
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [HabitTask.self, MeetingLog.self, UserProfile.self, CoffeeTip.self], inMemory: true)
}
