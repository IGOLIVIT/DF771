//
//  ArcanePathwaysView.swift
//  DF771
//

import SwiftUI

struct ArcanePathwaysView: View {
    @EnvironmentObject var gameManager: GameManager
    @Environment(\.dismiss) var dismiss
    
    let difficulty: Difficulty
    let level: Int
    
    @State private var spherePosition: CGPoint = .zero
    @State private var dragStartSpherePosition: CGPoint = .zero
    @State private var startPosition: CGPoint = .zero
    @State private var endPosition: CGPoint = .zero
    @State private var obstacles: [PathObstacle] = []
    @State private var pathWidth: CGFloat = 40
    @State private var gameState: PathGameState = .ready
    @State private var showMazeAnimation = false
    @State private var showCompletionAnimation = false
    @State private var earnedShards = 0
    @State private var mazeSize: CGSize = .zero
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                AnimatedBackground()
                
                VStack(spacing: 0) {
                    // Header
                    GameHeader(
                        title: "Level \(level)",
                        shards: gameManager.arcaneShards,
                        onBack: { dismiss() }
                    )
                    .padding(.top, geometry.safeAreaInsets.top)
                    
                    // Game area
                    GeometryReader { gameGeometry in
                        ZStack {
                            // Maze background
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.black.opacity(0.3))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(AppColors.accentSecondary.opacity(0.3), lineWidth: 2)
                                )
                            
                            // Draw maze
                            MazeView(
                                obstacles: obstacles,
                                startPosition: startPosition,
                                endPosition: endPosition,
                                sphereRadius: 15,
                                showAnimation: showMazeAnimation
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 18))
                            
                            // Player sphere
                            if gameState == .playing || gameState == .ready {
                                SphereView(isCompleting: false)
                                    .position(spherePosition)
                            }
                            
                            // End goal
                            GoalView()
                                .position(endPosition)
                            
                            // Completion animation
                            if showCompletionAnimation {
                                CompletionSparkles(position: spherePosition)
                            }
                            
