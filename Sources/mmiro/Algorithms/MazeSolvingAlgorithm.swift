import Foundation

protocol MazeSolvingAlgorithm {
    var name: String { get }
    var floodValues: [[Int]]? { get }

    mutating func reset(maze: Maze, mouse: Mouse)
    mutating func nextMove(mouse: Mouse, knownMaze: Maze, actualMaze: Maze) -> Direction?
}

enum AlgorithmType: String, CaseIterable, Identifiable {
    case floodFill  = "Flood Fill"
    case leftWall   = "Left Wall Follower"
    case rightWall  = "Right Wall Follower"
    case aStar      = "A*"
    case bfs        = "BFS"
    case dfs        = "DFS"
    case onlyPoint  = "OnlyPoint"
    case tremaux    = "Tremaux"
    case deadEnd    = "Dead End Filling"
    case dijkstra   = "Dijkstra"
    case pledge     = "Pledge"

    var id: String { rawValue }

    var description: String {
        switch self {
        case .floodFill:  return "목표에서 BFS 거리값 계산 — 항상 낮은 값으로 이동"
        case .leftWall:   return "왼쪽 벽 유지하며 이동 (단순 연결 미로)"
        case .rightWall:  return "오른쪽 벽 유지하며 이동 (단순 연결 미로)"
        case .aStar:      return "맨해튼 휴리스틱 기반 최단 경로 탐색"
        case .bfs:        return "너비 우선 탐색 — 최단 경로 보장"
        case .dfs:        return "깊이 우선 탐색 — 빠르지만 최단 경로 아님"
        case .onlyPoint:  return "미방문 셀 우선, 막히면 시계방향 탈출"
        case .tremaux:    return "통로 방문 횟수 표시 — 모든 미로 완전 탐색 보장"
        case .deadEnd:    return "막다른 길 제거 후 남은 경로로 직행"
        case .dijkstra:   return "방향 전환 패널티 포함 — 꺾임 최소화 최단 경로"
        case .pledge:     return "회전 카운터로 루프·방 탈출 가능한 벽 추종"
        }
    }

    func make() -> any MazeSolvingAlgorithm {
        switch self {
        case .floodFill: return FloodFillAlgorithm()
        case .leftWall:  return WallFollowerAlgorithm(followLeft: true)
        case .rightWall: return WallFollowerAlgorithm(followLeft: false)
        case .aStar:     return AStarAlgorithm()
        case .bfs:       return BFSDFSAlgorithm(useBFS: true)
        case .dfs:       return BFSDFSAlgorithm(useBFS: false)
        case .onlyPoint: return OnlyPointAlgorithm()
        case .tremaux:   return TremauxAlgorithm()
        case .deadEnd:   return DeadEndFillingAlgorithm()
        case .dijkstra:  return DijkstraAlgorithm()
        case .pledge:    return PledgeAlgorithm()
        }
    }
}
