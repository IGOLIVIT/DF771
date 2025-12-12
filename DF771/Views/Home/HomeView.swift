//
//  HomeView.swift
//  DF771
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var gameManager: GameManager
    @State private var showSettings = false
    @State private var selectedGame: GameType?
    @State private var animateCards = false
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                AnimatedBackground()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Header with shard counter
                        HStack {
                            Button(action: {
                                showSettings = true
                            }) {
                                Image(systemName: "gearshape.fill")
                                    .font(.title2)
                                    .foregroundColor(.white.opacity(0.8))
                                    .padding(12)
                                    .background(
                                        Circle()
                                            .fill(Color.white.opacity(0.1))
                                    )
                            }
                            
                            Spacer()
                            
                            ShardCounter(count: gameManager.arcaneShards)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, geometry.safeAreaInsets.top + 10)
                        
                        // Decorative header area
                        VStack(spacing: 16) {
                            FloatingCrystal()
                                .frame(height: 100)
                            
                            Text("Choose Your Trial")
                                .font(.system(size: geometry.size.width > 500 ? 32 : 26, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                                .shadow(color: AppColors.accentPrimary.opacity(0.3), radius: 10)
                        }
                        .padding(.top, 20)
                        
                        // Game selection cards
                        VStack(spacing: 20) {
                            ForEach(Array(GameType.allCases.enumerated()), id: \.element) { index, game in
                                GameCard(
                                    game: game,
                                    highestDifficulty: gameManager.highestDifficulty(for: game),
                                    geometry: geometry
                                ) {
                                    selectedGame = game
                                }
                                .opacity(animateCards ? 1 : 0)
                                .offset(y: animateCards ? 0 : 30)
                                .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(Double(index) * 0.1), value: animateCards)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, max(geometry.safeAreaInsets.bottom, 30))
                    }
                }
            }
            .ignoresSafeArea()
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                animateCards = true
            }
        }
        .fullScreenCover(isPresented: $showSettings) {
            SettingsView()
                .environmentObject(gameManager)
        }
        .fullScreenCover(item: $selectedGame) { game in
            LevelSelectionView(gameType: game)
                .environmentObject(gameManager)
        }
    }
}

struct GameCard: View {
    let game: GameType
    let highestDifficulty: Difficulty?
    let geometry: GeometryProxy
    let action: () -> Void
    
    @State private var isPressed = false
    @State private var glowAnimation = false
    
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
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    ZStack {
                        Circle()
                            .fill(AppColors.accentPrimary.opacity(0.2))
                            .frame(width: 50, height: 50)
                        
                        Image(systemName: game.iconName)
                            .font(.title2)
                            .foregroundColor(AppColors.accentPrimary)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(game.rawValue)
                            .font(.system(size: geometry.size.width > 500 ? 22 : 18, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        Text(game.description)
                            .font(.system(size: geometry.size.width > 500 ? 14 : 12, weight: .regular, design: .rounded))
                            .foregroundColor(.white.opacity(0.6))
                            .lineLimit(2)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.title3)
                        .foregroundColor(AppColors.accentPrimary)
                }
                
                if let highest = highestDifficulty {
                    HStack(spacing: 6) {
                        Image(systemName: "star.fill")
                            .font(.caption)
                            .foregroundColor(AppColors.accentSecondary)
                        
                        Text("Highest: \(highest.rawValue)")
                            .font(.caption)
                            .foregroundColor(AppColors.accentSecondary)
                    }
                }
            }
            .padding(20)
            .frame(maxWidth: min(geometry.size.width - 40, 500))
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.15),
                                    Color.white.opacity(0.05)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    AppColors.accentPrimary.opacity(glowAnimation ? 0.6 : 0.3),
                                    AppColors.accentSecondary.opacity(0.2)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5
                        )
                }
            )
            .shadow(color: AppColors.accentPrimary.opacity(0.2), radius: 15, x: 0, y: 8)
            .scaleEffect(isPressed ? 0.95 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .onAppear {
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                glowAnimation = true
            }
        }
    }
}

