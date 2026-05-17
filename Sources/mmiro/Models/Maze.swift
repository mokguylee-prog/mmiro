import Foundation

struct Maze: Codable {
    static let size = 16

    // cells[row][col], row 0 = 맨 위, row 15 = 맨 아래
    var cells: [[Cell]]
    let start: Position
    let goals: Set<Position>

    init(cells: [[Cell]], start: Position = Position(col: 0, row: 15),
         goals: Set<Position> = [
            Position(col: 7, row: 7), Position(col: 8, row: 7),
            Position(col: 7, row: 8), Position(col: 8, row: 8)
         ]) {
        self.cells = cells
        self.start = start
        self.goals = goals
    }

    subscript(pos: Position) -> Cell {
        get { cells[pos.row][pos.col] }
        set { cells[pos.row][pos.col] = newValue }
    }

    func hasWall(at pos: Position, direction: Direction) -> Bool {
        guard pos.isValid(in: Self.size) else { return true }
        return cells[pos.row][pos.col].walls.contains(direction)
    }

    func hasKnownWall(at pos: Position, direction: Direction) -> Bool {
        guard pos.isValid(in: Self.size) else { return true }
        return cells[pos.row][pos.col].knownWalls.contains(direction)
    }

    func neighbor(of pos: Position, direction: Direction) -> Position? {
        let next = pos.moved(direction)
        return next.isValid(in: Self.size) ? next : nil
    }

    // 마우스가 현재 위치의 벽을 스캔해 knownMaze에 기록
    mutating func scanWalls(at pos: Position, from actualMaze: Maze) {
        for dir in Direction.allCases {
            let hasWall = actualMaze.hasWall(at: pos, direction: dir)
            if hasWall {
                cells[pos.row][pos.col].knownWalls.insert(dir)
                // 인접 셀의 반대편 벽도 동기화
                if let neighbor = neighbor(of: pos, direction: dir) {
                    cells[neighbor.row][neighbor.col].knownWalls.insert(dir.opposite)
                }
            }
        }
        cells[pos.row][pos.col].visited = true
    }
}

// MARK: - 미로 프리셋

enum MazePreset: String, CaseIterable, Identifiable {
    case empty   = "Empty"
    case classic = "Classic"
    case spiral  = "Spiral"

    var id: String { rawValue }

    func build() -> Maze {
        switch self {
        case .empty:   return MazeBuilder.empty()
        case .classic: return MazeBuilder.classic()
        case .spiral:  return MazeBuilder.spiral()
        }
    }
}

// Random 생성용 별도 함수 (enum에 associated value 없이 단순 유지)
func buildRandomMaze(using generator: GeneratorType) -> Maze {
    MazeGenerator.generate(using: generator)
}

// MARK: - MazeBuilder

enum MazeBuilder {
    static func empty() -> Maze {
        let size = Maze.size
        var cells = Array(repeating: Array(repeating: Cell(), count: size), count: size)

        // 외벽 설정
        for c in 0..<size {
            cells[0][c].walls.insert(.north)
            cells[size-1][c].walls.insert(.south)
        }
        for r in 0..<size {
            cells[r][0].walls.insert(.west)
            cells[r][size-1].walls.insert(.east)
        }
        return Maze(cells: cells)
    }

    // 실제 대회풍 미로 — 내부 벽을 하드코딩
    // 벽 데이터: (row, col, direction) 튜플 배열
    // 벽을 추가하면 반대편 셀에도 자동 반영
    static func classic() -> Maze {
        var maze = empty()
        let walls: [(Int, Int, Direction)] = [
            // 가로막 벽들 (row, col, 방향)
            (15,0,.north),(15,1,.north),(15,2,.north),(15,3,.north),
            (14,0,.north),(14,4,.north),(14,4,.west),
            (13,1,.east),(13,2,.east),(13,3,.east),
            (13,0,.north),(13,1,.north),
            (12,2,.east),(12,3,.east),(12,3,.north),(12,4,.north),
            (11,0,.east),(11,1,.east),(11,2,.north),
            (11,4,.north),(11,5,.north),(11,5,.west),
            (10,3,.east),(10,3,.north),(10,4,.west),
            (10,6,.north),(10,7,.north),(10,7,.west),
            (9,5,.east),(9,5,.north),(9,6,.west),
            (9,8,.north),(9,9,.north),
            (8,7,.east),(8,8,.north),(8,8,.west),
            (8,10,.north),(8,11,.west),
            (7,9,.east),(7,10,.east),
            (7,11,.north),(7,12,.north),(7,12,.west),
            (6,10,.east),(6,11,.east),
            (6,13,.north),(6,14,.west),
            (5,12,.east),(5,13,.east),
            (5,14,.north),(5,15,.west),
            (4,13,.east),(4,14,.north),
            (3,12,.east),(3,12,.north),(3,13,.west),
            (3,14,.east),(3,15,.west),
            (2,11,.east),(2,12,.west),
            (2,14,.east),(2,14,.north),
            (1,13,.east),(1,14,.west),(1,14,.north),
            (0,13,.east),(0,14,.west),
            // 우측 영역
            (15,8,.north),(15,9,.north),(15,10,.north),
            (14,8,.east),(14,9,.west),(14,10,.east),
            (13,9,.north),(13,9,.east),(13,10,.west),
            (12,10,.north),(12,11,.west),
            (11,9,.east),(11,10,.north),(11,10,.west),
            (10,11,.north),(10,12,.west),
            (9,10,.east),(9,11,.north),(9,12,.west),
            (8,12,.north),(8,13,.west),
            (7,13,.east),(7,14,.north),
            (6,12,.east),(6,13,.west),(6,14,.north),
            (5,11,.east),(5,12,.west),
            (4,11,.north),(4,12,.west),
            (3,10,.east),(3,11,.north),
            (2,9,.east),(2,10,.north),
            (1,8,.east),(1,9,.north),(1,10,.west),
            (0,8,.east),(0,9,.west),(0,10,.east),
        ]
        addWalls(to: &maze, walls: walls)
        return maze
    }

    static func spiral() -> Maze {
        var maze = empty()
        let size = Maze.size
        // 나선형 미로: 중심을 향해 시계방향으로 회전
        var r1 = 1, c1 = 1, r2 = size-2, c2 = size-2
        var walls: [(Int, Int, Direction)] = []
        while r1 < r2 && c1 < c2 {
            // 위쪽 행
            for c in c1...c2-1 { walls.append((r1, c, .south)) }
            // 오른쪽 열
            for r in r1...r2-1 { walls.append((r, c2, .west)) }
            // 아래쪽 행
            for c in (c1+1...c2).reversed() { walls.append((r2, c, .north)) }
            // 왼쪽 열 (입구 한 칸 비움, 범위 역전 방지)
            if r1 + 2 <= r2 {
                for r in (r1+2...r2).reversed() { walls.append((r, c1, .east)) }
            }
            r1 += 2; c1 += 2; r2 -= 2; c2 -= 2
        }
        addWalls(to: &maze, walls: walls)
        return maze
    }

    private static func addWalls(to maze: inout Maze, walls: [(Int, Int, Direction)]) {
        for (r, c, dir) in walls {
            guard r >= 0 && r < Maze.size && c >= 0 && c < Maze.size else { continue }
            maze.cells[r][c].walls.insert(dir)
            let pos = Position(col: c, row: r)
            if let neighbor = maze.neighbor(of: pos, direction: dir) {
                maze.cells[neighbor.row][neighbor.col].walls.insert(dir.opposite)
            }
        }
    }
}
