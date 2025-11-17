import SwiftUI
import UIKit
import Combine

// MARK: - Color & Style

extension Color {
    // ベース
    static let snapiBackground = Color(red: 0.98, green: 0.98, blue: 0.99) // #FAFAFC
    static let snapiCard       = Color.white
    
    // テキスト
    static let snapiTextMain   = Color(red: 0.10, green: 0.10, blue: 0.12) // #1A1A1F
    static let snapiTextSub    = Color(red: 0.45, green: 0.45, blue: 0.50) // #73737F
    
    // アクセント（オレンジ〜ピンク）
    static let snapiOrange     = Color(red: 1.0,  green: 0.70, blue: 0.42) // #FFB26B
    static let snapiPink       = Color(red: 1.0,  green: 0.56, blue: 0.64) // #FF8FA2
}

struct SnapiStyle {
    static let mainGradient = LinearGradient(
        colors: [.snapiOrange, .snapiPink],
        startPoint: .leading,
        endPoint: .trailing
    )
}

// MARK: - Onboarding & Auth（入口UIだけ実装）

struct OnboardingView: View {
    var onFinished: () -> Void
    @State private var selection = 0
    
    var body: some View {
        VStack {
            TabView(selection: $selection) {
                OnboardingPageView(
                    emoji: "📸",
                    title: "タスク完了の瞬間を\n1枚の写真で残す",
                    subtitle: "Snapi は「終わった瞬間」を撮って記録する、クローズドSNSです。"
                )
                .tag(0)
                
                OnboardingPageView(
                    emoji: "🤝",
                    title: "仕事仲間や友だちと\n“がんばり”だけをシェア",
                    subtitle: "ホームには、グループのみんなの完了ショットだけが流れてきます。"
                )
                .tag(1)
                
                OnboardingPageView(
                    emoji: "🔥",
                    title: "完了するときに\n写真を撮るだけ",
                    subtitle: "ToDoを終わらせる → Snapiで写真 → 「おつかれ！」リアクションが飛んできます。"
                )
                .tag(2)
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .always))
            
            Button {
                if selection < 2 {
                    withAnimation { selection += 1 }
                } else {
                    onFinished()
                }
            } label: {
                Text(selection < 2 ? "次へ" : "Snapi をはじめる")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(SnapiStyle.mainGradient)
                    .clipShape(Capsule())
                    .padding(.horizontal, 24)
            }
            .padding(.bottom, 32)
        }
        .background(Color.snapiBackground.ignoresSafeArea())
    }
}

struct OnboardingPageView: View {
    let emoji: String
    let title: String
    let subtitle: String
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Text(emoji)
                .font(.system(size: 64))
            VStack(spacing: 12) {
                Text(title)
                    .font(.system(size: 24, weight: .bold))
                    .multilineTextAlignment(.center)
                    .foregroundColor(.snapiTextMain)
                Text(subtitle)
                    .font(.system(size: 14))
                    .multilineTextAlignment(.center)
                    .foregroundColor(.snapiTextSub)
                    .padding(.horizontal, 24)
            }
            Spacer()
        }
    }
}

struct AuthView: View {
    var onLoggedIn: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Text("Snapi")
                .font(.system(size: 32, weight: .heavy))
                .foregroundColor(.snapiTextMain)
            
            Text("がんばりの瞬間だけをシェアする\nクローズドSNS")
                .font(.system(size: 14))
                .foregroundColor(.snapiTextSub)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            VStack(spacing: 12) {
                Button {
                    // TODO: Apple / Firebase Auth に接続
                    onLoggedIn()
                } label: {
                    HStack {
                        Image(systemName: "applelogo")
                        Text("Appleでサインイン（ダミー）")
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.black)
                    .clipShape(Capsule())
                }
                
                Button {
                    // ゲストログイン → 後で本登録に差し替えも可
                    onLoggedIn()
                } label: {
                    Text("ゲストではじめる")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.snapiOrange)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .overlay(
                            Capsule()
                                .stroke(SnapiStyle.mainGradient, lineWidth: 1.2)
                        )
                }
            }
            .padding(.horizontal, 32)
            
            Spacer()
            
            Text("※ 本番では Firebase Auth / LINEログインなどに差し替え")
                .font(.system(size: 11))
                .foregroundColor(.snapiTextSub)
                .padding(.bottom, 16)
        }
        .background(Color.snapiBackground.ignoresSafeArea())
    }
}

// MARK: - Models

