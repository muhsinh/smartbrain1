//
//  AppTheme.swift
//
//
//  Created by Abdul Muhsin on 11/24/25.
//


import SwiftUI
import Charts
import Combine
import UIKit

// MARK: - 1. DESIGN SYSTEM & THEME
// "iOS 26" Aesthetic: Deep blurs, mesh gradients, and floating glass.

struct AppTheme {
    static let primary = Color(hex: "5BFDFF") // Cyan-ish
    static let secondary = Color(hex: "A65BFF") // Purple
    static let accent = Color(hex: "FF5B89") // Pink/Red for stim
    static let background = Color(hex: "050510") // Deep space blue/black
    
    static let gradientColors: [Color] = [
        Color(hex: "0F1C3F"),
        Color(hex: "29103A"),
        Color(hex: "0F1C3F")
    ]
}

// Extension for Hex Colors
extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex)
        _ = scanner.scanString("#")
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        let r = Double((rgb >> 16) & 0xFF) / 255.0
        let g = Double((rgb >> 8) & 0xFF) / 255.0
        let b = Double(rgb & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - 2. REUSABLE UI COMPONENTS

// The "iOS 26" Glass Card
struct GlassCard<Content: View>: View {
    enum Style {
        case primary
        case secondary
        case tinted(Color)
    }

    let style: Style
    let content: Content

    init(style: Style = .primary, @ViewBuilder content: () -> Content) {
        self.style = style
        self.content = content()
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
                .overlay(gradientOverlay)
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .shadow(color: Color.black.opacity(0.35), radius: 30, x: 0, y: 25)

            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(borderGradient, lineWidth: 1)

            content
                .padding()
        }
    }

    private var gradientOverlay: some View {
        Group {
            switch style {
            case .primary:
                LinearGradient(
                    colors: [
                        .white.opacity(0.22),
                        .white.opacity(0.02)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            case .secondary:
                LinearGradient(
                    colors: [
                        .white.opacity(0.10),
                        .white.opacity(0.02)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            case .tinted(let color):
                LinearGradient(
                    colors: [
                        color.opacity(0.35),
                        .clear
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
        }
    }

    private var borderGradient: LinearGradient {
        LinearGradient(
            colors: [
                .white.opacity(0.7),
                .white.opacity(0.15)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// Animated Background Mesh
struct AnimatedMeshBackground: View {
    @State private var animate = false
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.black,
                    AppTheme.background,
                    Color.black.opacity(0.95)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            GeometryReader { geo in
                ZStack {
                    Circle()
                        .fill(AppTheme.primary.opacity(0.35))
                        .frame(width: 320, height: 320)
                        .blur(radius: 70)
                        .offset(x: animate ? -140 : 120, y: animate ? -90 : 110)

                    Circle()
                        .fill(AppTheme.secondary.opacity(0.35))
                        .frame(width: 280, height: 280)
                        .blur(radius: 70)
                        .offset(x: animate ? 110 : -130, y: animate ? 130 : -70)

                    Circle()
                        .fill(AppTheme.accent.opacity(0.20))
                        .frame(width: 260, height: 260)
                        .blur(radius: 80)
                        .offset(x: animate ? 40 : -60, y: animate ? 220 : 40)

                    RadialGradient(
                        colors: [
                            .white.opacity(0.18),
                            .clear
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: geo.size.width * 0.8
                    )
                    .blendMode(.screen)
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }

            LinearGradient(
                colors: [
                    Color.black.opacity(0.6),
                    Color.clear,
                    Color.black.opacity(0.9)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 10).repeatForever(autoreverses: true)) {
                animate.toggle()
            }
        }
        .ignoresSafeArea()
    }
}

// Custom Toggle Style
struct NeuroToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.label
            Spacer()
            RoundedRectangle(cornerRadius: 16)
                .fill(configuration.isOn ? AppTheme.primary : Color.white.opacity(0.1))
                .frame(width: 50, height: 30)
                .overlay(
                    Circle()
                        .fill(.white)
                        .padding(2)
                        .offset(x: configuration.isOn ? 10 : -10)
                )
                .onTapGesture {
                    withAnimation(.spring()) {
                        configuration.isOn.toggle()
                    }
                }
        }
    }
}

// MARK: - 3. DATA MODELS & LOGIC (The "Brain")

enum BrainState: String {
    case focused = "Deep Focus"
    case flow = "Flow State"
    case distracted = "Distracted"
    case artifact = "Signal Noise"
}

struct BrainDataPoint: Identifiable {
    let id = UUID()
    let timestamp: Date
    let alpha: Double
    let theta: Double
    let focusScore: Double
}

class NeuroEngine: ObservableObject {
    // Hardware Simulation
    @Published var isConnected = false
    @Published var batteryLevel = 0.85
    @Published var signalQuality = 100 // %
    
    // DSP & Real-time Data
    @Published var currentFocusScore: Double = 0.0
    @Published var currentState: BrainState = .distracted
    @Published var liveData: [BrainDataPoint] = []
    @Published var isStimulating: Bool = false
    
    @Published var heartRate: Int = 72
    @Published var eda: Double = 0.05      // µS (microsiemens), simulated EDA
    @Published var cognitiveBattery: Int = 85
    
    // Session Management
    @Published var sessionDuration: TimeInterval = 0
    private var timer: AnyCancellable?
    private var dataTimer: AnyCancellable?
    
    init() {
        // Start background data simulation if connected
    }
    
    func connectDevice() {
        // Simulating BLE Handshake
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation { self.isConnected = true }
            self.startStreaming()
        }
    }
    
    func disconnectDevice() {
        withAnimation { self.isConnected = false }
        stopStreaming()
    }
    
    func startSession() {
        sessionDuration = 0
        timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
            .sink { [weak self] _ in
                self?.sessionDuration += 1
            }
    }
    
    func stopSession() {
        timer?.cancel()
    }
    
    private func startStreaming() {
        dataTimer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()
            .sink { [weak self] _ in
                self?.generatePacket()
            }
    }
    
    private func stopStreaming() {
        dataTimer?.cancel()
    }
    
    // THE CORE DSP LOGIC (Simulated)
    private func generatePacket() {
        // Simulate EEG variability
        let rawAlpha = Double.random(in: 0.3...0.8)
        let rawTheta = Double.random(in: 0.2...0.6)
        
        // Calculate Ratio (Simple Mock)
        let ratio = rawAlpha / (rawTheta + 0.1)
        let normalizedScore = min(max(ratio * 100, 0), 100)
        
        // Smoothing
        let smoothedScore = (currentFocusScore * 0.9) + (normalizedScore * 0.1)
        self.currentFocusScore = smoothedScore
        
        // State Machine
        if smoothedScore > 80 { currentState = .flow }
        else if smoothedScore > 50 { currentState = .focused }
        else { currentState = .distracted }
        
        // Closed Loop Logic: Stimulate if distracted for too long
        if currentState == .distracted && !isStimulating {
            isStimulating = true // Trigger TES/Light
        } else if currentState == .flow {
            isStimulating = false
        }
        
        // Simulate vitals / biometrics
        let hrDelta = Int.random(in: -2...2)
        heartRate = max(58, min(96, heartRate + hrDelta))
        
        let edaDelta = Double.random(in: -0.004...0.004)
        eda = max(0.01, min(0.12, eda + edaDelta))
        
        switch currentState {
        case .flow:
            cognitiveBattery = min(100, cognitiveBattery + 1)
        case .distracted:
            cognitiveBattery = max(0, cognitiveBattery - 1)
        default:
            break
        }
        
        // Store Data
        let point = BrainDataPoint(timestamp: Date(), alpha: rawAlpha, theta: rawTheta, focusScore: smoothedScore)
        liveData.append(point)
        if liveData.count > 50 { liveData.removeFirst() } // Keep buffer small for UI
    }
}

// MARK: - 4. VIEWS

@main
struct SmartbrainApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @StateObject var engine = NeuroEngine()
    @State private var selectedTab = 0
    
    init() {
        // Custom Tab Bar Appearance
        UITabBar.appearance().isHidden = true
    }
    
    var body: some View {
        ZStack {
            AnimatedMeshBackground()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Image(systemName: "brain.head.profile")
                        .font(.title2)
                        .foregroundStyle(AppTheme.primary)
                    Text("SMARTBRAIN")
                        .font(.system(.headline, design: .monospaced))
                        .tracking(4)
                        .foregroundStyle(.white)
                    Spacer()
                    DeviceStatusBadge(engine: engine)
                }
                .padding(.horizontal)
                .padding(.top, 50)
                
                // Content View Swticher
                ZStack {
                    if selectedTab == 0 { DashboardView(engine: engine) }
                    if selectedTab == 1 { SessionView(engine: engine) }
                    if selectedTab == 2 { MeditationView() }
                    if selectedTab == 3 { ArcadeView() }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                // Custom Floating Tab Bar
                GlassCard {
                    HStack(spacing: 0) {
                        TabButton(icon: "house.fill", title: "Home", isSelected: selectedTab == 0) { selectedTab = 0 }
                        TabButton(icon: "waveform.path.ecg", title: "Session", isSelected: selectedTab == 1) { selectedTab = 1 }
                        TabButton(icon: "sparkles", title: "Meditate", isSelected: selectedTab == 2) { selectedTab = 2 }
                        TabButton(icon: "gamecontroller.fill", title: "Arcade", isSelected: selectedTab == 3) { selectedTab = 3 }
                    }
                    .padding(.vertical, 8)
                }
                .frame(height: 80)
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
            if !engine.isConnected {
                ConnectDeviceView {
                    engine.connectDevice()
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - SUBVIEWS

struct DashboardView: View {
    @ObservedObject var engine: NeuroEngine
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Hero Card
                GlassCard {
                    VStack(alignment: .leading, spacing: 15) {
                        HStack {
                            VStack(alignment: .leading) {
                                Text("Ready to Sync?")
                                    .font(.title2)
                                    .bold()
                                    .foregroundStyle(.white)
                                Text("Last session: 4 hours ago")
                                    .font(.caption)
                                    .foregroundStyle(.gray)
                            }
                            Spacer()
                            if !engine.isConnected {
                                Button(action: { engine.connectDevice() }) {
                                    Text("CONNECT")
                                        .font(.caption.bold())
                                }
                                .buttonStyle(PrimaryGlassButtonStyle())
                            } else {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(AppTheme.primary)
                                    .font(.title)
                            }
                        }
                        
                        Divider().background(.white.opacity(0.2))
                        
                        HStack {
                            MetricCompact(label: "Cog Battery", value: "\(engine.cognitiveBattery)%", icon: "brain.head.profile")
                            Spacer()
                            MetricCompact(label: "Heart Rate", value: "\(engine.heartRate) bpm", icon: "heart.fill")
                            Spacer()
                            MetricCompact(label: "EDA", value: String(format: "%.2f µS", engine.eda), icon: "waveform.path.ecg")
                        }
                    }
                }
                
                Text("Today's Insights")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                
                // Protocol Selector
                Text("Select Protocol")
                    .font(.headline)
                    .foregroundStyle(.gray)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading)
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 15) {
                        ProtocolCard(title: "Deep Work", desc: "Alpha suppression", color: AppTheme.primary)
                        ProtocolCard(title: "Calm", desc: "Theta enhancement", color: AppTheme.secondary)
                        ProtocolCard(title: "Focus", desc: "Beta boost", color: AppTheme.accent)
                    }
                    .padding(.horizontal)
                }
                
                // Recent Insight
                GlassCard {
                    HStack(spacing: 15) {
                        ZStack {
                            Circle().fill(AppTheme.secondary.opacity(0.2)).frame(width: 50, height: 50)
                            Image(systemName: "lightbulb.fill").foregroundStyle(AppTheme.secondary)
                        }
                        VStack(alignment: .leading) {
                            Text("Insight")
                                .font(.caption)
                                .bold()
                                .foregroundStyle(AppTheme.secondary)
                            Text("Your focus peaks at 10:00 AM.")
                                .font(.subheadline)
                                .foregroundStyle(.white)
                        }
                        Spacer()
                    }
                }
            }
            .padding(.top)
        }
    }
}

struct SessionView: View {
    @ObservedObject var engine: NeuroEngine
    @State private var isSessionActive = false
    @State private var showSummary = false
    @State private var finalScore: Double = 0
    @State private var finalDuration: TimeInterval = 0
    
    var body: some View {
        VStack {
            if isSessionActive {
                // LIVE SESSION UI
                VStack(spacing: 30) {
                    // Top Bar
                    HStack {
                        VStack(alignment: .leading) {
                            Text("LIVE SESSION")
                                .font(.caption)
                                .tracking(2)
                                .foregroundStyle(.gray)
                            Text(timeString(time: engine.sessionDuration))
                                .font(.system(size: 40, weight: .light, design: .monospaced))
                        }
                        Spacer()
                        Button(action: {
                            withAnimation {
                                isSessionActive = false
                                engine.stopSession()
                                finalScore = engine.currentFocusScore
                                finalDuration = engine.sessionDuration
                                showSummary = true
                            }
                        }) {
                            Image(systemName: "stop.circle.fill")
                                .font(.system(size: 50))
                                .foregroundStyle(.red)
                        }
                    }
                    .padding()
                    
                    HStack(spacing: 16) {
                        GlassCard {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Heart Rate")
                                    .font(.caption)
                                    .foregroundStyle(.gray)
                                Text("\(engine.heartRate) bpm")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                            }
                        }
                        GlassCard {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("EDA")
                                    .font(.caption)
                                    .foregroundStyle(.gray)
                                Text(String(format: "%.2f µS", engine.eda))
                                    .font(.headline)
                                    .foregroundStyle(.white)
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    // Main Visualization (The Brain Ring)
                    ZStack {
                        // Background tracks
                        Circle()
                            .stroke(Color.white.opacity(0.1), lineWidth: 20)
                            .frame(width: 250, height: 250)
                        
                        // Active Progress
                        Circle()
                            .trim(from: 0, to: engine.currentFocusScore / 100)
                            .stroke(
                                AngularGradient(
                                    gradient: Gradient(colors: [AppTheme.secondary, AppTheme.primary]),
                                    center: .center
                                ),
                                style: StrokeStyle(lineWidth: 20, lineCap: .round)
                            )
                            .frame(width: 250, height: 250)
                            .rotationEffect(.degrees(-90))
                            .animation(.linear(duration: 0.5), value: engine.currentFocusScore)
                        
                        // Center Info
                        VStack {
                            Text(String(format: "%.0f", engine.currentFocusScore))
                                .font(.system(size: 60, weight: .bold))
                            Text("FOCUS")
                                .font(.caption)
                                .tracking(4)
                            
                            // Stimulation Indicator
                            if engine.isStimulating {
                                Text("⚡ STIM ACTIVE")
                                    .font(.caption2)
                                    .bold()
                                    .padding(6)
                                    .background(AppTheme.accent.opacity(0.8))
                                    .cornerRadius(8)
                                    .transition(.scale.combined(with: .opacity))
                            }
                        }
                    }
                    
                    // Real-time Chart
                    GlassCard {
                        VStack(alignment: .leading) {
                            Text("EEG BANDPOWER (ALPHA/THETA)")
                                .font(.caption2)
                                .foregroundStyle(.gray)
                            
                            Chart {
                                ForEach(Array(engine.liveData.enumerated()), id: \.offset) { index, point in
                                    LineMark(
                                        x: .value("Time", index),
                                        y: .value("Focus", point.focusScore)
                                    )
                                    .interpolationMethod(.catmullRom)
                                    .foregroundStyle(
                                        LinearGradient(colors: [AppTheme.secondary, AppTheme.primary], startPoint: .bottom, endPoint: .top)
                                    )
                                    
                                    AreaMark(
                                        x: .value("Time", index),
                                        y: .value("Focus", point.focusScore)
                                    )
                                    .interpolationMethod(.catmullRom)
                                    .foregroundStyle(
                                        LinearGradient(colors: [AppTheme.secondary.opacity(0.3), .clear], startPoint: .top, endPoint: .bottom)
                                    )
                                }
                            }
                            .chartYAxis(.hidden)
                            .chartXAxis(.hidden)
                            .frame(height: 100)
                        }
                    }
                    
                    // State Badge
                    Text(engine.currentState.rawValue.uppercased())
                        .font(.headline)
                        .tracking(2)
                        .foregroundStyle(stateColor(for: engine.currentState))
                        .padding()
                        .background(.ultraThinMaterial)
                        .cornerRadius(20)
                }
            } else {
                // PRE-SESSION START
                VStack(spacing: 20) {
                    Spacer()
                    
                    ZStack {
                        Circle()
                            .fill(AppTheme.primary.opacity(0.1))
                            .frame(width: 200, height: 200)
                            .blur(radius: 20)
                        
                        Button(action: {
                            if engine.isConnected {
                                withAnimation {
                                    isSessionActive = true
                                    engine.startSession()
                                }
                            }
                        }) {
                            Text("START")
                                .font(.system(size: 24, weight: .bold, design: .monospaced))
                                .foregroundStyle(.white)
                                .frame(width: 140, height: 140)
                                .background(
                                    Circle()
                                        .fill(.ultraThinMaterial)
                                        .shadow(color: AppTheme.primary.opacity(0.5), radius: 20, x: 0, y: 0)
                                )
                                .overlay(
                                    Circle()
                                        .stroke(AppTheme.primary, lineWidth: 2)
                                        .scaleEffect(engine.isConnected ? 1.1 : 1.0)
                                        .opacity(engine.isConnected ? 0.5 : 0)
                                        .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: engine.isConnected)
                                )
                        }
                        .disabled(!engine.isConnected)
                    }
                    
                    if !engine.isConnected {
                        Text("Connect Headset First")
                            .font(.caption)
                            .foregroundStyle(.gray)
                    } else {
                        Text("Ready for Protocol 01")
                            .font(.caption)
                            .foregroundStyle(AppTheme.primary)
                    }
                    
                    Spacer()
                }
            }
        }
        .padding()
        .sheet(isPresented: $showSummary) {
            SessionSummaryView(score: finalScore, duration: finalDuration)
        }
    }
    
    func timeString(time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    func stateColor(for state: BrainState) -> Color {
        switch state {
        case .focused, .flow: return AppTheme.primary
        case .distracted: return .yellow
        case .artifact: return .red
        }
    }
}
struct SessionSummaryView: View {
    let score: Double
    let duration: TimeInterval

    private var durationString: String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var body: some View {
        ZStack {
            AnimatedMeshBackground()

            VStack(spacing: 24) {
                Text("Session Complete")
                    .font(.title2.bold())
                    .foregroundStyle(.white)

                GlassCard(style: .primary) {
                    VStack(spacing: 16) {
                        Text("FOCUS SCORE")
                            .font(.caption)
                            .foregroundStyle(.gray)

                        Text(String(format: "%.0f", score))
                            .font(.system(size: 54, weight: .bold, design: .rounded))

                        Divider()
                            .background(Color.white.opacity(0.2))

                        HStack {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Duration")
                                    .font(.caption)
                                    .foregroundStyle(.gray)
                                Text(durationString)
                                    .font(.headline)
                                    .foregroundStyle(.white)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 6) {
                                Text("Status")
                                    .font(.caption)
                                    .foregroundStyle(.gray)
                                Text(score > 70 ? "Strong Focus" : "Warming Up")
                                    .font(.headline)
                                    .foregroundStyle(score > 70 ? AppTheme.primary : .yellow)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                }

                Spacer()
            }
            .padding()
        }
    }
}
struct HistoryView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Recent Sessions")
                    .font(.title2)
                    .bold()
                    .foregroundStyle(.white)
                
                ForEach(0..<5) { _ in
                    GlassCard {
                        HStack {
                            VStack(alignment: .leading) {
                                Text("Deep Work Protocol")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                Text("Tue, Nov 24 • 25 min")
                                    .font(.caption)
                                    .foregroundStyle(.gray)
                            }
                            Spacer()
                            VStack(alignment: .trailing) {
                                Text("84")
                                    .font(.title3)
                                    .bold()
                                    .foregroundStyle(AppTheme.primary)
                                Text("Score")
                                    .font(.caption2)
                                    .foregroundStyle(.gray)
                            }
                        }
                    }
                }
            }
            .padding()
            .padding(.top)
        }
    }
}

struct MeditationView: View {
    private let goals: [(title: String, subtitle: String, icon: String)] = [
        ("Reduce Stress", "Guided calming sessions", "wind"),
        ("Improve Focus", "Stay locked into tasks", "target"),
        ("Deep Sleep", "Wind down your brain", "moon.zzz.fill"),
        ("Morning Energy", "Start sharp, not fried", "sun.max.fill")
    ]
    
    private let columns = [GridItem(.flexible()), GridItem(.flexible())]
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Good Evening, Abdul")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                
                Text("Meditation & Neurofeedback")
                    .font(.subheadline)
                    .foregroundStyle(.gray)
                
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(goals, id: \.title) { goal in
                        GlassCard {
                            VStack(alignment: .leading, spacing: 8) {
                                Image(systemName: goal.icon)
                                    .font(.title2)
                                    .foregroundStyle(AppTheme.primary)
                                Text(goal.title)
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                Text(goal.subtitle)
                                    .font(.caption)
                                    .foregroundStyle(.gray)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .frame(height: 130)
                        }
                    }
                }
                
                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Neurofeedback Challenge")
                            .font(.headline)
                            .foregroundStyle(.white)
                        Text("Maintain a high calm score for 5 minutes.")
                            .font(.caption)
                            .foregroundStyle(.gray)
                        Button {
                            // Hook into a specific protocol or session in future
                        } label: {
                            Text("Begin Challenge")
                                .font(.subheadline.bold())
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(PrimaryGlassButtonStyle())
                    }
                }
            }
            .padding()
            .padding(.top)
        }
    }
}

