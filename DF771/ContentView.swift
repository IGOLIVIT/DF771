//
//  ContentView.swift
//  DF771
//
//  Created by IGOR on 11/12/2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var gameManager = GameManager()
    @State private var isOnboardingComplete = false
    @State private var showSplash = true
    
    var body: some View {
        ZStack {
            if showSplash {
                SplashView()
                    .transition(.opacity)
            } else if !isOnboardingComplete && !gameManager.hasCompletedOnboarding {
                OnboardingView(isOnboardingComplete: $isOnboardingComplete)
                    .environmentObject(gameManager)
                    .transition(.opacity)
            } else {
                HomeView()
                    .environmentObject(gameManager)
                    .transition(.opacity)
            }
        }
        .onAppear {
            // Check if onboarding was previously completed
            if gameManager.hasCompletedOnboarding {
                isOnboardingComplete = true
            }
            
            // Show splash for 2 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation(.easeInOut(duration: 0.5)) {
                    showSplash = false
                }
            }
        }
    }
}

struct SplashView: View {
    @State private var crystalScale: CGFloat = 0.5
    @State private var crystalOpacity: Double = 0
    @State private var glowIntensity: Double = 0
    @State private var particlesVisible = false
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                LinearGradient(
                    colors: [
                        AppColors.primaryBackgroundStart,
                        AppColors.primaryBackgroundEnd
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                // Radial glow
                RadialGradient(
                    colors: [
                        AppColors.accentSecondary.opacity(0.3),
                        Color.clear
                    ],
                    center: .center,
                    startRadius: 0,
                    endRadius: min(geometry.size.width, geometry.size.height) * 0.6
                )
                .ignoresSafeArea()
                
                // Particles
                ForEach(0..<12, id: \.self) { i in
                    Circle()
                        .fill(AppColors.accentPrimary.opacity(0.4))
                        .frame(width: 4, height: 4)
                        .offset(
                            x: cos(Double(i) * .pi / 6) * (particlesVisible ? 100 : 30),
                            y: sin(Double(i) * .pi / 6) * (particlesVisible ? 100 : 30)
                        )
                        .opacity(particlesVisible ? 0 : 0.8)
                }
                
                // Main crystal
                ZStack {
                    // Outer glow
                    Image(systemName: "diamond.fill")
                        .font(.system(size: 100))
                        .foregroundColor(AppColors.accentPrimary.opacity(0.3))
                        .blur(radius: 30)
                        .scaleEffect(1.5)
                    
                    // Crystal
                    Image(systemName: "diamond.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [AppColors.accentPrimary, AppColors.accentSecondary],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: AppColors.accentPrimary.opacity(glowIntensity), radius: 20)
                    
                    // Highlight
                    Image(systemName: "diamond")
                        .font(.system(size: 80))
                        .foregroundColor(.white.opacity(0.3))
                }
                .scaleEffect(crystalScale)
                .opacity(crystalOpacity)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
                crystalScale = 1.0
                crystalOpacity = 1.0
            }
            
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                glowIntensity = 0.8
            }
            
            withAnimation(.easeOut(duration: 1.5).delay(0.5)) {
                particlesVisible = true
            }
        }
    }
}

#Preview {
    ContentView()
}
