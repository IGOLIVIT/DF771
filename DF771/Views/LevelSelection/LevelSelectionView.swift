//
//  LevelSelectionView.swift
//  DF771
//

import SwiftUI

struct GameLevelSelection: Identifiable {
    let id = UUID()
    let gameType: GameType
    let difficulty: Difficulty
    let level: Int
}

struct LevelSelectionView: View {
    @EnvironmentObject var gameManager: GameManager
    @Environment(\.dismiss) var dismiss
    
    let gameType: GameType
    
    @State private var selectedDifficulty: Difficulty?
    @State private var selectedGameLevel: GameLevelSelection?
    @State private var animateContent = false
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                AnimatedBackground()
                
                VStack(spacing: 0) {
                    // Header
                    HStack {
                        Button(action: { dismiss() }) {
                            HStack(spacing: 6) {
                                Image(systemName: "chevron.left")
                                Text("Back")
                            }
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.8))
                        }
                        
                        Spacer()
                        
                        ShardCounter(count: gameManager.arcaneShards)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, geometry.safeAreaInsets.top + 10)
                    
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 30) {
                            // Title area
                            VStack(spacing: 12) {
                                ZStack {
                                    Circle()
                                        .fill(AppColors.accentPrimary.opacity(0.2))
                                        .frame(width: 80, height: 80)
                                    
                                    Image(systemName: gameType.iconName)
                                        .font(.system(size: 36))
                                        .foregroundColor(AppColors.accentPrimary)
                                        .shadow(color: AppColors.accentPrimary.opacity(0.5), radius: 10)
                                }
                                
                                Text(gameType.rawValue)
                                    .font(.system(size: geometry.size.width > 500 ? 28 : 24, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                                
                                Text(gameType.description)
                                    .font(.system(size: 14, weight: .regular, design: .rounded))
                                    .foregroundColor(.white.opacity(0.6))
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 40)
                            }
                            .opacity(animateContent ? 1 : 0)
                            .offset(y: animateContent ? 0 : 20)
                            
                            // Difficulty selection
                            VStack(spacing: 16) {
                                Text("Select Difficulty")
                                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                                    .foregroundColor(.white)
                                
                                VStack(spacing: 12) {
                                    ForEach(Difficulty.allCases, id: \.self) { difficulty in
                                        DifficultyButton(
                                            difficulty: difficulty,
                                            isSelected: selectedDifficulty == difficulty,
                                            completedLevels: completedLevelsCount(for: difficulty),
                                            totalLevels: difficulty.levelCount,
                                            geometry: geometry
                                        ) {
                                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                                if selectedDifficulty == difficulty {
                                                    selectedDifficulty = nil
                                                } else {
                                                    selectedDifficulty = difficulty
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                            .opacity(animateContent ? 1 : 0)
                            .offset(y: animateContent ? 0 : 30)
                            .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1), value: animateContent)
                            
                            // Level selection (when difficulty is selected)
                            if let difficulty = selectedDifficulty {
                                VStack(spacing: 16) {
                                    Text("Select Level")
                                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                                        .foregroundColor(.white)
                                    
                                    LazyVGrid(columns: [
                                        GridItem(.flexible()),
                                        GridItem(.flexible()),
                                        GridItem(.flexible())
                                    ], spacing: 12) {
                                        ForEach(1...difficulty.levelCount, id: \.self) { level in
                                            LevelButton(
                                                level: level,
                                                isCompleted: gameManager.isLevelCompleted(
                                                    gameType: gameType,
                                                    difficulty: difficulty,
                                                    level: level
                                                )
                                            ) {
                                                selectedGameLevel = GameLevelSelection(
                                                    gameType: gameType,
                                                    difficulty: difficulty,
                                                    level: level
                                                )
                                            }
                                        }
                                    }
                                }
                                .padding(.horizontal, 20)
                                .transition(.opacity.combined(with: .move(edge: .bottom)))
                            }
                            
                            Spacer(minLength: 40)
                        }
                        .padding(.top, 30)
                    }
                }
            }
            .ignoresSafeArea()
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                    animateContent = true
                }
            }
        }
        .fullScreenCover(item: $selectedGameLevel) { selection in
            gameView(for: selection.gameType, difficulty: selection.difficulty, level: selection.level)
                .environmentObject(gameManager)
        }
    }
    
    private func completedLevelsCount(for difficulty: Difficulty) -> Int {
        var count = 0
        for level in 1...difficulty.levelCount {
            if gameManager.isLevelCompleted(gameType: gameType, difficulty: difficulty, level: level) {
                count += 1
            }
        }
        return count
    }
    
    @ViewBuilder
    private func gameView(for gameType: GameType, difficulty: Difficulty, level: Int) -> some View {
        switch gameType {
        case .arcanePathways:
            ArcanePathwaysView(difficulty: difficulty, level: level)
        case .echoTaps:
            EchoTapsView(difficulty: difficulty, level: level)
        case .shardSequence:
            ShardSequenceView(difficulty: difficulty, level: level)
        }
    }
}