struct ArcadeView: View {
    struct Game: Identifiable {
        let id = UUID()
        let name: String
        let tag: String
        let detail: String
    }
    
    private let games: [Game] = [
        .init(name: "Mind Racer", tag: "Focus", detail: "High score: 13,200"),
        .init(name: "Calm Garden", tag: "Calm", detail: "Longest streak: 26 min"),
        .init(name: "Zen Waves", tag: "Relax", detail: "Best time: 27:32"),
        .init(name: "Echoic Memory", tag: "Memory", detail: "Level 14"),
        .init(name: "Pattern Matrix", tag: "Working Memory", detail: "Score: 8,400")
    ]
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Neuro Arcade")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                
                Text("Train different cognitive systems through short games.")
                    .font(.caption)
                    .foregroundStyle(.gray)
                
                ForEach(games) { game in
                    GlassCard {
                        HStack(spacing: 16) {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(AppTheme.primary.opacity(0.2))
                                .frame(width: 70, height: 70)
                                .overlay(
                                    Text(game.tag.prefix(3).uppercased())
                                        .font(.caption.bold())
                                        .foregroundStyle(AppTheme.primary)
                                )
                            
                            VStack(alignment: .leading, spacing: 6) {
                                Text(game.name)
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                Text(game.tag)
                                    .font(.caption)
                                    .foregroundStyle(.gray)
                                Text(game.detail)
                                    .font(.caption2)
                                    .foregroundStyle(.gray)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundStyle(.gray)
                        }
                    }
                }
            }
            .padding()
            .padding(.top)
        }
    }
}