struct User: Identifiable, Hashable {
    let id = UUID()
    var name: String
    var handle: String
    var emoji: String
}

struct Group: Identifiable, Hashable {
    let id = UUID()
    var name: String
    var emoji: String
}

struct Task: Identifiable, Hashable {
    let id = UUID()
    var title: String
    var isDone: Bool = false
}

struct Post: Identifiable {
    let id = UUID()
    var user: User
    var group: Group
    var taskTitle: String
    var comment: String
    var image: UIImage?      // カメラなしでも動くよう optional
    var createdAt: Date
    var hearts: Int = 0
    var cheers: Int = 0
}

// MARK: - Store（Firebaseに置き換えやすいよう集約）

final class AppStore: ObservableObject {
    // ユーザー & グループ
    @Published var currentUser = User(name: "石田", handle: "@ishida", emoji: "☺️")
    
    @Published var groups: [Group] = [
        Group(name: "営業チーム", emoji: "📨"),
        Group(name: "デザインチーム", emoji: "🎨"),
        Group(name: "同期みんな", emoji: "🙌")
    ]
    
    // タスク
    @Published var tasks: [Task] = [
        Task(title: "お客さんにメール送る"),
        Task(title: "明日のMTGアジェンダ作成"),
        Task(title: "資料の最終チェック"),
        Task(title: "経費精算を出す")
    ]
    
    // 投稿
    @Published var posts: [Post] = []
    
    // デモ用の初期投稿（画像なし）
    init() {
        let other = User(name: "さき", handle: "@saki", emoji: "🌼")
        if let group = groups.first {
            posts = [
                Post(
                    user: other,
                    group: group,
                    taskTitle: "日報提出",
                    comment: "きょうも一日おつかれさまでした～",
                    image: nil,
                    createdAt: Date().addingTimeInterval(-60 * 30),
                    hearts: 3,
                    cheers: 5
                )
            ]
        }
    }
    
    // MARK: - Tasks
    
    func addTask(title: String) {
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        tasks.append(Task(title: title))
        // TODO: Firebase に保存
    }
    
    func updateTask(_ task: Task, newTitle: String) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index].title = newTitle
        // TODO: Firebase 反映
    }
    
    func complete(task: Task, with image: UIImage?, in group: Group?) {
        guard let group = group ?? groups.first else { return }
        
        let comment = randomComment(for: task.title)
        let post = Post(
            user: currentUser,
            group: group,
            taskTitle: task.title,
            comment: comment,
            image: image,
            createdAt: Date()
        )
        posts.insert(post, at: 0)
        tasks.removeAll { $0.id == task.id }
        
        // TODO: Firebase へ posts / tasks を同期
    }
    
    // MARK: - User / Group
    
    func updateProfile(name: String, handle: String, emoji: String) {
        currentUser.name = name
        currentUser.handle = handle
        currentUser.emoji = emoji
        // TODO: Firebase の user ドキュメント更新
    }
    
    // （将来）グループ追加・編集・削除もここに集約
    
    // MARK: - Comment template
    
    func randomComment(for title: String) -> String {
        [
            "「\(title)」おつかれさま！",
            "\(title) 完了。今日もえらい。",
            "タスクひとつクリア 👍",
            "ちゃんと終わらせた自分ナイス。",
            "\(title) 終了、Snapi に記録📸"
        ].randomElement() ?? "\(title) 完了！"
    }
    
    // 自分の投稿だけ
    var myPosts: [Post] {
        posts.filter { $0.user.id == currentUser.id }
    }
}

// MARK: - Root Tab

struct RootTabView: View {
    var body: some View {
        TabView {
            HomeTimelineView()
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("ホーム")
                }
            
            TaskListView()
                .tabItem {
                    Image(systemName: "checklist")
                    Text("タスク")
                }
            
            MyProfileView()
                .tabItem {
                    Image(systemName: "person.crop.circle")
                    Text("マイページ")
                }
        }
        .tint(.snapiOrange)
    }
}

// MARK: - HOME: タイムライン

