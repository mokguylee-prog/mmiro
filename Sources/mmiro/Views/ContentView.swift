import SwiftUI

struct ContentView: View {
    @StateObject private var vm = SimulationViewModel()

    var body: some View {
        HStack(spacing: 0) {
            MazeView(
                actualMaze: vm.actualMaze,
                knownMaze: vm.knownMaze,
                mouse: vm.mouse,
                comparisonMouse: vm.comparisonMousePublished,
                floodValues: vm.floodValues,
                shortestPath: vm.shortestPath,
                showFloodValues: vm.showFloodValues && vm.selectedAlgorithmType == .floodFill,
                showPath: vm.showPath,
                showKnownWalls: vm.showKnownWalls,
                showSensorRange: vm.showSensorRange,
                showShortestPath: vm.showShortestPath,
                editMode: vm.editMode,
                onToggleWall: { pos, dir in vm.toggleWall(at: pos, direction: dir) }
            )
            .background(Color.black)
            .padding(12)

            Divider()

            TabView {
                MazeTabView(vm: vm)
                    .tabItem { Label("미로", systemImage: "square.grid.3x3") }
                AlgorithmTabView(vm: vm)
                    .tabItem { Label("알고리즘", systemImage: "cpu") }
                RunTabView(vm: vm)
                    .tabItem { Label("실행", systemImage: "play.circle") }
            }
            .frame(width: 270)
        }
        .frame(minWidth: 760, minHeight: 560)
    }
}
