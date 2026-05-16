import Foundation

struct PledgeAlgorithm: MazeSolvingAlgorithm {
    let name = "Pledge"
    var floodValues: [[Int]]? { nil }

    private var initialHeading: Direction = .north
    private var turnCounter: Int = 0       // 양수: 우회전 누적, 음수: 좌회전 누적
    private var followingWall: Bool = false

    init() {}

    mutating func reset(maze: Maze, mouse: Mouse) {
        initialHeading = mouse.heading
        turnCounter = 0
        followingWall = false
    }

    mutating func nextMove(mouse: Mouse, knownMaze: Maze, actualMaze: Maze) -> Direction? {
        if actualMaze.goals.contains(mouse.position) { return nil }

        let pos = mouse.position

        if !followingWall {
            // 초기 방향으로 직진 시도
            if !actualMaze.hasWall(at: pos, direction: initialHeading) {
                return initialHeading
            }
            // 벽을 만남 → 벽 따라가기 시작 (오른쪽 벽)
            followingWall = true
        }

        // 벽 따라가기: 우측 벽 유지 (right-hand rule)
        // 우선순위: 우측 → 직진 → 좌측 → 후진
        let heading = mouse.heading
        let right   = heading.rotatedRight
        let left    = heading.rotatedLeft
        let back    = heading.opposite

        let chosen: Direction
        if !actualMaze.hasWall(at: pos, direction: right) {
            chosen = right
        } else if !actualMaze.hasWall(at: pos, direction: heading) {
            chosen = heading
        } else if !actualMaze.hasWall(at: pos, direction: left) {
            chosen = left
        } else {
            chosen = back
        }

        // 회전 카운터 업데이트
        turnCounter += turnDelta(from: heading, to: chosen)

        // 카운터 0 & 초기 방향으로 이동 가능 → 자유 직진 모드로 복귀
        if turnCounter == 0 && chosen == initialHeading {
            followingWall = false
        }

        return chosen
    }

    // 두 방향 간 시계방향 회전 수 (우회전 +1, 좌회전 -1, 180도 ±2)
    private func turnDelta(from: Direction, to: Direction) -> Int {
        let order: [Direction] = [.north, .east, .south, .west]
        guard let fi = order.firstIndex(of: from),
              let ti = order.firstIndex(of: to) else { return 0 }
        var delta = ti - fi
        if delta > 2  { delta -= 4 }
        if delta < -2 { delta += 4 }
        return delta
    }
}
