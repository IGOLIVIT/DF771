//
//  CommonComponents.swift
//  DF771
//

import SwiftUI

// MARK: - App Colors
struct AppColors {
    static let primaryBackgroundStart = Color("PrimaryBackgroundStart")
    static let primaryBackgroundEnd = Color("PrimaryBackgroundEnd")
    static let accentPrimary = Color("AccentPrimary")
    static let accentSecondary = Color("AccentSecondary")
    
    static var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [primaryBackgroundStart, primaryBackgroundEnd],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

// MARK: - Animated Background
struct AnimatedBackground: View {
    @State private var animateGradient = false
    @State private var particles: [Particle] = []
    
    struct Particle: Identifiable {
        let id = UUID()
        var x: CGFloat
        var y: CGFloat
        var size: CGFloat
        var opacity: Double
        var speed: Double
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                LinearGradient(
                    colors: [
                        AppColors.primaryBackgroundStart,
                        AppColors.primaryBackgroundEnd,
                        AppColors.primaryBackgroundStart.opacity(0.8)
                    ],
                    startPoint: animateGradient ? .topLeading : .bottomLeading,
                    endPoint: animateGradient ? .bottomTrailing : .topTrailing
                )
                .ignoresSafeArea()
                .onAppear {
                    withAnimation(.easeInOut(duration: 5).repeatForever(autoreverses: true)) {
                        animateGradient.toggle()
                    }
                }
                
                // Particle effects
                ForEach(particles) { particle in
                    Circle()
                        .fill(AppColors.accentPrimary.opacity(particle.opacity))
                        .frame(width: particle.size, height: particle.size)
                        .blur(radius: particle.size / 3)
                        .position(x: particle.x, y: particle.y)
                }
                
                // Decorative arcane lines
                ArcaneLines()
                    .stroke(
                        LinearGradient(
                            colors: [
                                AppColors.accentPrimary.opacity(0.3),
                                AppColors.accentSecondary.opacity(0.2)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
                    .blur(radius: 1)
            }
            .onAppear {
                generateParticles(in: geometry.size)
            }
        }
    }
    
    private func generateParticles(in size: CGSize) {
        particles = (0..<20).map { _ in
            Particle(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: 0...size.height),
                size: CGFloat.random(in: 2...8),
                opacity: Double.random(in: 0.1...0.4),
                speed: Double.random(in: 1...3)
            )
        }
    }
}

// MARK: - Arcane Lines Shape
struct ArcaneLines: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        // Geometric arcane pattern
        let centerX = rect.midX
        let centerY = rect.midY
        
        for i in 0..<6 {
            let angle = Double(i) * .pi / 3
            let startRadius: CGFloat = 50
            let endRadius: CGFloat = max(rect.width, rect.height)
            
            let startX = centerX + cos(angle) * startRadius
            let startY = centerY + sin(angle) * startRadius
            let endX = centerX + cos(angle) * endRadius
            let endY = centerY + sin(angle) * endRadius
            
            path.move(to: CGPoint(x: startX, y: startY))
            path.addLine(to: CGPoint(x: endX, y: endY))
        }
        
        // Add some curved elements
        path.addArc(center: CGPoint(x: centerX, y: centerY),
                    radius: 100,
                    startAngle: .degrees(0),
                    endAngle: .degrees(360),
                    clockwise: false)
        
        path.addArc(center: CGPoint(x: centerX, y: centerY),
                    radius: 200,
                    startAngle: .degrees(0),
                    endAngle: .degrees(360),
                    clockwise: false)
        
        return path
    }
}

// MARK: - Arcane Button
struct ArcaneButton: View {
    let title: String
    let icon: String?
    let action: () -> Void
    
    @State private var isPressed = false
    
