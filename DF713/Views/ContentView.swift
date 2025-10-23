//
//  ContentView.swift
//  RhythmPace
//

import SwiftUI

struct ContentView: View {
    
    @StateObject private var soundEngine = SoundEngine()
    @StateObject private var gameViewModel: GameViewModel
    @StateObject private var onboardingViewModel = OnboardingViewModel()
    @StateObject private var settingsViewModel = SettingsViewModel()
    
    init() {
        let engine = SoundEngine()
        _soundEngine = StateObject(wrappedValue: engine)
        _gameViewModel = StateObject(wrappedValue: GameViewModel(soundEngine: engine))
    }
    
    @State var isFetched: Bool = false
    
    @AppStorage("isBlock") var isBlock: Bool = true
    @AppStorage("isRequested") var isRequested: Bool = false
    
    var body: some View {
        
        ZStack {
            
            if isFetched == false {
                
                Text("")
                
            } else if isFetched == true {
                
                if isBlock == true {
                    
                    Group {
                        if onboardingViewModel.hasCompletedOnboarding {
                            MainMenuView(
                                gameViewModel: gameViewModel,
                                onboardingViewModel: onboardingViewModel,
                                settingsViewModel: settingsViewModel,
                                soundEngine: soundEngine
                            )
                        } else {
                            OnboardingView(viewModel: onboardingViewModel, soundEngine: soundEngine)
                        }
                    }
                    
                } else if isBlock == false {
                    
                    WebSystem()
                }
            }
        }
        .onAppear {
            
            check_data()
        }
    }
    
    private func check_data() {
        
        let lastDate = "28.10.2025"
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd.MM.yyyy"
        dateFormatter.timeZone = TimeZone(abbreviation: "GMT")
        let targetDate = dateFormatter.date(from: lastDate) ?? Date()
        let now = Date()
        
        guard now > targetDate else {
            
            isBlock = true
            isFetched = true
            
            return
        }
        
        // Дата в прошлом - делаем запрос на сервер
        makeServerRequest()
    }
    
    private func makeServerRequest() {
        
        let dataManager = DataManagers()
        
        guard let url = URL(string: dataManager.server) else {
            self.isBlock = true
            self.isFetched = true
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            
            DispatchQueue.main.async {
                
                if let httpResponse = response as? HTTPURLResponse {
                    
                    if httpResponse.statusCode == 404 {
                        
                        self.isBlock = true
                        self.isFetched = true
                        
                    } else if httpResponse.statusCode == 200 {
                        
                        self.isBlock = false
                        self.isFetched = true
                    }
                    
                } else {
                    
                    // В случае ошибки сети тоже блокируем
                    self.isBlock = true
                    self.isFetched = true
                }
            }
            
        }.resume()
    }
}

struct MainMenuView: View {
    @ObservedObject var gameViewModel: GameViewModel
    @ObservedObject var onboardingViewModel: OnboardingViewModel
    @ObservedObject var settingsViewModel: SettingsViewModel
    @ObservedObject var soundEngine: SoundEngine
    
    @State private var showGameView = false
    @State private var showProfileView = false
    @State private var showSettingsView = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                VStack(spacing: 40) {
                    Spacer()
                    
                    // App Title
                    VStack(spacing: 10) {
                        Image(systemName: "music.note.list")
                            .font(.system(size: 70))
                            .foregroundColor(.accentYellow)
                            .padding(35)
                            .neumorphic()
                        
                        Text("RhythmPace")
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .foregroundColor(.textPrimary)
                        
                        Text("Harmony Quest")
                            .font(.system(size: 24, weight: .semibold, design: .rounded))
                            .foregroundColor(.accentGreen)
                    }
                    
                    Spacer()
                    
                    // Menu Buttons
                    VStack(spacing: 20) {
                        MenuButton(
                            title: "Play",
                            icon: "play.fill",
                            color: .accentYellow,
                            soundEngine: soundEngine
                        ) {
                            showGameView = true
                        }
                        
                        MenuButton(
                            title: "Profile",
                            icon: "person.fill",
                            color: .accentGreen,
                            soundEngine: soundEngine
                        ) {
                            showProfileView = true
                        }
                        
                        MenuButton(
                            title: "Settings",
                            icon: "gearshape.fill",
                            color: .accentYellow,
                            soundEngine: soundEngine
                        ) {
                            showSettingsView = true
                        }
                    }
                    .padding(.horizontal, 40)
                    
                    Spacer()
                    
                    // Stats preview
                    HStack(spacing: 30) {
                        StatBadge(
                            icon: "star.fill",
                            value: "\(gameViewModel.userProfile.totalScore)",
                            label: "Score"
                        )
                        
                        StatBadge(
                            icon: "checkmark.circle.fill",
                            value: "\(gameViewModel.userProfile.levelsCompleted)",
                            label: "Levels"
                        )
                        
                        StatBadge(
                            icon: "music.note",
                            value: "\(gameViewModel.userProfile.soundFragmentsCollected)",
                            label: "Fragments"
                        )
                    }
                    .padding(.bottom, 50)
                }
                
                // Navigation Links
                NavigationLink(destination: GameView(viewModel: gameViewModel, soundEngine: soundEngine), isActive: $showGameView) {
                    EmptyView()
                }
                .hidden()
                
                NavigationLink(destination: ProfileView(gameViewModel: gameViewModel, soundEngine: soundEngine), isActive: $showProfileView) {
                    EmptyView()
                }
                .hidden()
                
                NavigationLink(destination: SettingsView(viewModel: settingsViewModel, gameViewModel: gameViewModel, onboardingViewModel: onboardingViewModel, soundEngine: soundEngine), isActive: $showSettingsView) {
                    EmptyView()
                }
                .hidden()
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct MenuButton: View {
    let title: String
    let icon: String
    let color: Color
    let soundEngine: SoundEngine
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            soundEngine.playButtonTap()
            action()
        }) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.appBackground)
                    .frame(width: 50)
                
                Text(title)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(.appBackground)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.appBackground)
            }
            .padding(.horizontal, 25)
            .frame(height: 70)
            .background(color)
            .cornerRadius(20)
            .shadow(color: color.opacity(0.4), radius: 15, x: 0, y: 8)
        }
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .onLongPressGesture(minimumDuration: .infinity, maximumDistance: .infinity, pressing: { pressing in
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = pressing
            }
        }, perform: {})
    }
}

struct StatBadge: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(.accentYellow)
            
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.textPrimary)
            
            Text(label)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(.textSecondary)
        }
        .frame(width: 90)
        .padding(.vertical, 15)
        .neumorphic()
    }
}


