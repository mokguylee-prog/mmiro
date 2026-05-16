import Foundation

enum Direction: CaseIterable, Hashable, Codable {
    case north, east, south, west

    var opposite: Direction {
        switch self {
        case .north: return .south
        case .east:  return .west
        case .south: return .north
        case .west:  return .east
        }
    }

    var rotatedLeft: Direction {
        switch self {
        case .north: return .west
        case .east:  return .north
        case .south: return .east
        case .west:  return .south
        }
    }

    var rotatedRight: Direction {
        switch self {
        case .north: return .east
        case .east:  return .south
        case .south: return .west
        case .west:  return .north
        }
    }

    // (col, row) 델타 — row는 아래로 갈수록 증가, north = row 감소
    var offset: (dc: Int, dr: Int) {
        switch self {
        case .north: return ( 0, -1)
        case .east:  return ( 1,  0)
        case .south: return ( 0,  1)
        case .west:  return (-1,  0)
        }
    }

    // Canvas 렌더링용 회전 각도 (라디안, 북쪽이 위)
    var angle: Double {
        switch self {
        case .north: return 0
        case .east:  return .pi / 2
        case .south: return .pi
        case .west:  return -.pi / 2
        }
    }
}
