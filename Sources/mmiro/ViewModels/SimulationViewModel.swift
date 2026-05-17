import SwiftUI
import Combine
import AppKit

enum SimState {
    case idle, running, paused, solved, stuck
}

@MainActor
class SimulationViewModel: ObservableObject {
    // MARK: - 미로
    @Published var actualMaze: Maze
    @Published var knownMaze: Maze
    @Published var selectedPreset: MazePreset = .empty
    @Published var selectedGenerator: GeneratorType = .recursiveBacktracker

    // MARK: - 편집 모드
    @Published var editMode: Bool = false

    // MARK: - 마우스 & 시뮬레이션
    @Published var mouse: Mouse
    @Published var simState: SimState = .idle
    @Published var speed: Double = 30.0

    // MARK: - 알고리즘
    @Published var selectedAlgorithmType: AlgorithmType = .floodFill
    private var algorithm: any MazeSolvingAlgorithm

    // MARK: - 비교 모드
    @Published var comparisonMode: Bool = false
    @Published var comparisonAlgorithmType: AlgorithmType = .aStar
    private var comparisonMouse: Mouse?
    private var comparisonKnownMaze: Maze?
    private var comparisonAlgorithm: (any MazeSolvingAlgorithm)?
    @Published private(set) var comparisonMousePublished: Mouse? = nil

    // MARK: - 시각화 옵션
    @Published var showFloodValues: Bool = true
    @Published var showPath: Bool = true
    @Published var showKnownWalls: Bool = true
    @Published var showSensorRange: Bool = true
    @Published var showShortestPath: Bool = true
    @Published private(set) var shortestPath: [Position] = []

    // MARK: - Timer
    private var timer: AnyCancellable?

    // MARK: - Computed

    var visitedCount: Int {
        knownMaze.cells.flatMap { $0 }.filter { $0.visited }.count
    }

    var comparisonVisitedCount: Int {
        comparisonKnownMaze?.cells.flatMap { $0 }.filter { $0.visited }.count ?? 0
    }

    var comparisonStepCount: Int { comparisonMouse?.stepCount ?? 0 }

    var floodValues: [[Int]]? { algorithm.floodValues }

    // MARK: - Init

    init() {
        let maze = MazePreset.empty.build()
        let emptyKnown = SimulationViewModel.makeEmptyKnown(from: maze)
        self.actualMaze = maze
        self.knownMaze = emptyKnown
        self.mouse = Mouse(start: maze.start)
        self.algorithm = AlgorithmType.floodFill.make()
        self.algorithm.reset(maze: emptyKnown, mouse: Mouse(start: maze.start))
        postInit()
    }

    private func postInit() {
        knownMaze.scanWalls(at: mouse.position, from: actualMaze)
        algorithm.reset(maze: knownMaze, mouse: mouse)
    }

    // MARK: - 컨트롤

    func play() {
        guard simState != .solved && simState != .stuck else { return }
        simState = .running
        scheduleTimer()
    }

    func pause() {
        simState = .paused
        timer?.cancel()
    }

    func step() {
        guard simState != .solved && simState != .stuck else { return }
        performStep()
    }

    func reset() {
        timer?.cancel()
        shortestPath = []
        setupMaze(actualMaze)
    }

    func selectPreset(_ preset: MazePreset) {
        selectedPreset = preset
        timer?.cancel()
        shortestPath = []
        setupMaze(preset.build())
    }

    func generateRandomMaze() {
        timer?.cancel()
        shortestPath = []
        setupMaze(buildRandomMaze(using: selectedGenerator))
    }

    func selectAlgorithm(_ type: AlgorithmType) {
        selectedAlgorithmType = type
        reset()
    }

    func updateSpeed() {
        if simState == .running { timer?.cancel(); scheduleTimer() }
    }

    // MARK: - 비교 모드

    func applyComparisonMode() {
        if comparisonMode {
            comparisonMouse = Mouse(start: actualMaze.start)
            comparisonKnownMaze = SimulationViewModel.makeEmptyKnown(from: actualMaze)
            comparisonAlgorithm = comparisonAlgorithmType.make()
            comparisonKnownMaze!.scanWalls(at: comparisonMouse!.position, from: actualMaze)
            comparisonAlgorithm!.reset(maze: comparisonKnownMaze!, mouse: comparisonMouse!)
            comparisonMousePublished = comparisonMouse
        } else {
            comparisonMouse = nil
            comparisonKnownMaze = nil
            comparisonAlgorithm = nil
            comparisonMousePublished = nil
        }
    }

    // MARK: - 내부

    private func setupMaze(_ maze: Maze) {
        actualMaze = maze
        knownMaze = SimulationViewModel.makeEmptyKnown(from: maze)
        mouse = Mouse(start: maze.start)
        algorithm = selectedAlgorithmType.make()
        simState = .idle
        knownMaze.scanWalls(at: mouse.position, from: actualMaze)
        algorithm.reset(maze: knownMaze, mouse: mouse)

        if comparisonMode {
            comparisonMouse = Mouse(start: maze.start)
            comparisonKnownMaze = SimulationViewModel.makeEmptyKnown(from: maze)
            comparisonAlgorithm = comparisonAlgorithmType.make()
            comparisonKnownMaze!.scanWalls(at: comparisonMouse!.position, from: actualMaze)
            comparisonAlgorithm!.reset(maze: comparisonKnownMaze!, mouse: comparisonMouse!)
            comparisonMousePublished = comparisonMouse
        }
    }

