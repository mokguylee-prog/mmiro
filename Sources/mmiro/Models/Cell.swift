import Foundation

struct Cell: Codable {
    // 실제 미로 벽 — 시뮬레이터(신)만 알고 있음
    var walls: Set<Direction>
    // 마우스가 센서로 발견한 벽
    var knownWalls: Set<Direction>
    var visited: Bool

    init(walls: Set<Direction> = []) {
        self.walls = walls
        self.knownWalls = []
        self.visited = false
    }
}