struct HomeTimelineView: View {
    @EnvironmentObject var store: AppStore
    @State private var selectedGroup: Group?
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.snapiBackground.ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        groupStories
                        timeline
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
            }
            .navigationTitle("タイムライン")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private var groupStories: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(store.groups) { group in
                    Button {
                        selectedGroup = (selectedGroup == group) ? nil : group
                    } label: {
                        VStack(spacing: 6) {
                            Circle()
                                .strokeBorder(
                                    selectedGroup == group
                                        ? SnapiStyle.mainGradient
                                        : LinearGradient(
                                            colors: [.snapiBackground, .snapiBackground],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        ),
                                    lineWidth: 2
                                )
                                .background(Circle().fill(Color.white))
                                .frame(width: 56, height: 56)
                                .overlay(
                                    Text(group.emoji)
                                        .font(.system(size: 26))
                                )
                            Text(group.name)
                                .font(.system(size: 11))
                                .foregroundColor(.snapiTextSub)
                                .lineLimit(1)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 4)
        }
    }
    
    private var timeline: some View {
        VStack(alignment: .leading, spacing: 16) {
            let posts = selectedGroup == nil
            ? store.posts
            : store.posts.filter { $0.group.id == selectedGroup!.id }
            
            if posts.isEmpty {
                VStack(spacing: 8) {
                    Text("まだ投稿がありません")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.snapiTextMain)
                    Text("タスクを完了して、はじめての Snapi を投稿してみよう。")
                        .font(.system(size: 13))
                        .foregroundColor(.snapiTextSub)
                }
                .frame(maxWidth: .infinity, minHeight: 240)
            } else {
                LazyVStack(spacing: 16) {
                    ForEach(posts) { post in
                        NavigationLink {
                            PostDetailView(post: post)
                        } label: {
                            PostCardView(post: post)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

// MARK: - タスク一覧

struct TaskListView: View {
    @EnvironmentObject var store: AppStore
    @State private var showAddSheet = false
    @State private var newTitle = ""
    
    @State private var showCamera = false
    @State private var selectedTask: Task?
    @State private var capturedImage: UIImage?
    @State private var showGroupPicker = false
    
    @State private var showToast = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.snapiBackground.ignoresSafeArea()
                
                VStack(spacing: 16) {
                    if store.tasks.isEmpty {
                        emptyState
                    } else {
                        ScrollView {
                            VStack(spacing: 12) {
                                ForEach(store.tasks) { task in
                                    taskRow(task)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.top, 12)
                        }
                    }
                }
            }
            .navigationTitle("タスク")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        newTitle = ""
                        showAddSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
        }
        .sheet(isPresented: $showAddSheet) {
            NavigationStack {
                Form {
                    Section("タスク名") {
                        TextField("例：顧客Aさんに返信", text: $newTitle)
                    }
                }
                .navigationTitle("タスクを追加")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("閉じる") { showAddSheet = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("追加") {
                            store.addTask(title: newTitle)
                            showAddSheet = false
                        }
                        .disabled(newTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
            }
        }
        .sheet(isPresented: $showCamera) {
            CameraView(image: $capturedImage) { image in
                capturedImage = image
                showGroupPicker = true
            }
        }
        .confirmationDialog(
            "どのグループに投稿する？",
            isPresented: $showGroupPicker,
            titleVisibility: .visible
        ) {
            ForEach(store.groups) { group in
                Button(group.name) {
                    guard let task = selectedTask else { return }
                    store.complete(task: task, with: capturedImage, in: group)
                    showCompleteToast()
                }
            }
            Button("投稿せずに完了にする") {
                if let task = selectedTask {
                    store.complete(task: task, with: nil, in: nil)
                    showCompleteToast()
                }
            }
            Button("キャンセル", role: .cancel) {}
        }
        .overlay(alignment: .top) {
            if showToast {
                CompleteToastView()
                    .padding(.top, 12)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }
    
    private func showCompleteToast() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            showToast = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
            withAnimation {
                showToast = false
            }
        }
    }
    
    private func taskRow(_ task: Task) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.snapiTextMain)
                Text("終わったら Snapi で一枚📸")
                    .font(.system(size: 12))
                    .foregroundColor(.snapiTextSub)
            }
            Spacer()
            Button {
                selectedTask = task
                showCamera = true
            } label: {
                Text("完了")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 8)
                    .background(SnapiStyle.mainGradient)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            .shadow(color: .black.opacity(0.10), radius: 8, x: 0, y: 4)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.snapiCard)
                .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 6)
        )
    }
    
    private var emptyState: some View {
        VStack(spacing: 10) {
            Text("今日のタスクは全部完了！")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.snapiTextMain)
            
            Text("新しいタスクを追加して、\nまた Snapi に残していこう。")
                .font(.system(size: 13))
                .foregroundColor(.snapiTextSub)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 24)
        .padding(.top, 80)
    }
}