    private func scheduleTimer() {
        let interval = 1.0 / speed
        timer = Timer.publish(every: interval, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in Task { @MainActor in self?.performStep() } }
    }

    private func performStep() {
        guard simState == .running || simState == .paused || simState == .idle else { return }

        // 메인 마우스 스텝
        let mainSolved = stepMouse(
            mouse: &mouse,
            knownMaze: &knownMaze,
            algorithm: &algorithm
        )

        // 비교 마우스 스텝
        if comparisonMode,
           var cm = comparisonMouse,
           var ck = comparisonKnownMaze,
           var ca = comparisonAlgorithm {
            _ = stepMouse(mouse: &cm, knownMaze: &ck, algorithm: &ca)
            comparisonMouse = cm
            comparisonKnownMaze = ck
            comparisonAlgorithm = ca
            comparisonMousePublished = cm
        }

        if mainSolved {
            simState = .solved
            timer?.cancel()
            computeShortestPath()
        } else if simState == .running && algorithm.floodValues == nil {
            // stuck 감지는 nextMove nil 반환 시 처리됨
        }
    }

    // 한 마우스를 한 스텝 진행. true 반환 = solved
    private func stepMouse(
        mouse: inout Mouse,
        knownMaze: inout Maze,
        algorithm: inout any MazeSolvingAlgorithm
    ) -> Bool {
        guard let direction = algorithm.nextMove(mouse: mouse, knownMaze: knownMaze, actualMaze: actualMaze) else {
            if actualMaze.goals.contains(mouse.position) { return true }
            simState = .stuck; timer?.cancel()
            return false
        }
        guard !actualMaze.hasWall(at: mouse.position, direction: direction) else {
            simState = .stuck; timer?.cancel()
            return false
        }
        mouse.move(direction: direction)
        knownMaze.scanWalls(at: mouse.position, from: actualMaze)
        return actualMaze.goals.contains(mouse.position)
    }

    private func computeShortestPath() {
        guard showShortestPath else { return }
        var frontier = [actualMaze.start]
        var cameFrom: [Position: Position] = [:]
        var visited = Set<Position>([actualMaze.start])
        while !frontier.isEmpty {
            let cur = frontier.removeFirst()
            if actualMaze.goals.contains(cur) {
                var path: [Position] = []
                var p = cur
                while p != actualMaze.start { path.append(p); p = cameFrom[p]! }
                shortestPath = path.reversed()
                return
            }
            for dir in Direction.allCases {
                guard !actualMaze.hasWall(at: cur, direction: dir),
                      let next = actualMaze.neighbor(of: cur, direction: dir),
                      !visited.contains(next) else { continue }
                visited.insert(next)
                cameFrom[next] = cur
                frontier.append(next)
            }
        }
    }

    private static func makeEmptyKnown(from maze: Maze) -> Maze {
        Maze(
            cells: Array(repeating: Array(repeating: Cell(), count: Maze.size), count: Maze.size),
            start: maze.start,
            goals: maze.goals
        )
    }

    // MARK: - 편집

    func toggleWall(at pos: Position, direction: Direction) {
        guard pos.isValid(in: Maze.size) else { return }
        guard !isBoundaryWall(pos: pos, direction: direction) else { return }

        if actualMaze.hasWall(at: pos, direction: direction) {
            actualMaze.cells[pos.row][pos.col].walls.remove(direction)
            if let nb = actualMaze.neighbor(of: pos, direction: direction) {
                actualMaze.cells[nb.row][nb.col].walls.remove(direction.opposite)
            }
        } else {
            actualMaze.cells[pos.row][pos.col].walls.insert(direction)
            if let nb = actualMaze.neighbor(of: pos, direction: direction) {
                actualMaze.cells[nb.row][nb.col].walls.insert(direction.opposite)
            }
        }
        // 편집 후 시뮬레이션 초기화
        knownMaze = SimulationViewModel.makeEmptyKnown(from: actualMaze)
        mouse = Mouse(start: actualMaze.start)
        algorithm = selectedAlgorithmType.make()
        simState = .idle
        shortestPath = []
        knownMaze.scanWalls(at: mouse.position, from: actualMaze)
        algorithm.reset(maze: knownMaze, mouse: mouse)
    }

    private func isBoundaryWall(pos: Position, direction: Direction) -> Bool {
        switch direction {
        case .north: return pos.row == 0
        case .south: return pos.row == Maze.size - 1
        case .west:  return pos.col == 0
        case .east:  return pos.col == Maze.size - 1
        }
    }

    // MARK: - 저장 / 불러오기

    func saveMaze() {
        let panel = NSSavePanel()
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd_HHmmss"
        panel.title = "미로 저장"
        panel.nameFieldStringValue = "maze_\(formatter.string(from: Date()))"
        panel.allowedContentTypes = [.init(filenameExtension: "mmaze")!]
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let data = try JSONEncoder().encode(actualMaze)
            try data.write(to: url)
        } catch {
            print("저장 실패: \(error)")
        }
    }

    func loadMaze() {
        let panel = NSOpenPanel()
        panel.title = "미로 불러오기"
        panel.allowedContentTypes = [.init(filenameExtension: "mmaze")!]
        panel.allowsMultipleSelection = false
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let data = try Data(contentsOf: url)
            let maze = try JSONDecoder().decode(Maze.self, from: data)
            timer?.cancel()
            shortestPath = []
            setupMaze(maze)
        } catch {
            print("불러오기 실패: \(error)")
        }
    }
}
