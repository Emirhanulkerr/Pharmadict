//
//  SplashView.swift
//  eczaciappdeneme1
//
//  Created by Emirhan Ülker on 9.09.2025.
//

import SwiftUI

struct SplashView: View {
    @State private var isActive = false
    @State private var logoScale = 0.5
    @State private var logoOpacity = 0.0
    @State private var titleOpacity = 0.0
    @State private var subtitleOpacity = 0.0
    @State private var pillsAnimationOffset = -50.0
    @State private var moleculeRotation = 0.0
    @State private var backgroundGradientPhase = 0.0
    
    var body: some View {
        if isActive {
            MainTabView()
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .scale(scale: 1.1)),
                    removal: .opacity
                ))
        } else {
            ZStack {
                // Animated background gradient
                AnimatedGradientBackground(phase: backgroundGradientPhase)
                    .ignoresSafeArea()
                
                // Floating particles/molecules
                FloatingMoleculesView()
                
                VStack(spacing: 40) {
                    Spacer()
                    
                    // Main logo area
                    VStack(spacing: 20) {
                        // Medical/pharmacy icon with animation
                        ZStack {
                            // Outer pulse ring
                            Circle()
                                .stroke(Color.white.opacity(0.3), lineWidth: 2)
                                .frame(width: 120, height: 120)
                                .scaleEffect(logoScale * 1.3)
                                .opacity(logoOpacity * 0.5)
                            
                            // Main logo background
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color.white.opacity(0.2), Color.white.opacity(0.1)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 100, height: 100)
                                .scaleEffect(logoScale)
                                .opacity(logoOpacity)
                            
                            // Medical symbols
                            ZStack {
                                // Mortar and pestle symbol
                                Image(systemName: "cross.case.fill")
                                    .font(.system(size: 30, weight: .bold))
                                    .foregroundColor(.white)
                                    .rotationEffect(.degrees(moleculeRotation))
                                
                                // Pills animation
                                HStack(spacing: 8) {
                                    Image(systemName: "pills.fill")
                                        .font(.system(size: 12))
                                        .foregroundColor(.white.opacity(0.8))
                                        .offset(x: pillsAnimationOffset)
                                    
                                    Image(systemName: "pill.fill")
                                        .font(.system(size: 10))
                                        .foregroundColor(.white.opacity(0.6))
                                        .offset(x: pillsAnimationOffset * 0.7)
                                }
                                .offset(y: 25)
                            }
                        }
                        .scaleEffect(logoScale)
                        .opacity(logoOpacity)
                        
                        // App title
                        VStack(spacing: 8) {
                            Text("Pharmadict")
                                .font(.system(size: 42, weight: .bold, design: .rounded))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.white, .white.opacity(0.9)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .opacity(titleOpacity)
                            
                            Text("Eczacılık Sözlüğü")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white.opacity(0.8))
                                .opacity(subtitleOpacity)
                        }
                    }
                    
                    Spacer()
                    
                    // Bottom loading area
                    VStack(spacing: 16) {
                        // Loading dots
                        LoadingDotsView()
                            .opacity(subtitleOpacity)
                        
                        Text(" ")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.7))
                            .opacity(subtitleOpacity)
                    }
                    .padding(.bottom, 60)
                }
                .padding()
            }
            .onAppear {
                startAnimations()
            }
        }
    }
    
    private func startAnimations() {
        // Background gradient animation
        withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) {
            backgroundGradientPhase = 1.0
        }
        
        // Logo scale and opacity animation
        withAnimation(.easeOut(duration: 1.0)) {
            logoScale = 1.0
            logoOpacity = 1.0
        }
        
        // Title animation with delay
        withAnimation(.easeOut(duration: 0.8).delay(0.5)) {
            titleOpacity = 1.0
        }
        
        // Subtitle animation with delay
        withAnimation(.easeOut(duration: 0.8).delay(0.8)) {
            subtitleOpacity = 1.0
        }
        
        // Pills floating animation
        withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
            pillsAnimationOffset = 50.0
        }
        
        // Molecule rotation
        withAnimation(.linear(duration: 8.0).repeatForever(autoreverses: false)) {
            moleculeRotation = 360.0
        }
        
        // Navigate to main app after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) {
            withAnimation(.easeInOut(duration: 0.8)) {
                isActive = true
            }
        }
    }
}

// Animated gradient background
struct AnimatedGradientBackground: View {
    let phase: Double
    
