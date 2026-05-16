import Foundation

struct Mouse {
    var position: Position
    var heading: Direction
    var path: [Position]
    var stepCount: Int

    init(start: Position = Position(col: 0, row: 15), heading: Direction = .north) {
        self.position = start
        self.heading = heading
        self.path = [start]
        self.stepCount = 0
    }

    mutating func move(direction: Direction) {
        heading = direction
        position = position.moved(direction)
        path.append(position)
        stepCount += 1
    }
}
