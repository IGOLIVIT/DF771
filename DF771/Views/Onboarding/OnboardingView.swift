//
//  OnboardingView.swift
//  DF771
//

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var gameManager: GameManager
    @State private var currentPage = 0
    @State private var showContent = false
    @Binding var isOnboardingComplete: Bool
    
    let pages = [
        OnboardingPage(
            message: "Enter a realm of enigmatic trials where skill unlocks hidden energy.",
            symbolName: "wand.and.stars"
        ),
        OnboardingPage(
            message: "Each challenge reveals a fragment of the arcane force.",
            symbolName: "sparkles"
        ),
        OnboardingPage(
            message: "Master the trials. Collect shards. Shape your journey.",
            symbolName: "diamond.fill"
        )
    ]
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                AnimatedBackground()
                
                VStack(spacing: 0) {
                    TabView(selection: $currentPage) {
                        ForEach(0..<pages.count, id: \.self) { index in
                            OnboardingPageView(
                                page: pages[index],
                                isVisible: currentPage == index,
                                geometry: geometry
                            )
                            .tag(index)
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    
                    VStack(spacing: 24) {
                        PageIndicator(currentPage: currentPage, totalPages: pages.count)
                        
                        if currentPage == pages.count - 1 {
                            ArcaneButton(title: "Begin the Trials") {
                                withAnimation(.easeInOut(duration: 0.5)) {
                                    gameManager.completeOnboarding()
                                    isOnboardingComplete = true
                                }
                            }
                            .padding(.horizontal, 40)
                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                        } else {
                            SecondaryButton(title: "Continue") {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                    currentPage += 1
                                }
                            }
                            .padding(.horizontal, 40)
                        }
                    }
                    .padding(.bottom, max(geometry.safeAreaInsets.bottom, 40))
                }
            }
        }
        .ignoresSafeArea()
    }
}

struct OnboardingPage: Identifiable {
    let id = UUID()
    let message: String
    let symbolName: String
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    let isVisible: Bool
    let geometry: GeometryProxy
    
    @State private var showSymbol = false
    @State private var showText = false
    @State private var symbolScale: CGFloat = 0.5
    @State private var particleOpacity: Double = 0
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Animated illustration area
            ZStack {
                // Background glow
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                AppColors.accentSecondary.opacity(0.4),
                                AppColors.accentSecondary.opacity(0.1),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 20,
                            endRadius: min(geometry.size.width, 300) * 0.5
                        )
                    )
                    .frame(width: min(geometry.size.width, 300), height: min(geometry.size.width, 300))
                    .opacity(particleOpacity)
                
                // Orbiting particles
                ForEach(0..<8, id: \.self) { i in
                    Circle()
                        .fill(AppColors.accentPrimary.opacity(0.6))
                        .frame(width: 6, height: 6)
                        .offset(x: cos(Double(i) * .pi / 4) * 80, y: sin(Double(i) * .pi / 4) * 80)
                        .opacity(particleOpacity)
                }
                
                // Main symbol
                ZStack {
                    Image(systemName: page.symbolName)
                        .font(.system(size: min(geometry.size.width * 0.25, 100)))
                        .foregroundColor(AppColors.accentPrimary.opacity(0.3))
                        .blur(radius: 20)
                        .scaleEffect(1.2)
                    
                    Image(systemName: page.symbolName)
                        .font(.system(size: min(geometry.size.width * 0.25, 100)))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [AppColors.accentPrimary, AppColors.accentSecondary],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: AppColors.accentPrimary.opacity(0.5), radius: 20)
                }
                .scaleEffect(symbolScale)
                .opacity(showSymbol ? 1 : 0)
            }
            .frame(height: min(geometry.size.width, 300))
            
            // Message text
            Text(page.message)
                .font(.system(size: geometry.size.width > 500 ? 24 : 20, weight: .medium, design: .rounded))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .lineSpacing(6)
                .padding(.horizontal, geometry.size.width > 500 ? 80 : 32)
                .opacity(showText ? 1 : 0)
                .offset(y: showText ? 0 : 20)
            
            Spacer()
            Spacer()
        }
        .onChange(of: isVisible) { newValue in
            if newValue {
                animateIn()
            } else {
                resetAnimation()
            }
        }
        .onAppear {
            if isVisible {
                animateIn()
            }
        }
    }
    
    private func animateIn() {
        withAnimation(.easeOut(duration: 0.8)) {
            showSymbol = true
            symbolScale = 1.0
        }
        withAnimation(.easeOut(duration: 0.6).delay(0.3)) {
            showText = true
        }
        withAnimation(.easeOut(duration: 1.0).delay(0.2)) {
            particleOpacity = 1.0
        }
    }
    
    private func resetAnimation() {
        showSymbol = false
        showText = false
        symbolScale = 0.5
        particleOpacity = 0
    }
}