    init(title: String, icon: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    isPressed = false
                }
                action()
            }
        }) {
            HStack(spacing: 12) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.title2)
                }
                Text(title)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
            }
            .foregroundColor(.black)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .padding(.horizontal, 24)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(AppColors.accentPrimary)
                    
                    RoundedRectangle(cornerRadius: 16)
                        .fill(
                            LinearGradient(
                                colors: [.white.opacity(0.3), .clear],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }
            )
            .shadow(color: AppColors.accentPrimary.opacity(0.5), radius: 15, x: 0, y: 5)
            .scaleEffect(isPressed ? 0.95 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Secondary Button
struct SecondaryButton: View {
    let title: String
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    isPressed = false
                }
                action()
            }
        }) {
            Text(title)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundColor(AppColors.accentPrimary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .padding(.horizontal, 20)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(AppColors.accentPrimary, lineWidth: 2)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(AppColors.accentPrimary.opacity(0.1))
                        )
                )
                .scaleEffect(isPressed ? 0.95 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Shard Counter
struct ShardCounter: View {
    let count: Int
    @State private var displayCount: Int = 0
    @State private var glowAnimation = false
    
    var body: some View {
        HStack(spacing: 8) {
            // Crystal icon
            ZStack {
                Image(systemName: "diamond.fill")
                    .font(.system(size: 20))
                    .foregroundColor(AppColors.accentPrimary)
                    .shadow(color: AppColors.accentPrimary.opacity(0.8), radius: glowAnimation ? 8 : 4)
                
                Image(systemName: "diamond")
                    .font(.system(size: 20))
                    .foregroundColor(.white.opacity(0.5))
            }
            
            Text("\(displayCount)")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            Capsule()
                .fill(Color.black.opacity(0.3))
                .overlay(
                    Capsule()
                        .stroke(AppColors.accentPrimary.opacity(0.5), lineWidth: 1)
                )
        )
        .onAppear {
            displayCount = count
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                glowAnimation = true
            }
        }
        .onChange(of: count) { newValue in
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                displayCount = newValue
            }
        }
    }
}

// MARK: - Glyph View
struct GlyphView: View {
    let isActive: Bool
    let symbol: String
    @State private var pulseAnimation = false
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(
                    isActive ?
                    LinearGradient(
                        colors: [AppColors.accentPrimary, AppColors.accentPrimary.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ) :
                    LinearGradient(
                        colors: [Color.white.opacity(0.1), Color.white.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            RoundedRectangle(cornerRadius: 12)
                .stroke(
                    isActive ? AppColors.accentPrimary : Color.white.opacity(0.2),
                    lineWidth: 2
                )
            
            Text(symbol)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(isActive ? .black : .white.opacity(0.5))
        }
        .shadow(color: isActive ? AppColors.accentPrimary.opacity(0.6) : .clear, radius: 10)
        .scaleEffect(pulseAnimation && isActive ? 1.05 : 1.0)
        .onChange(of: isActive) { newValue in
            if newValue {
                withAnimation(.easeInOut(duration: 0.3)) {
                    pulseAnimation = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        pulseAnimation = false
                    }
                }
            }
        }
    }
}

// MARK: - Page Indicator
struct PageIndicator: View {
    let currentPage: Int
    let totalPages: Int
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<totalPages, id: \.self) { index in
                Circle()
                    .fill(index == currentPage ? AppColors.accentPrimary : Color.white.opacity(0.3))
                    .frame(width: index == currentPage ? 10 : 8, height: index == currentPage ? 10 : 8)
                    .animation(.spring(response: 0.3), value: currentPage)
            }
        }
    }
}

// MARK: - Floating Crystal Animation
struct FloatingCrystal: View {
    @State private var floatOffset: CGFloat = 0
    @State private var glowIntensity: Double = 0.5
    
    var body: some View {
        ZStack {
            // Outer glow
            Image(systemName: "diamond.fill")
                .font(.system(size: 60))
                .foregroundColor(AppColors.accentPrimary.opacity(0.3))
                .blur(radius: 20)
                .scaleEffect(1.5)
            
            // Main crystal
            Image(systemName: "diamond.fill")
                .font(.system(size: 50))
                .foregroundColor(AppColors.accentPrimary)
                .shadow(color: AppColors.accentPrimary.opacity(glowIntensity), radius: 15)
            
            // Highlight
            Image(systemName: "diamond")
                .font(.system(size: 50))
                .foregroundColor(.white.opacity(0.4))
        }
        .offset(y: floatOffset)
        .onAppear {
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                floatOffset = -10
            }
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                glowIntensity = 0.8
            }
        }
    }
}

