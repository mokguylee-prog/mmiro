import Foundation

enum GeneratorType: String, CaseIterable, Identifiable {
    case recursiveBacktracker = "Recursive Backtracker"
    case prim                 = "Prim's"
    var id: String { rawValue }
}

enum MazeGenerator {
    static func generate(using type: GeneratorType) -> Maze {
        switch type {
        case .recursiveBacktracker: return recursiveBacktracker()
        case .prim:                 return prim()
        }
    }

    // MARK: - Recursive Backtracker (DFS 기반 — 긴 복도 선호)
    static func recursiveBacktracker() -> Maze {
        let size = Maze.size
        var cells = Array(repeating: Array(repeating: Cell(), count: size), count: size)
        var visited = Array(repeating: Array(repeating: false, count: size), count: size)

        func carve(from pos: Position) {
            visited[pos.row][pos.col] = true
            let dirs = Direction.allCases.shuffled()
            for dir in dirs {
                let next = pos.moved(dir)
                guard next.isValid(in: size), !visited[next.row][next.col] else { continue }
                // 두 셀 사이 벽 제거
                cells[pos.row][pos.col].walls.remove(dir)
                cells[next.row][next.col].walls.remove(dir.opposite)
                carve(from: next)
            }
        }

        // 초기 외벽 설정
        cells = addBoundaryWalls(cells, size: size)
        // 내부 벽 전체 추가 후 통로 뚫기
        for r in 0..<size { for c in 0..<size {
            for dir in Direction.allCases { cells[r][c].walls.insert(dir) }
        }}
        cells = addBoundaryWalls(cells, size: size)
        carve(from: Position(col: 0, row: size - 1))
        return Maze(cells: cells)
    }

    // MARK: - Prim's Algorithm (짧은 분기 선호)
    static func prim() -> Maze {
        let size = Maze.size
        var cells = Array(repeating: Array(repeating: Cell(), count: size), count: size)
        var inMaze = Array(repeating: Array(repeating: false, count: size), count: size)

        // 내부 벽 전체 설정
        for r in 0..<size { for c in 0..<size {
            for dir in Direction.allCases { cells[r][c].walls.insert(dir) }
        }}
        cells = addBoundaryWalls(cells, size: size)

        let start = Position(col: 0, row: size - 1)
        inMaze[start.row][start.col] = true

        // frontier: (벽으로 막힌 인접 셀, 그 셀에서 온 방향)
        var frontier: [(pos: Position, from: Position)] = []
        addFrontier(of: start, inMaze: inMaze, size: size, to: &frontier)

        while !frontier.isEmpty {
            let idx = Int.random(in: 0..<frontier.count)
            let (pos, from) = frontier[idx]
            frontier.remove(at: idx)

            guard !inMaze[pos.row][pos.col] else { continue }
            inMaze[pos.row][pos.col] = true

            // from → pos 방향 벽 제거
            let dir = directionFrom(from, to: pos)!
            cells[from.row][from.col].walls.remove(dir)
            cells[pos.row][pos.col].walls.remove(dir.opposite)

            addFrontier(of: pos, inMaze: inMaze, size: size, to: &frontier)
        }
        return Maze(cells: cells)
    }

    // MARK: - 헬퍼

    private static func addBoundaryWalls(_ cells: [[Cell]], size: Int) -> [[Cell]] {
        var c = cells
        for col in 0..<size {
            c[0][col].walls.insert(.north)
            c[size-1][col].walls.insert(.south)
        }
        for row in 0..<size {
            c[row][0].walls.insert(.west)
            c[row][size-1].walls.insert(.east)
        }
        return c
    }

    private static func addFrontier(of pos: Position, inMaze: [[Bool]], size: Int,
                                    to frontier: inout [(pos: Position, from: Position)]) {
        for dir in Direction.allCases {
            let next = pos.moved(dir)
            guard next.isValid(in: size), !inMaze[next.row][next.col] else { continue }
            frontier.append((pos: next, from: pos))
        }
    }

    private static func directionFrom(_ from: Position, to: Position) -> Direction? {
        Direction.allCases.first { $0.offset.dc == to.col - from.col && $0.offset.dr == to.row - from.row }
    }
}