    var body: some View {
        LinearGradient(
            colors: [
                Color(red: 0.1 + phase * 0.1, green: 0.4 + phase * 0.2, blue: 0.8 + phase * 0.1),
                Color(red: 0.2 + phase * 0.1, green: 0.6 + phase * 0.1, blue: 0.9 + phase * 0.05),
                Color(red: 0.0 + phase * 0.1, green: 0.3 + phase * 0.2, blue: 0.7 + phase * 0.15),
                Color(red: 0.1 + phase * 0.05, green: 0.2 + phase * 0.3, blue: 0.6 + phase * 0.2)
            ],
            startPoint: UnitPoint(x: 0.0 + phase * 0.5, y: 0.0 + phase * 0.3),
            endPoint: UnitPoint(x: 1.0 - phase * 0.3, y: 1.0 - phase * 0.2)
        )
    }
}

// Floating molecules background effect
struct FloatingMoleculesView: View {
    @State private var molecules: [MoleculeData] = []
    
    struct MoleculeData: Identifiable {
        let id = UUID()
        var position: CGPoint
        var velocity: CGPoint
        var scale: Double
        var opacity: Double
        var rotationSpeed: Double
        var rotation: Double = 0
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(molecules) { molecule in
                    Image(systemName: ["atom", "pills", "cross.case", "pill", "syringe"].randomElement() ?? "atom")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(molecule.opacity))
                        .scaleEffect(molecule.scale)
                        .rotationEffect(.degrees(molecule.rotation))
                        .position(molecule.position)
                }
            }
        }
        .onAppear {
            createMolecules()
            startMoleculeAnimation()
        }
    }
    
    private func createMolecules() {
        molecules = (0..<15).map { _ in
            MoleculeData(
                position: CGPoint(
                    x: Double.random(in: 0...UIScreen.main.bounds.width),
                    y: Double.random(in: 0...UIScreen.main.bounds.height)
                ),
                velocity: CGPoint(
                    x: Double.random(in: -0.5...0.5),
                    y: Double.random(in: -0.8...0.8)
                ),
                scale: Double.random(in: 0.5...1.5),
                opacity: Double.random(in: 0.1...0.3),
                rotationSpeed: Double.random(in: 0.5...2.0)
            )
        }
    }
    
    private func startMoleculeAnimation() {
        Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            for i in molecules.indices {
                // Update position
                molecules[i].position.x += molecules[i].velocity.x
                molecules[i].position.y += molecules[i].velocity.y
                
                // Update rotation
                molecules[i].rotation += molecules[i].rotationSpeed
                
                // Wrap around screen edges
                if molecules[i].position.x < 0 {
                    molecules[i].position.x = UIScreen.main.bounds.width
                } else if molecules[i].position.x > UIScreen.main.bounds.width {
                    molecules[i].position.x = 0
                }
                
                if molecules[i].position.y < 0 {
                    molecules[i].position.y = UIScreen.main.bounds.height
                } else if molecules[i].position.y > UIScreen.main.bounds.height {
                    molecules[i].position.y = 0
                }
            }
        }
    }
}

// Loading dots animation
struct LoadingDotsView: View {
    @State private var animateFirstDot = false
    @State private var animateSecondDot = false
    @State private var animateThirdDot = false
    
    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(Color.white)
                .frame(width: 8, height: 8)
                .scaleEffect(animateFirstDot ? 1.3 : 0.8)
                .opacity(animateFirstDot ? 1.0 : 0.5)
            
            Circle()
                .fill(Color.white)
                .frame(width: 8, height: 8)
                .scaleEffect(animateSecondDot ? 1.3 : 0.8)
                .opacity(animateSecondDot ? 1.0 : 0.5)
            
            Circle()
                .fill(Color.white)
                .frame(width: 8, height: 8)
                .scaleEffect(animateThirdDot ? 1.3 : 0.8)
                .opacity(animateThirdDot ? 1.0 : 0.5)
        }
        .onAppear {
            startLoadingAnimation()
        }
    }
    
    private func startLoadingAnimation() {
        withAnimation(.easeInOut(duration: 0.6).repeatForever()) {
            animateFirstDot = true
        }
        
        withAnimation(.easeInOut(duration: 0.6).repeatForever().delay(0.2)) {
            animateSecondDot = true
        }
        
        withAnimation(.easeInOut(duration: 0.6).repeatForever().delay(0.4)) {
            animateThirdDot = true
        }
    }
}

#Preview {
    SplashView()
}