// MARK: - HELPER COMPONENTS

struct TabButton: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundStyle(isSelected ? AppTheme.primary : .gray)
                
                if isSelected {
                    Circle()
                        .fill(AppTheme.primary)
                        .frame(width: 4, height: 4)
                }
            }
            .frame(maxWidth: .infinity)
            .scaleEffect(isSelected ? 1.1 : 1.0)
            .animation(
                .spring(response: 0.35, dampingFraction: 0.75),
                value: isSelected
            )
        }
    }
}

struct DeviceStatusBadge: View {
    @ObservedObject var engine: NeuroEngine
    
    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(engine.isConnected ? Color.green : Color.red)
                .frame(width: 8, height: 8)
            Text(engine.isConnected ? "CONNECTED" : "OFFLINE")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(engine.isConnected ? .white : .gray)
            if engine.isConnected {
                Image(systemName: "battery.75")
                    .font(.system(size: 12))
                    .foregroundStyle(.white)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(.ultraThinMaterial)
        .cornerRadius(20)
    }
}

struct MetricCompact: View {
    let label: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 5) {
            Image(systemName: icon)
                .font(.headline)
                .foregroundStyle(AppTheme.primary)
            Text(value)
                .font(.headline)
                .bold()
                .foregroundStyle(.white)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.gray)
        }
    }
}