// MARK: - 完了トースト

struct CompleteToastView: View {
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(SnapiStyle.mainGradient)
            
            Text("タスクを Snapi に投稿しました")
                .font(.system(size: 13, weight: .medium))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial)
        .clipShape(Capsule())
        .shadow(color: .black.opacity(0.15), radius: 16, x: 0, y: 10)
    }
}

// MARK: - マイページ

struct MyProfileView: View {
    @EnvironmentObject var store: AppStore
    
    @State private var showEditProfile = false
    @State private var showSettings = false
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.snapiBackground.ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        header
                        stats
                        Divider().padding(.horizontal, -8)
                        grid
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                }
            }
            .navigationTitle("マイページ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 12) {
                        Button {
                            showEditProfile = true
                        } label: {
                            Text("編集")
                                .font(.system(size: 13, weight: .semibold))
                        }
                        Button {
                            showSettings = true
                        } label: {
                            Image(systemName: "gearshape.fill")
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showEditProfile) {
            ProfileEditView()
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
    }
    
    private var header: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 64, height: 64)
                    .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 4)
                Text(store.currentUser.emoji)
                    .font(.system(size: 32))
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(store.currentUser.name)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.snapiTextMain)
                Text(store.currentUser.handle)
                    .font(.system(size: 13))
                    .foregroundColor(.snapiTextSub)
                Text("タスク完了の瞬間をアルバムにしていくアプリ「Snapi」")
                    .font(.system(size: 11))
                    .foregroundColor(.snapiTextSub)
                    .lineLimit(2)
            }
            Spacer()
        }
    }
    
    private var stats: some View {
        HStack(spacing: 24) {
            statItem(title: "投稿", value: store.myPosts.count)
            statItem(
                title: "リアクション",
                value: store.myPosts.reduce(0) { $0 + $1.hearts + $1.cheers }
            )
            statItem(title: "参加グループ", value: store.groups.count)
        }
        .padding(.top, 4)
    }
    
    private func statItem(title: String, value: Int) -> some View {
        VStack(spacing: 4) {
            Text("\(value)")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.snapiTextMain)
            Text(title)
                .font(.system(size: 11))
                .foregroundColor(.snapiTextSub)
        }
        .frame(maxWidth: .infinity)
    }
    
    private var grid: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("完了ショット")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.snapiTextMain)
            
            if store.myPosts.isEmpty {
                Text("まだ自分の投稿はありません。タスクを完了して、最初の 1 枚を残してみよう。")
                    .font(.system(size: 12))
                    .foregroundColor(.snapiTextSub)
                    .padding(.top, 8)
            } else {
                LazyVGrid(columns: columns, spacing: 6) {
                    ForEach(store.myPosts) { post in
                        NavigationLink {
                            PostDetailView(post: post)
                        } label: {
                            ZStack {
                                if let image = post.image {
                                    Image(uiImage: image)
                                        .resizable()
                                        .aspectRatio(1, contentMode: .fill)
                                        .clipped()
                                } else {
                                    Rectangle()
                                        .fill(SnapiStyle.mainGradient)
                                        .overlay(
                                            Text(post.taskTitle)
                                                .font(.system(size: 10, weight: .semibold))
                                                .foregroundColor(.white)
                                                .padding(4),
                                            alignment: .bottomLeading
                                        )
                                }
                            }
                            .frame(height: 100)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

// MARK: - プロフィール編集

struct ProfileEditView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) var dismiss
    
    @State private var name: String = ""
    @State private var handle: String = ""
    @State private var emoji: String = "☺️"
    
    var body: some View {
        NavigationStack {
            Form {
                Section("プロフィール") {
                    TextField("名前", text: $name)
                    TextField("@ハンドル", text: $handle)
                    TextField("アイコンに使う絵文字", text: $emoji)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
            }
            .navigationTitle("プロフィール編集")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        store.updateProfile(name: name, handle: handle, emoji: emoji)
                        dismiss()
                    }
                }
            }
            .onAppear {
                name = store.currentUser.name
                handle = store.currentUser.handle
                emoji = store.currentUser.emoji
            }
        }
    }
}