                            // Instructions overlay
                            if gameState == .ready {
                                VStack {
                                    Spacer()
                                    Text("Drag to navigate the sphere to the goal")
                                        .font(.system(size: 14, weight: .medium, design: .rounded))
                                        .foregroundColor(.white.opacity(0.8))
                                        .padding(.horizontal, 20)
                                        .padding(.vertical, 10)
                                        .background(
                                            Capsule()
                                                .fill(Color.black.opacity(0.5))
                                        )
                                        .padding(.bottom, 20)
                                }
                            }
                        }
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    handleDrag(value: value, in: gameGeometry.size)
                                }
                                .onEnded { _ in
                                    dragStartSpherePosition = spherePosition
                                }
                        )
                        .onAppear {
                            mazeSize = gameGeometry.size
                            setupMaze(in: gameGeometry.size)
                        }
                    }
                    .padding(20)
                    
                    // Bottom area
                    if gameState == .won {
                        VStack(spacing: 16) {
                            HStack(spacing: 8) {
                                Image(systemName: "diamond.fill")
                                    .foregroundColor(AppColors.accentPrimary)
                                Text("+\(earnedShards) Shards")
                                    .font(.system(size: 20, weight: .bold, design: .rounded))
                                    .foregroundColor(AppColors.accentPrimary)
                            }
                            
                            HStack(spacing: 16) {
                                SecondaryButton(title: "Back") {
                                    dismiss()
                                }
                                .frame(maxWidth: 150)
                                
                                ArcaneButton(title: "Continue") {
                                    dismiss()
                                }
                                .frame(maxWidth: 200)
                            }
                            .padding(.horizontal, 20)
                        }
                        .padding(.bottom, max(geometry.safeAreaInsets.bottom, 20))
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                    } else if gameState == .lost {
                        VStack(spacing: 16) {
                            Text("You touched the wall!")
                                .font(.system(size: 18, weight: .medium, design: .rounded))
                                .foregroundColor(AppColors.accentSecondary)
                            
                            ArcaneButton(title: "Try Again") {
                                resetLevel()
                            }
                            .frame(maxWidth: 200)
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, max(geometry.safeAreaInsets.bottom, 20))
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }
                }
            }
            .ignoresSafeArea()
        }
    }
    
    private func setupMaze(in size: CGSize) {
        let padding: CGFloat = 50
        startPosition = CGPoint(x: padding, y: size.height / 2)
        endPosition = CGPoint(x: size.width - padding, y: size.height / 2)
        spherePosition = startPosition
        dragStartSpherePosition = startPosition
        
        // Generate obstacles based on difficulty and level
        obstacles = generateObstacles(in: size)
        
        withAnimation(.easeOut(duration: 1.0)) {
            showMazeAnimation = true
        }
    }
    
    private func generateObstacles(in size: CGSize) -> [PathObstacle] {
        var newObstacles: [PathObstacle] = []
        
        let obstacleCount: Int
        switch difficulty {
        case .beginner: obstacleCount = 3 + level
        case .adept: obstacleCount = 5 + level
        case .master: obstacleCount = 7 + level * 2
        }
        
        let safeZoneStart: CGFloat = 80
        let safeZoneEnd = size.width - 80
        
        for i in 0..<obstacleCount {
            let xPosition = safeZoneStart + (CGFloat(i + 1) / CGFloat(obstacleCount + 1)) * (safeZoneEnd - safeZoneStart)
            let yVariance = size.height * 0.3
            let yOffset = CGFloat.random(in: -yVariance...yVariance)
            
            let width = CGFloat.random(in: 20...50)
            let height = CGFloat.random(in: 40...min(size.height * 0.4, 120))
            
            let obstacle = PathObstacle(
                rect: CGRect(
                    x: xPosition - width/2,
                    y: size.height/2 + yOffset - height/2,
                    width: width,
                    height: height
                )
            )
            newObstacles.append(obstacle)
        }
        
        return newObstacles
    }
    
    private func handleDrag(value: DragGesture.Value, in size: CGSize) {
        guard gameState == .playing || gameState == .ready else { return }
        
        if gameState == .ready {
            gameState = .playing
            dragStartSpherePosition = spherePosition
        }
        
        // Calculate new position based on drag translation from start position
        let translation = value.translation
        var newPosition = CGPoint(
            x: dragStartSpherePosition.x + translation.width,
            y: dragStartSpherePosition.y + translation.height
        )
        
        // Clamp to bounds
        let sphereRadius: CGFloat = 15
        newPosition.x = max(sphereRadius, min(size.width - sphereRadius, newPosition.x))
        newPosition.y = max(sphereRadius, min(size.height - sphereRadius, newPosition.y))
        
        // Check collision with obstacles
        for obstacle in obstacles {
            let expandedRect = obstacle.rect.insetBy(dx: -sphereRadius, dy: -sphereRadius)
            if expandedRect.contains(newPosition) {
                // Collision detected
                withAnimation(.easeOut(duration: 0.3)) {
                    gameState = .lost
                }
                return
            }
        }
        
        spherePosition = newPosition
        
        // Check if reached goal
        let distanceToGoal = hypot(spherePosition.x - endPosition.x, spherePosition.y - endPosition.y)
        if distanceToGoal < 35 {
            completeLevel()
        }
    }
    
    private func completeLevel() {
        gameState = .won
        earnedShards = difficulty.shardReward
        
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            showCompletionAnimation = true
        }
        
        gameManager.completeLevel(gameType: .arcanePathways, difficulty: difficulty, level: level)
    }
    
    private func resetLevel() {
        showMazeAnimation = false
        showCompletionAnimation = false
        obstacles = []
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            setupMaze(in: mazeSize)
            gameState = .ready
        }
    }
}

enum PathGameState {
    case ready, playing, won, lost
}

struct PathObstacle: Identifiable {
    let id = UUID()
    let rect: CGRect
}

struct MazeView: View {
    let obstacles: [PathObstacle]
    let startPosition: CGPoint
    let endPosition: CGPoint
    let sphereRadius: CGFloat
    let showAnimation: Bool
    
