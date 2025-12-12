//
//  ShardSequenceView.swift
//  DF771
//

import SwiftUI

struct ShardSequenceView: View {
    @EnvironmentObject var gameManager: GameManager
    @Environment(\.dismiss) var dismiss
    
    let difficulty: Difficulty
    let level: Int
    
    @State private var sequence: [Int] = []
    @State private var playerInput: [Int] = []
    @State private var activeGlyph: Int? = nil
    @State private var gameState: SequenceGameState = .ready
    @State private var isShowingSequence = false
    @State private var currentRound = 1
    @State private var earnedShards = 0
    @State private var showError = false
    
    private var gridSize: Int {
        switch difficulty {
        case .beginner: return 3
        case .adept: return 3
        case .master: return 4
        }
    }
    
    private var sequenceLength: Int {
        switch difficulty {
        case .beginner: return 3 + level
        case .adept: return 4 + level
        case .master: return 5 + level * 2
        }
    }
    
    private var glyphSymbols: [String] {
        ["✦", "◈", "◇", "△", "○", "□", "☆", "◆", "⬡", "⬢", "⬣", "⬟", "⬠", "◐", "◑", "◒"]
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
                        onBack: { dismiss() }
                    )
                    .padding(.top, geometry.safeAreaInsets.top)
                    
                    // Progress indicator
                    HStack(spacing: 4) {
                        ForEach(0..<sequenceLength, id: \.self) { index in
                            Circle()
                                .fill(index < playerInput.count ? AppColors.accentPrimary : Color.white.opacity(0.2))
                                .frame(width: 10, height: 10)
                        }
                    }
                    .padding(.top, 10)
                    
                    Spacer()
                    
                    // Grid
                    VStack(spacing: 12) {
                        ForEach(0..<gridSize, id: \.self) { row in
                            HStack(spacing: 12) {
                                ForEach(0..<gridSize, id: \.self) { col in
                                    let index = row * gridSize + col
                                    GlyphButton(
                                        symbol: glyphSymbols[index % glyphSymbols.count],
                                        isActive: activeGlyph == index,
                                        isError: showError && playerInput.last == index,
                                        canTap: gameState == .playerTurn && !isShowingSequence,
                                        gridSize: gridSize,
                                        geometry: geometry
                                    ) {
                                        handleTap(index: index)
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, geometry.size.width > 500 ? 80 : 24)
                    
                    Spacer()
                    
                    // Status/Instructions
                    VStack(spacing: 16) {
                        if gameState == .ready {
                            Text("Watch the sequence carefully")
                                .font(.system(size: 16, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.8))
                            
                            ArcaneButton(title: "Start") {
                                startGame()
                            }
                            .frame(maxWidth: 200)
                        } else if gameState == .showingSequence {
                            Text("Watch closely...")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                                .foregroundColor(AppColors.accentPrimary)
                        } else if gameState == .playerTurn {
                            Text("Repeat the pattern")
                                .font(.system(size: 16, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.8))
                        } else if gameState == .won {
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
                        } else if gameState == .lost {
                            Text("Wrong pattern!")
                                .font(.system(size: 18, weight: .medium, design: .rounded))
                                .foregroundColor(AppColors.accentSecondary)
                            
                            HStack(spacing: 16) {
                                SecondaryButton(title: "Back") {
                                    dismiss()
                                }
                                .frame(maxWidth: 150)
                                
                                ArcaneButton(title: "Try Again") {
                                    resetGame()
                                }
                                .frame(maxWidth: 200)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, max(geometry.safeAreaInsets.bottom, 30))
                }
            }
            .ignoresSafeArea()
        }
    }
    
    private func startGame() {
        generateSequence()
        showSequence()
    }
    
    private func resetGame() {
        sequence = []
        playerInput = []
        activeGlyph = nil
        gameState = .ready
        showError = false
        currentRound = 1
    }
    
    private func generateSequence() {
        sequence = (0..<sequenceLength).map { _ in
            Int.random(in: 0..<(gridSize * gridSize))
        }
    }
    
    private func showSequence() {
        gameState = .showingSequence
        isShowingSequence = true
        
        let displaySpeed: Double
        switch difficulty {
        case .beginner: displaySpeed = 0.8
        case .adept: displaySpeed = 0.6
        case .master: displaySpeed = 0.4
        }
        
        for (index, glyphIndex) in sequence.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * displaySpeed) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    activeGlyph = glyphIndex
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + displaySpeed * 0.6) {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        activeGlyph = nil
                    }
                }
            }
        }
        
        // After showing sequence, enable player input
        DispatchQueue.main.asyncAfter(deadline: .now() + Double(sequence.count) * displaySpeed + 0.3) {
            isShowingSequence = false
            gameState = .playerTurn
        }
    }
    
    private func handleTap(index: Int) {
        guard gameState == .playerTurn && !isShowingSequence else { return }
        
        playerInput.append(index)
        
        // Show tap animation
        withAnimation(.easeInOut(duration: 0.15)) {
            activeGlyph = index
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            withAnimation(.easeInOut(duration: 0.15)) {
                activeGlyph = nil
            }
        }
        
        // Check if correct
        let currentIndex = playerInput.count - 1
        if sequence[currentIndex] != index {
            // Wrong!
            showError = true
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                gameState = .lost
            }
            return
        }
        
        // Check if complete
        if playerInput.count == sequence.count {
            winGame()
        }
    }
    
    private func winGame() {
        gameState = .won
        earnedShards = difficulty.shardReward
        gameManager.completeLevel(gameType: .shardSequence, difficulty: difficulty, level: level)
    }
}

enum SequenceGameState {
    case ready, showingSequence, playerTurn, won, lost
}

struct GlyphButton: View {
    let symbol: String
    let isActive: Bool
    let isError: Bool
    let canTap: Bool
    let gridSize: Int
    let geometry: GeometryProxy
    let action: () -> Void
    
    @State private var isPressed = false
    
    private var buttonSize: CGFloat {
        let availableWidth = min(geometry.size.width - 48, 400)
        let spacing: CGFloat = 12 * CGFloat(gridSize - 1)
        return (availableWidth - spacing) / CGFloat(gridSize)
    }
    
    var body: some View {
        Button(action: {
            guard canTap else { return }
            withAnimation(.spring(response: 0.2, dampingFraction: 0.6)) {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.spring(response: 0.2, dampingFraction: 0.6)) {
                    isPressed = false
                }
                action()
            }
        }) {
            ZStack {
                // Background
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        isError ?
                        LinearGradient(
                            colors: [AppColors.accentSecondary, AppColors.accentSecondary.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ) :
                        isActive ?
                        LinearGradient(
                            colors: [AppColors.accentPrimary, AppColors.accentPrimary.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ) :
                        LinearGradient(
                            colors: [Color.white.opacity(0.15), Color.white.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                // Border
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        isActive ? AppColors.accentPrimary :
                        isError ? AppColors.accentSecondary :
                        Color.white.opacity(0.2),
                        lineWidth: isActive ? 3 : 1.5
                    )
                
                // Symbol
                Text(symbol)
                    .font(.system(size: min(buttonSize * 0.4, 32)))
                    .foregroundColor(isActive ? .black : .white.opacity(0.7))
            }
            .frame(width: buttonSize, height: buttonSize)
            .shadow(color: isActive ? AppColors.accentPrimary.opacity(0.6) : .clear, radius: 15)
            .scaleEffect(isPressed ? 0.9 : (isActive ? 1.05 : 1.0))
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(!canTap)
    }
}

