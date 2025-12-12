//
//  EchoTapsView.swift
//  DF771
//

import SwiftUI

struct EchoTapsView: View {
    @EnvironmentObject var gameManager: GameManager
    @Environment(\.dismiss) var dismiss
    
    let difficulty: Difficulty
    let level: Int
    
    @State private var shapes: [EchoShape] = []
    @State private var score = 0
    @State private var combo = 0
    @State private var maxCombo = 0
    @State private var missedShapes = 0
    @State private var gameState: EchoGameState = .ready
    @State private var timeRemaining: Double = 30
    @State private var earnedShards = 0
    @State private var gameSize: CGSize = .zero
    @State private var ripples: [RippleEffect] = []
    @State private var shapeTimer: Timer?
    @State private var gameTimer: Timer?
    
    private var maxMisses: Int {
        switch difficulty {
        case .beginner: return 10
        case .adept: return 7
        case .master: return 5
        }
    }
    
    private var shapeDuration: Double {
        let base: Double
        switch difficulty {
        case .beginner: base = 2.0
        case .adept: base = 1.5
        case .master: base = 1.0
        }
        return max(0.5, base - Double(level - 1) * 0.1)
    }
    
    private var spawnInterval: Double {
        switch difficulty {
        case .beginner: return 1.2
        case .adept: return 0.9
        case .master: return 0.6
        }
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                AnimatedBackground()
                
                VStack(spacing: 0) {
                    // Header
                    GameHeader(
                        title: "Level \(level)",
                        shards: gameManager.arcaneShards,
                        onBack: {
                            stopGame()
                            dismiss()
                        }
                    )
                    .padding(.top, geometry.safeAreaInsets.top)
                    
                    // Stats bar
                    HStack {
                        StatBadge(icon: "flame.fill", value: "\(combo)x", color: AppColors.accentPrimary)
                        Spacer()
                        StatBadge(icon: "star.fill", value: "\(score)", color: .yellow)
                        Spacer()
                        StatBadge(icon: "xmark.circle.fill", value: "\(missedShapes)/\(maxMisses)", color: AppColors.accentSecondary)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    
                    // Game area
                    GeometryReader { gameGeometry in
                        ZStack {
                            // Background
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.black.opacity(0.3))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(AppColors.accentSecondary.opacity(0.3), lineWidth: 2)
                                )
                            
                            // Ripple effects
                            ForEach(ripples) { ripple in
                                RippleView(ripple: ripple)
                            }
                            
                            // Shapes
                            ForEach(shapes) { shape in
                                EchoShapeView(shape: shape, onTap: {
                                    tapShape(shape)
                                })
                            }
                            
                            // Ready overlay
                            if gameState == .ready {
                                VStack(spacing: 20) {
                                    Text("Tap the shapes before they fade!")
                                        .font(.system(size: 16, weight: .medium, design: .rounded))
                                        .foregroundColor(.white.opacity(0.8))
                                    
                                    ArcaneButton(title: "Start") {
                                        startGame(in: gameGeometry.size)
                                    }
                                    .frame(maxWidth: 200)
                                }
                            }
                        }
                        .onAppear {
                            gameSize = gameGeometry.size
                        }
                    }
                    .padding(20)
                    
                    // Bottom area
                    if gameState == .won || gameState == .lost {
                        VStack(spacing: 16) {
                            if gameState == .won {
                                HStack(spacing: 8) {
                                    Image(systemName: "diamond.fill")
                                        .foregroundColor(AppColors.accentPrimary)
                                    Text("+\(earnedShards) Shards")
                                        .font(.system(size: 20, weight: .bold, design: .rounded))
                                        .foregroundColor(AppColors.accentPrimary)
                                }
                                
                                Text("Best Combo: \(maxCombo)x")
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                                    .foregroundColor(.white.opacity(0.7))
                            } else {
                                Text("Too many missed shapes!")
                                    .font(.system(size: 18, weight: .medium, design: .rounded))
                                    .foregroundColor(AppColors.accentSecondary)
                            }
                            
                            HStack(spacing: 16) {
                                SecondaryButton(title: "Back") {
                                    dismiss()
                                }
                                .frame(maxWidth: 150)
                                
                                ArcaneButton(title: gameState == .won ? "Continue" : "Try Again") {
                                    if gameState == .won {
                                        dismiss()
                                    } else {
                                        resetGame()
                                    }
                                }
                                .frame(maxWidth: 200)
                            }
                            .padding(.horizontal, 20)
                        }
                        .padding(.bottom, max(geometry.safeAreaInsets.bottom, 20))
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }
                }
            }
            .ignoresSafeArea()
        }
        .onDisappear {
            stopGame()
        }
    }
    
    private func startGame(in size: CGSize) {
        gameState = .playing
        score = 0
        combo = 0
        maxCombo = 0
        missedShapes = 0
        shapes = []
        timeRemaining = 30
        
        // Spawn shapes periodically
        shapeTimer = Timer.scheduledTimer(withTimeInterval: spawnInterval, repeats: true) { _ in
            spawnShape(in: size)
        }
        
        // Game timer
        gameTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            updateGame()
        }
    }
    
    private func stopGame() {
        shapeTimer?.invalidate()
        shapeTimer = nil
        gameTimer?.invalidate()
        gameTimer = nil
    }
    
    private func resetGame() {
        stopGame()
        shapes = []
        gameState = .ready
    }
    
    private func spawnShape(in size: CGSize) {
        guard gameState == .playing else { return }
        
        let padding: CGFloat = 60
        let shapeSize = CGFloat.random(in: 50...80)
        
        let shape = EchoShape(
            position: CGPoint(
                x: CGFloat.random(in: padding...(size.width - padding)),
                y: CGFloat.random(in: padding...(size.height - padding))
            ),
            size: shapeSize,
            duration: shapeDuration,
            shapeType: EchoShapeType.allCases.randomElement() ?? .circle
        )
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            shapes.append(shape)
        }
        
        // Schedule shape expiration
        DispatchQueue.main.asyncAfter(deadline: .now() + shapeDuration) {
            expireShape(shape)
        }
    }
    
    private func expireShape(_ shape: EchoShape) {
        guard gameState == .playing else { return }
        
        if let index = shapes.firstIndex(where: { $0.id == shape.id }) {
            _ = withAnimation(.easeOut(duration: 0.2)) {
                shapes.remove(at: index)
            }
            missedShapes += 1
            combo = 0
            
            if missedShapes >= maxMisses {
                loseGame()
            }
        }
    }
    
    private func tapShape(_ shape: EchoShape) {
        guard gameState == .playing else { return }
        
        if let index = shapes.firstIndex(where: { $0.id == shape.id }) {
            // Add ripple effect
            let ripple = RippleEffect(position: shape.position, color: AppColors.accentSecondary)
            ripples.append(ripple)
            
            // Remove ripple after animation
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                ripples.removeAll { $0.id == ripple.id }
            }
            
            // Remove shape
            _ = withAnimation(.easeOut(duration: 0.15)) {
                shapes.remove(at: index)
            }
            
            // Update score
            combo += 1
            maxCombo = max(maxCombo, combo)
            let points = 10 + (combo - 1) * 5
            score += points
            
            // Check win condition (survive for full duration and get minimum score)
            if timeRemaining <= 0 {
                checkWinCondition()
            }
        }
    }
    
    private func updateGame() {
        guard gameState == .playing else { return }
        
        timeRemaining -= 0.1
        
        if timeRemaining <= 0 {
            checkWinCondition()
        }
    }
    
    private func checkWinCondition() {
        let requiredScore: Int
        switch difficulty {
        case .beginner: requiredScore = 100 + level * 20
        case .adept: requiredScore = 150 + level * 30
        case .master: requiredScore = 200 + level * 50
        }
        
        if score >= requiredScore {
            winGame()
        } else {
            loseGame()
        }
    }
    
    private func winGame() {
        stopGame()
        gameState = .won
        
        let comboBonus = maxCombo >= 10 ? 10 : (maxCombo >= 5 ? 5 : 0)
        earnedShards = difficulty.shardReward + comboBonus
        
        gameManager.completeLevel(gameType: .echoTaps, difficulty: difficulty, level: level, bonusShards: comboBonus)
    }
    
    private func loseGame() {
        stopGame()
        gameState = .lost
    }
}