// MARK: - 設定

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @AppStorage("pushEnabled") private var pushEnabled = true
    @AppStorage("dailySummaryEnabled") private var dailySummaryEnabled = true
    
    var body: some View {
        NavigationStack {
            Form {
                Section("通知") {
                    Toggle("プッシュ通知を受け取る（ダミー）", isOn: $pushEnabled)
                    Toggle("1日の振り返りリマインド", isOn: $dailySummaryEnabled)
                }
                
                Section("アカウント") {
                    Button("ログアウト（ダミー）", role: .destructive) {
                        // 実際のログアウトは SnapiApp 側の状態と Firebase Auth を連携させる
                    }
                }
                
                Section("情報") {
                    Button("利用規約") {}
                    Button("プライバシーポリシー") {}
                }
            }
            .navigationTitle("設定")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
        }
    }
}

// MARK: - 投稿カード & 詳細

struct PostCardView: View {
    @State var post: Post
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Circle()
                    .fill(Color.white)
                    .frame(width: 32, height: 32)
                    .overlay(
                        Text(post.user.emoji)
                            .font(.system(size: 18))
                    )
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(post.user.name)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.snapiTextMain)
                    HStack(spacing: 4) {
                        Text(post.group.name)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.snapiTextSub)
                        Text("・")
                            .font(.system(size: 11))
                            .foregroundColor(.snapiTextSub)
                        Text(post.createdAt, style: .time)
                            .font(.system(size: 11))
                            .foregroundColor(.snapiTextSub)
                    }
                }
                Spacer()
                Text(post.taskTitle)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.snapiTextSub)
                    .lineLimit(1)
            }
            
            ZStack {
                if let image = post.image {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(4/3, contentMode: .fill)
                        .frame(maxWidth: .infinity)
                        .clipped()
                } else {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(SnapiStyle.mainGradient)
                        .frame(maxWidth: .infinity, minHeight: 180)
                        .overlay(
                            Text("Snapi で完了ショットを撮ると、ここに写真が並びます。")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.9))
                                .padding(),
                            alignment: .bottomLeading
                        )
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            
            Text(post.comment)
                .font(.system(size: 14))
                .foregroundColor(.snapiTextMain)
                .fixedSize(horizontal: false, vertical: true)
            
            HStack(spacing: 12) {
                reactionButton(
                    systemName: "heart.fill",
                    label: "いいね",
                    count: post.hearts,
                    colors: [.snapiPink, .snapiOrange]
                ) {
                    post.hearts += 1
                }
                
                reactionButton(
                    systemName: "hands.clap.fill",
                    label: "おつかれ！",
                    count: post.cheers,
                    colors: [.snapiOrange, .snapiPink]
                ) {
                    post.cheers += 1
                }
                
                Spacer()
                
                HStack(spacing: 4) {
                    Image(systemName: "text.bubble")
                        .font(.system(size: 13))
                    Text("コメント")
                        .font(.system(size: 12))
                }
                .foregroundColor(.snapiTextSub)
            }
            .padding(.top, 4)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.snapiCard)
                .shadow(color: .black.opacity(0.08), radius: 14, x: 0, y: 10)
        )
    }
    
    private func reactionButton(
        systemName: String,
        label: String,
        count: Int,
        colors: [Color],
        action: @escaping () -> Void
    ) -> some View {
        Button {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                action()
            }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: systemName)
                    .font(.system(size: 13, weight: .semibold))
                Text(count == 0 ? label : "\(count)")
                    .font(.system(size: 12, weight: .medium))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing)
            )
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 4)
    }
}

struct PostDetailView: View {
    let post: Post
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                PostCardView(post: post)
                
                Divider().padding(.vertical, 8)
                
                Text("コメント（v2で実装予定）")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.snapiTextSub)
                
                Text("ここにコメント一覧と入力欄をつければ、投稿詳細画面として完成。まずはUIだけ用意しておく。")
                    .font(.system(size: 12))
                    .foregroundColor(.snapiTextSub)
            }
            .padding(16)
        }
        .background(Color.snapiBackground.ignoresSafeArea())
        .navigationTitle("投稿の詳細")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - カメラ

struct CameraView: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    var onFinish: (UIImage?) -> Void
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .camera
        picker.allowsEditing = true
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    final class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: CameraView
        
        init(_ parent: CameraView) {
            self.parent = parent
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true) {
                self.parent.onFinish(nil)
            }
        }
        
        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]
        ) {
            let uiImage = (info[.editedImage] ?? info[.originalImage]) as? UIImage
            parent.image = uiImage
            picker.dismiss(animated: true) {
                self.parent.onFinish(uiImage)
            }
        }
    }
}

// MARK: - Preview

#Preview {
    RootTabView()
        .environmentObject(AppStore())
}