    var body: some View {
        ZStack {
            // Obstacles
            ForEach(Array(obstacles.enumerated()), id: \.element.id) { index, obstacle in
                RoundedRectangle(cornerRadius: 8)
                    .fill(
                        LinearGradient(
                            colors: [AppColors.accentSecondary, AppColors.accentSecondary.opacity(0.7)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: obstacle.rect.width, height: obstacle.rect.height)
                    .position(x: obstacle.rect.midX, y: obstacle.rect.midY)
                    .shadow(color: AppColors.accentSecondary.opacity(0.5), radius: 8)
                    .opacity(showAnimation ? 1 : 0)
                    .scaleEffect(showAnimation ? 1 : 0.5)
                    .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(Double(index) * 0.05), value: showAnimation)
            }
        }
    }
}

struct SphereView: View {
    let isCompleting: Bool
    @State private var glowAnimation = false
    
    var body: some View {
        ZStack {
            // Outer glow
            Circle()
                .fill(AppColors.accentPrimary.opacity(0.4))
                .frame(width: 40, height: 40)
                .blur(radius: 10)
            
            // Main sphere
            Circle()
                .fill(
                    RadialGradient(
                        colors: [AppColors.accentPrimary, AppColors.accentPrimary.opacity(0.8)],
                        center: .topLeading,
                        startRadius: 0,
                        endRadius: 20
                    )
                )
                .frame(width: 30, height: 30)
                .shadow(color: AppColors.accentPrimary.opacity(glowAnimation ? 0.8 : 0.5), radius: glowAnimation ? 12 : 8)
            
            // Highlight
            Circle()
                .fill(Color.white.opacity(0.4))
                .frame(width: 10, height: 10)
                .offset(x: -5, y: -5)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1).repeatForever(autoreverses: true)) {
                glowAnimation = true
            }
        }
    }
}

struct GoalView: View {
    @State private var pulseAnimation = false
    @State private var rotateAnimation = false
    
    var body: some View {
        ZStack {
            // Pulsing ring
            Circle()
                .stroke(AppColors.accentPrimary.opacity(0.3), lineWidth: 3)
                .frame(width: pulseAnimation ? 60 : 40, height: pulseAnimation ? 60 : 40)
                .opacity(pulseAnimation ? 0 : 0.8)
            
            // Goal marker
            Image(systemName: "diamond.fill")
                .font(.system(size: 24))
                .foregroundColor(AppColors.accentPrimary)
                .rotationEffect(.degrees(rotateAnimation ? 360 : 0))
                .shadow(color: AppColors.accentPrimary.opacity(0.6), radius: 10)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.5).repeatForever(autoreverses: false)) {
                pulseAnimation = true
            }
            withAnimation(.linear(duration: 4).repeatForever(autoreverses: false)) {
                rotateAnimation = true
            }
        }
    }
}

struct CompletionSparkles: View {
    let position: CGPoint
    @State private var sparkles: [SparkleParticle] = []
    
    struct SparkleParticle: Identifiable {
        let id = UUID()
        var offset: CGSize
        var scale: CGFloat
        var opacity: Double
    }
    
    var body: some View {
        ForEach(sparkles) { sparkle in
            Image(systemName: "sparkle")
                .font(.system(size: 12))
                .foregroundColor(AppColors.accentPrimary)
                .scaleEffect(sparkle.scale)
                .opacity(sparkle.opacity)
                .offset(sparkle.offset)
                .position(position)
        }
        .onAppear {
            createSparkles()
        }
    }
    
    private func createSparkles() {
        for i in 0..<12 {
            let angle = Double(i) * .pi / 6
            let distance: CGFloat = 50
            
            let sparkle = SparkleParticle(
                offset: .zero,
                scale: 0.5,
                opacity: 1
            )
            sparkles.append(sparkle)
            
            let index = sparkles.count - 1
            
            withAnimation(.easeOut(duration: 0.8).delay(Double(i) * 0.02)) {
                sparkles[index].offset = CGSize(
                    width: cos(angle) * distance,
                    height: sin(angle) * distance
                )
                sparkles[index].scale = 1.5
                sparkles[index].opacity = 0
            }
        }
    }
}

struct GameHeader: View {
    let title: String
    let shards: Int
    let onBack: () -> Void
    
    var body: some View {
        HStack {
            Button(action: onBack) {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left")
                    Text("Back")
                }
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.8))
            }
            
            Spacer()
            
            Text(title)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            Spacer()
            
            ShardCounter(count: shards)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
    }
}

