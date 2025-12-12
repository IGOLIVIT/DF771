//
//  GameManager.swift
//  DF771
//

import Foundation
import SwiftUI
import Combine

class GameManager: ObservableObject {
    @Published var progress: GameProgress
    
    private let progressKey = "arcane_trials_progress"
    
    init() {
        if let data = UserDefaults.standard.data(forKey: progressKey),
           let decoded = try? JSONDecoder().decode(GameProgress.self, from: data) {
            self.progress = decoded
        } else {
            self.progress = GameProgress()
        }
    }
    
    func save() {
        if let encoded = try? JSONEncoder().encode(progress) {
            UserDefaults.standard.set(encoded, forKey: progressKey)
        }
    }
    
    func completeOnboarding() {
        progress.hasCompletedOnboarding = true
        save()
    }
    
    func completeLevel(gameType: GameType, difficulty: Difficulty, level: Int, bonusShards: Int = 0) {
        let baseReward = difficulty.shardReward
        let totalReward = baseReward + bonusShards
        progress.completeLevel(gameType: gameType, difficulty: difficulty, level: level, shards: totalReward)
        save()
    }
    
    func addShards(_ amount: Int) {
        progress.arcaneShards += amount
        save()
    }
    
    func resetProgress() {
        progress = GameProgress()
        save()
    }
    
    var arcaneShards: Int {
        progress.arcaneShards
    }
    
    var hasCompletedOnboarding: Bool {
        progress.hasCompletedOnboarding
    }
    
    func isLevelCompleted(gameType: GameType, difficulty: Difficulty, level: Int) -> Bool {
        progress.isLevelCompleted(gameType: gameType, difficulty: difficulty, level: level)
    }
    
    func totalCompletedLevels() -> Int {
        progress.totalCompletedLevels()
    }
    
    func highestDifficulty(for gameType: GameType) -> Difficulty? {
        progress.highestDifficulty(for: gameType)
    }
}

