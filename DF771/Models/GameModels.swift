//
//  GameModels.swift
//  DF771
//

import Foundation

enum Difficulty: String, CaseIterable, Codable {
    case beginner = "Beginner"
    case adept = "Adept"
    case master = "Master"
    
    var levelCount: Int {
        return 10
    }
    
    var shardReward: Int {
        switch self {
        case .beginner: return 5
        case .adept: return 10
        case .master: return 20
        }
    }
}

enum GameType: String, CaseIterable, Codable, Identifiable {
    case arcanePathways = "Arcane Pathways"
    case echoTaps = "Echo Taps"
    case shardSequence = "Shard Sequence"
    
    var id: String { rawValue }
    
    var description: String {
        switch self {
        case .arcanePathways: return "Navigate through shifting labyrinths"
        case .echoTaps: return "Test your reflexes with rhythm challenges"
        case .shardSequence: return "Unlock patterns of ancient glyphs"
        }
    }
    
    var iconName: String {
        switch self {
        case .arcanePathways: return "arrow.triangle.turn.up.right.diamond"
        case .echoTaps: return "hand.tap"
        case .shardSequence: return "square.grid.3x3"
        }
    }
}

struct LevelProgress: Codable, Identifiable {
    var id: String { "\(gameType.rawValue)_\(difficulty.rawValue)_\(level)" }
    let gameType: GameType
    let difficulty: Difficulty
    let level: Int
    var isCompleted: Bool
    var highScore: Int
}

struct GameProgress: Codable {
    var arcaneShards: Int
    var completedLevels: [String: LevelProgress]
    var hasCompletedOnboarding: Bool
    
    init() {
        self.arcaneShards = 0
        self.completedLevels = [:]
        self.hasCompletedOnboarding = false
    }
    
    mutating func completeLevel(gameType: GameType, difficulty: Difficulty, level: Int, shards: Int) {
        let progress = LevelProgress(
            gameType: gameType,
            difficulty: difficulty,
            level: level,
            isCompleted: true,
            highScore: shards
        )
        completedLevels[progress.id] = progress
        arcaneShards += shards
    }
    
    func isLevelCompleted(gameType: GameType, difficulty: Difficulty, level: Int) -> Bool {
        let id = "\(gameType.rawValue)_\(difficulty.rawValue)_\(level)"
        return completedLevels[id]?.isCompleted ?? false
    }
    
    func totalCompletedLevels() -> Int {
        return completedLevels.values.filter { $0.isCompleted }.count
    }
    
    func highestDifficulty(for gameType: GameType) -> Difficulty? {
        let completed = completedLevels.values.filter { $0.gameType == gameType && $0.isCompleted }
        if completed.contains(where: { $0.difficulty == .master }) { return .master }
        if completed.contains(where: { $0.difficulty == .adept }) { return .adept }
        if completed.contains(where: { $0.difficulty == .beginner }) { return .beginner }
        return nil
    }
}