struct ProtocolCard: View {
    let title: String
    let desc: String
    let color: Color
    
    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Circle()
                    .fill(color)
                    .frame(width: 10, height: 10)
                Text(title)
                    .font(.headline)
                    .bold()
                    .foregroundStyle(.white)
                Text(desc)
                    .font(.caption)
                    .foregroundStyle(.gray)
            }
            .frame(width: 120, height: 100)
        }
    }
}

struct PrimaryGlassButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 24)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        LinearGradient(
                            colors: [
                                AppTheme.primary.opacity(0.9),
                                AppTheme.secondary.opacity(0.9)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        .opacity(configuration.isPressed ? 0.8 : 0.5)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .strokeBorder(Color.white.opacity(0.3), lineWidth: 1)
                    )
                    .shadow(
                        color: AppTheme.primary.opacity(configuration.isPressed ? 0.4 : 0.7),
                        radius: configuration.isPressed ? 6 : 18,
                        x: 0,
                        y: configuration.isPressed ? 4 : 12
                    )
            )
            .foregroundStyle(.black)
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(
                .spring(response: 0.3, dampingFraction: 0.7),
                value: configuration.isPressed
            )
    }
}

#Preview {
    ContentView()
}

// Add connect overlay view
struct ConnectDeviceView: View {
    let onScan: () -> Void
    
    var body: some View {
        ZStack {
            AppTheme.background.opacity(0.9)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Spacer()
                
                Image(systemName: "bolt.horizontal.circle.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(AppTheme.primary)
                
                Text("Connect Your Device")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                
                Text("Turn on your wearable and place it near your phone to begin pairing.")
                    .font(.subheadline)
                    .foregroundStyle(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                
                Button(action: onScan) {
                    Text("Scan for Devices")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryGlassButtonStyle())
                .padding(.horizontal, 40)
                
                Spacer()
            }
        }
        .transition(.opacity)
    }
}