enum EchoGameState {
    case ready, playing, won, lost
}

enum EchoShapeType: CaseIterable {
    case circle, diamond, hexagon
}

struct EchoShape: Identifiable {
    let id = UUID()
    let position: CGPoint
    let size: CGFloat
    let duration: Double
    let shapeType: EchoShapeType
    var createdAt = Date()
}

struct RippleEffect: Identifiable {
    let id = UUID()
    let position: CGPoint
    let color: Color
}

struct EchoShapeView: View {
    let shape: EchoShape
    let onTap: () -> Void
    
    @State private var opacity: Double = 0
    @State private var scale: CGFloat = 0.5
    @State private var glowIntensity: Double = 0
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                // Glow
                shapeContent
                    .foregroundColor(AppColors.accentPrimary.opacity(0.3))
                    .blur(radius: 10)
                    .scaleEffect(1.3)
                
                // Main shape
                shapeContent
                    .foregroundColor(AppColors.accentPrimary)
                    .shadow(color: AppColors.accentPrimary.opacity(glowIntensity), radius: 10)
            }
            .frame(width: shape.size, height: shape.size)
        }
        .buttonStyle(PlainButtonStyle())
        .position(shape.position)
        .opacity(opacity)
        .scaleEffect(scale)
        .onAppear {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                opacity = 1
                scale = 1
            }
            withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                glowIntensity = 0.8
            }
            
            // Fade out before expiration
            withAnimation(.easeIn(duration: shape.duration * 0.3).delay(shape.duration * 0.7)) {
                opacity = 0.3
                scale = 0.8
            }
        }
    }
    
    @ViewBuilder
    var shapeContent: some View {
        switch shape.shapeType {
        case .circle:
            Circle()
        case .diamond:
            Rectangle()
                .rotationEffect(.degrees(45))
        case .hexagon:
            HexagonShape()
        }
    }
}

struct HexagonShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        
        for i in 0..<6 {
            let angle = CGFloat(i) * .pi / 3 - .pi / 2
            let point = CGPoint(
                x: center.x + cos(angle) * radius,
                y: center.y + sin(angle) * radius
            )
            if i == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.closeSubpath()
        return path
    }
}

struct RippleView: View {
    let ripple: RippleEffect
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 1
    
    var body: some View {
        Circle()
            .stroke(ripple.color, lineWidth: 3)
            .frame(width: 100, height: 100)
            .scaleEffect(scale)
            .opacity(opacity)
            .position(ripple.position)
            .onAppear {
                withAnimation(.easeOut(duration: 0.5)) {
                    scale = 2
                    opacity = 0
                }
            }
    }
}

struct StatBadge: View {
    let icon: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            Capsule()
                .fill(Color.black.opacity(0.3))
                .overlay(
                    Capsule()
                        .stroke(color.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