struct DifficultyButton: View {
    let difficulty: Difficulty
    let isSelected: Bool
    let completedLevels: Int
    let totalLevels: Int
    let geometry: GeometryProxy
    let action: () -> Void
    
    @State private var isPressed = false
    
    private var difficultyColor: Color {
        switch difficulty {
        case .beginner: return AppColors.accentPrimary
        case .adept: return Color.orange
        case .master: return AppColors.accentSecondary
        }
    }
    
    var body: some View {
        Button(action: {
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
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(difficulty.rawValue)
                        .font(.system(size: geometry.size.width > 500 ? 20 : 18, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text("\(completedLevels)/\(totalLevels) completed")
                        .font(.system(size: 12, weight: .regular, design: .rounded))
                        .foregroundColor(.white.opacity(0.6))
                }
                
                Spacer()
                
                // Progress ring
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.2), lineWidth: 4)
                        .frame(width: 40, height: 40)
                    
                    Circle()
                        .trim(from: 0, to: CGFloat(completedLevels) / CGFloat(totalLevels))
                        .stroke(difficultyColor, lineWidth: 4)
                        .frame(width: 40, height: 40)
                        .rotationEffect(.degrees(-90))
                    
                    Text("\(completedLevels)")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
                
                Image(systemName: isSelected ? "chevron.down" : "chevron.right")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(difficultyColor)
                    .padding(.leading, 8)
            }
            .padding(20)
            .frame(maxWidth: min(geometry.size.width - 40, 500))
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        isSelected ?
                        LinearGradient(
                            colors: [difficultyColor.opacity(0.3), difficultyColor.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ) :
                        LinearGradient(
                            colors: [Color.white.opacity(0.1), Color.white.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                isSelected ? difficultyColor : Color.white.opacity(0.2),
                                lineWidth: isSelected ? 2 : 1
                            )
                    )
            )
            .scaleEffect(isPressed ? 0.98 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct LevelButton: View {
    let level: Int
    let isCompleted: Bool
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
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
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(
                            isCompleted ?
                            LinearGradient(
                                colors: [AppColors.accentPrimary, AppColors.accentPrimary.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ) :
                            LinearGradient(
                                colors: [Color.white.opacity(0.15), Color.white.opacity(0.08)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 60, height: 60)
                    
                    Circle()
                        .stroke(
                            isCompleted ? AppColors.accentPrimary : Color.white.opacity(0.3),
                            lineWidth: 2
                        )
                        .frame(width: 60, height: 60)
                    
                    if isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.black)
                    } else {
                        Text("\(level)")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                }
                .shadow(color: isCompleted ? AppColors.accentPrimary.opacity(0.4) : .clear, radius: 8)
                
                Text("Level \(level)")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.7))
            }
            .scaleEffect(isPressed ? 0.9 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

