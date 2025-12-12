//
//  SettingsView.swift
//  DF771
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var gameManager: GameManager
    @Environment(\.dismiss) var dismiss
    
    @State private var showResetConfirmation = false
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
                        
                        Text("Statistics")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        // Invisible balance
                        HStack(spacing: 6) {
                            Image(systemName: "chevron.left")
                            Text("Back")
                        }
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .opacity(0)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, geometry.safeAreaInsets.top + 10)
                    
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 24) {
                            // Shards display
                            VStack(spacing: 16) {
                                FloatingCrystal()
                                    .frame(height: 80)
                                
                                VStack(spacing: 4) {
                                    Text("\(gameManager.arcaneShards)")
                                        .font(.system(size: geometry.size.width > 500 ? 48 : 40, weight: .bold, design: .rounded))
                                        .foregroundColor(AppColors.accentPrimary)
                                    
                                    Text("Total Arcane Shards")
                                        .font(.system(size: 14, weight: .medium, design: .rounded))
                                        .foregroundColor(.white.opacity(0.6))
                                }
                            }
                            .padding(.top, 20)
                            .opacity(animateContent ? 1 : 0)
                            .scaleEffect(animateContent ? 1 : 0.9)
                            
                            // Statistics cards
                            VStack(spacing: 16) {
                                // Total completed levels
                                StatCard(
                                    icon: "checkmark.circle.fill",
                                    title: "Completed Levels",
                                    value: "\(gameManager.totalCompletedLevels())",
                                    color: AppColors.accentPrimary,
                                    geometry: geometry
                                )
                                
                                // Game-specific stats
                                ForEach(GameType.allCases, id: \.self) { game in
                                    GameStatCard(
                                        game: game,
                                        highestDifficulty: gameManager.highestDifficulty(for: game),
                                        geometry: geometry
                                    )
                                }
                            }
                            .padding(.horizontal, 20)
                            .opacity(animateContent ? 1 : 0)
                            .offset(y: animateContent ? 0 : 30)
                            .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.15), value: animateContent)
                            
                            // Reset button
                            VStack(spacing: 12) {
                                Divider()
                                    .background(Color.white.opacity(0.2))
                                    .padding(.horizontal, 20)
                                
                                Button(action: {
                                    showResetConfirmation = true
                                }) {
                                    HStack(spacing: 8) {
                                        Image(systemName: "arrow.counterclockwise")
                                        Text("Reset Progress")
                                    }
                                    .font(.system(size: 16, weight: .medium, design: .rounded))
                                    .foregroundColor(AppColors.accentSecondary)
                                    .padding(.vertical, 14)
                                    .padding(.horizontal, 24)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(AppColors.accentSecondary.opacity(0.15))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .stroke(AppColors.accentSecondary.opacity(0.3), lineWidth: 1)
                                            )
                                    )
                                }
                            }
                            .padding(.top, 20)
                            .opacity(animateContent ? 1 : 0)
                            .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.25), value: animateContent)
                            
                            Spacer(minLength: 40)
                        }
                    }
                }
                
                // Reset confirmation modal
                if showResetConfirmation {
                    ResetConfirmationModal(
                        isPresented: $showResetConfirmation,
                        onReset: {
                            gameManager.resetProgress()
                            showResetConfirmation = false
                        }
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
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
    }
}

struct StatCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    let geometry: GeometryProxy
    
    var body: some View {
        HStack {
            ZStack {
                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundColor(.white.opacity(0.6))
                
                Text(value)
                    .font(.system(size: geometry.size.width > 500 ? 26 : 22, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            
            Spacer()
        }
        .padding(16)
        .frame(maxWidth: min(geometry.size.width - 40, 500))
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        )
    }
}

struct GameStatCard: View {
    let game: GameType
    let highestDifficulty: Difficulty?
    let geometry: GeometryProxy
    
    private var difficultyColor: Color {
        guard let diff = highestDifficulty else { return Color.gray }
        switch diff {
        case .beginner: return AppColors.accentPrimary
        case .adept: return Color.orange
        case .master: return AppColors.accentSecondary
        }
    }
    
    var body: some View {
        HStack {
            ZStack {
                Circle()
                    .fill(difficultyColor.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Image(systemName: game.iconName)
                    .font(.title2)
                    .foregroundColor(difficultyColor)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(game.rawValue)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.white)
                
                if let highest = highestDifficulty {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 10))
                            .foregroundColor(difficultyColor)
                        
                        Text(highest.rawValue)
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(difficultyColor)
                    }
                } else {
                    Text("Not started")
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(.white.opacity(0.4))
                }
            }
            
            Spacer()
        }
        .padding(16)
        .frame(maxWidth: min(geometry.size.width - 40, 500))
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        )
    }
}

struct ResetConfirmationModal: View {
    @Binding var isPresented: Bool
    let onReset: () -> Void
    
    var body: some View {
        ZStack {
            // Dimmed background
            Color.black.opacity(0.6)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation(.easeOut(duration: 0.2)) {
                        isPresented = false
                    }
                }
            
            // Modal content
            VStack(spacing: 24) {
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 40))
                        .foregroundColor(AppColors.accentSecondary)
                    
                    Text("Are you sure you want to reset all progress?")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                }
                
                HStack(spacing: 16) {
                    Button(action: {
                        withAnimation(.easeOut(duration: 0.2)) {
                            isPresented = false
                        }
                    }) {
                        Text("Cancel")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white.opacity(0.1))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                                    )
                            )
                    }
                    
                    Button(action: onReset) {
                        Text("Reset")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(AppColors.accentSecondary)
                            )
                    }
                }
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(
                        LinearGradient(
                            colors: [
                                AppColors.primaryBackgroundEnd,
                                AppColors.primaryBackgroundStart
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(Color.white.opacity(0.1), lineWidth: 1)
                    )
            )
            .padding(.horizontal, 32)
        }
    }
}

