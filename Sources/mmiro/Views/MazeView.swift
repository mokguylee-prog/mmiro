import SwiftUI

struct MazeView: View {
    let actualMaze: Maze
    let knownMaze: Maze
    let mouse: Mouse
    let comparisonMouse: Mouse?
    let floodValues: [[Int]]?
    let shortestPath: [Position]
    let showFloodValues: Bool
    let showPath: Bool
    let showKnownWalls: Bool
    let showSensorRange: Bool
    let showShortestPath: Bool
    let editMode: Bool
    var onToggleWall: ((Position, Direction) -> Void)? = nil

    // 드래그 중 이미 토글한 벽 추적 (중복 방지)
    @State private var dragToggledWalls: Set<String> = []

    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let cellSize = size / CGFloat(Maze.size)
            Canvas { ctx, _ in
                drawBackground(ctx: ctx, cellSize: cellSize)
                drawGoals(ctx: ctx, cellSize: cellSize)
                if showSensorRange  { drawSensorRange(ctx: ctx, cellSize: cellSize) }
                if showPath         { drawPath(ctx: ctx, mouse: mouse, color: .blue, cellSize: cellSize) }
                if let cm = comparisonMouse {
                    drawPath(ctx: ctx, mouse: cm, color: .cyan, cellSize: cellSize)
                }
                if showShortestPath && !shortestPath.isEmpty {
                    drawShortestPath(ctx: ctx, cellSize: cellSize)
                }
                drawWalls(ctx: ctx, cellSize: cellSize)
                if editMode { drawEditOverlay(ctx: ctx, cellSize: cellSize) }
                drawMouse(ctx: ctx, mouse: mouse, color: .orange, cellSize: cellSize)
                if let cm = comparisonMouse {
                    drawMouse(ctx: ctx, mouse: cm, color: .cyan, cellSize: cellSize)
                }
                if showFloodValues  { drawFloodOverlay(ctx: ctx, cellSize: cellSize) }
            }
            .frame(width: size, height: size)
            .gesture(editMode ? editGesture(cellSize: cellSize) : nil)
        }
        .aspectRatio(1, contentMode: .fit)
    }

    // MARK: - 편집 제스처

    private func editGesture(cellSize: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .local)
            .onChanged { value in
                if let (pos, dir) = wallAt(point: value.location, cellSize: cellSize) {
                    let key = "\(pos.col),\(pos.row),\(dir)"
                    if !dragToggledWalls.contains(key) {
                        dragToggledWalls.insert(key)
                        onToggleWall?(pos, dir)
                    }
                }
            }
            .onEnded { _ in dragToggledWalls.removeAll() }
    }

    // 클릭 좌표 → (셀 Position, 벽 Direction) 변환
    // 셀을 대각선으로 4분할해 가장 가까운 벽 판별
    private func wallAt(point: CGPoint, cellSize: CGFloat) -> (Position, Direction)? {
        let col = Int(point.x / cellSize)
        let row = Int(point.y / cellSize)
        guard col >= 0, col < Maze.size, row >= 0, row < Maze.size else { return nil }

        let localX = (point.x - CGFloat(col) * cellSize) / cellSize  // 0~1
        let localY = (point.y - CGFloat(row) * cellSize) / cellSize  // 0~1

        // 4개 삼각형: 대각선 기준으로 north/south/west/east 판별
        let direction: Direction
        if localY < localX && localY < 1 - localX {
            direction = .north
        } else if localY > localX && localY > 1 - localX {
            direction = .south
        } else if localX < localY && localX < 1 - localY {
            direction = .west
        } else {
            direction = .east
        }
        return (Position(col: col, row: row), direction)
    }

    // MARK: - 편집 모드 오버레이 (반투명 격자 강조)

    private func drawEditOverlay(ctx: GraphicsContext, cellSize: CGFloat) {
        // 편집 중임을 알리는 연한 오렌지 테두리
        let rect = CGRect(x: 0, y: 0,
                          width: cellSize * CGFloat(Maze.size),
                          height: cellSize * CGFloat(Maze.size))
        ctx.stroke(Path(rect), with: .color(.orange.opacity(0.6)),
                   style: StrokeStyle(lineWidth: 3))
    }

    // MARK: - 배경 (방문 셀)

    private func drawBackground(ctx: GraphicsContext, cellSize: CGFloat) {
        for row in 0..<Maze.size {
            for col in 0..<Maze.size {
                if knownMaze.cells[row][col].visited {
                    ctx.fill(Path(cellRect(row: row, col: col, cellSize: cellSize)),
                             with: .color(.blue.opacity(0.08)))
                }
            }
        }
    }

    // MARK: - 목표 셀

    private func drawGoals(ctx: GraphicsContext, cellSize: CGFloat) {
        for goal in actualMaze.goals {
            ctx.fill(Path(cellRect(row: goal.row, col: goal.col, cellSize: cellSize)),
                     with: .color(.green.opacity(0.35)))
        }
    }

    // MARK: - 센서 범위

    private func drawSensorRange(ctx: GraphicsContext, cellSize: CGFloat) {
        let pos = mouse.position
        for dir in Direction.allCases {
            guard !actualMaze.hasWall(at: pos, direction: dir),
                  let next = actualMaze.neighbor(of: pos, direction: dir) else { continue }
            ctx.fill(Path(cellRect(row: next.row, col: next.col, cellSize: cellSize)),
                     with: .color(.yellow.opacity(0.25)))
        }
        // 현재 셀도 강조
        ctx.fill(Path(cellRect(row: pos.row, col: pos.col, cellSize: cellSize)),
                 with: .color(.yellow.opacity(0.15)))
    }

    // MARK: - 이동 경로

    private func drawPath(ctx: GraphicsContext, mouse: Mouse, color: Color, cellSize: CGFloat) {
        guard mouse.path.count > 1 else { return }
        var path = Path()
        path.move(to: cellCenter(row: mouse.path[0].row, col: mouse.path[0].col, cellSize: cellSize))
        for pos in mouse.path.dropFirst() {
            path.addLine(to: cellCenter(row: pos.row, col: pos.col, cellSize: cellSize))
        }
        ctx.stroke(path, with: .color(color.opacity(0.45)), lineWidth: cellSize * 0.13)
    }

    // MARK: - 최단 경로

    private func drawShortestPath(ctx: GraphicsContext, cellSize: CGFloat) {
        guard shortestPath.count > 0 else { return }
        var path = Path()
        path.move(to: cellCenter(row: actualMaze.start.row, col: actualMaze.start.col, cellSize: cellSize))
        for pos in shortestPath {
            path.addLine(to: cellCenter(row: pos.row, col: pos.col, cellSize: cellSize))
        }
        ctx.stroke(path, with: .color(.red.opacity(0.85)),
                   style: StrokeStyle(lineWidth: cellSize * 0.18, lineCap: .round, lineJoin: .round))
    }

    // MARK: - 벽

    private func drawWalls(ctx: GraphicsContext, cellSize: CGFloat) {
        let wallThick: CGFloat = max(2, cellSize * 0.07)
        for row in 0..<Maze.size {
            for col in 0..<Maze.size {
                let pos = Position(col: col, row: row)
                for dir in Direction.allCases {
                    let (p1, p2) = wallEndpoints(row: row, col: col, direction: dir, cellSize: cellSize)
                    if actualMaze.hasWall(at: pos, direction: dir) {
                        var wp = Path(); wp.move(to: p1); wp.addLine(to: p2)
                        ctx.stroke(wp, with: .color(.white),
                                   style: StrokeStyle(lineWidth: wallThick, lineCap: .square))
                    } else if showKnownWalls && knownMaze.hasKnownWall(at: pos, direction: dir) {
                        var wp = Path(); wp.move(to: p1); wp.addLine(to: p2)
                        ctx.stroke(wp, with: .color(.gray.opacity(0.35)),
                                   style: StrokeStyle(lineWidth: wallThick * 0.5, dash: [3, 3]))
                    }
                }
            }
        }
    }

    // MARK: - 마우스

    private func drawMouse(ctx: GraphicsContext, mouse: Mouse, color: Color, cellSize: CGFloat) {
        let center = cellCenter(row: mouse.position.row, col: mouse.position.col, cellSize: cellSize)
        let r = cellSize * 0.36
        let angle = mouse.heading.angle
        var triangle = Path()
        let tip   = CGPoint(x: center.x + r * sin(angle),         y: center.y - r * cos(angle))
        let left  = CGPoint(x: center.x + r * 0.6 * sin(angle - 2.2), y: center.y - r * 0.6 * cos(angle - 2.2))
        let right = CGPoint(x: center.x + r * 0.6 * sin(angle + 2.2), y: center.y - r * 0.6 * cos(angle + 2.2))
        triangle.move(to: tip); triangle.addLine(to: left)
        triangle.addLine(to: right); triangle.closeSubpath()
        ctx.fill(triangle, with: .color(color))
        ctx.stroke(triangle, with: .color(.white.opacity(0.8)), lineWidth: 1)
    }

    // MARK: - Flood Fill 오버레이

    private func drawFloodOverlay(ctx: GraphicsContext, cellSize: CGFloat) {
        guard let values = floodValues else { return }
        let fontSize = max(6, cellSize * 0.26)
        for row in 0..<Maze.size {
            for col in 0..<Maze.size {
                let v = values[row][col]
                guard v != Int.max else { continue }
                ctx.draw(
                    Text("\(v)")
                        .font(.system(size: fontSize, weight: .medium, design: .monospaced))
                        .foregroundColor(.yellow.opacity(0.85)),
                    at: cellCenter(row: row, col: col, cellSize: cellSize)
                )
            }
        }
    }

    // MARK: - 헬퍼

    private func cellRect(row: Int, col: Int, cellSize: CGFloat) -> CGRect {
        CGRect(x: CGFloat(col) * cellSize, y: CGFloat(row) * cellSize,
               width: cellSize, height: cellSize)
    }

    private func cellCenter(row: Int, col: Int, cellSize: CGFloat) -> CGPoint {
        CGPoint(x: CGFloat(col) * cellSize + cellSize / 2,
                y: CGFloat(row) * cellSize + cellSize / 2)
    }

    private func wallEndpoints(row: Int, col: Int, direction: Direction, cellSize: CGFloat) -> (CGPoint, CGPoint) {
        let x = CGFloat(col) * cellSize, y = CGFloat(row) * cellSize
        switch direction {
        case .north: return (CGPoint(x: x,            y: y),            CGPoint(x: x + cellSize, y: y))
        case .south: return (CGPoint(x: x,            y: y + cellSize), CGPoint(x: x + cellSize, y: y + cellSize))
        case .west:  return (CGPoint(x: x,            y: y),            CGPoint(x: x,            y: y + cellSize))
        case .east:  return (CGPoint(x: x + cellSize, y: y),            CGPoint(x: x + cellSize, y: y + cellSize))
        }
    }
}
