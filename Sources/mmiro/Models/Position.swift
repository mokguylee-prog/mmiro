import Foundation

struct Position: Hashable, Equatable, Codable {
    var col: Int
    var row: Int

    func moved(_ direction: Direction) -> Position {
        let (dc, dr) = direction.offset
        return Position(col: col + dc, row: row + dr)
    }

    func isValid(in size: Int) -> Bool {
        col >= 0 && col < size && row >= 0 && row < size
    }

    func manhattanDistance(to other: Position) -> Int {
        abs(col - other.col) + abs(row - other.row)
    }
}
