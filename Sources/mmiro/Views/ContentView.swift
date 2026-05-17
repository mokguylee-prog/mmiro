import SwiftUI

struct ContentView: View {
    @StateObject private var vm = SimulationViewModel()
    @State private var selectedTab = 0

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

            VStack(spacing: 0) {
                tabBar
                Divider()
                tabContent
            }
            .frame(width: 270)
        }
        .frame(minWidth: 760, minHeight: 560)
    }

    // MARK: - 커스텀 탭 바

    private var tabBar: some View {
        HStack(spacing: 2) {
            tabButton("미로",    icon: "square.grid.3x3", index: 0)
            tabButton("알고리즘", icon: "cpu",              index: 1)
            tabButton("실행",    icon: "gauge",            index: 2)

            Spacer()

            Rectangle()
                .fill(Color.secondary.opacity(0.35))
                .frame(width: 1, height: 16)
                .padding(.horizontal, 4)

            Button { vm.reset() } label: {
                Image(systemName: "backward.end.fill").font(.system(size: 13))
            }
            .buttonStyle(.borderless)
            .help("리셋")

            Button { playPause() } label: {
                Image(systemName: playIcon)
                    .font(.system(size: 14))
                    .foregroundColor(playColor)
            }
            .buttonStyle(.borderless)
            .help(vm.simState == .running ? "일시정지" : "재생")

            Button { vm.step() } label: {
                Image(systemName: "forward.end.fill").font(.system(size: 13))
            }
            .buttonStyle(.borderless)
            .help("한 스텝")
            .disabled(vm.simState == .running || vm.simState == .solved || vm.simState == .stuck)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color(NSColor.controlBackgroundColor))
    }

    private func tabButton(_ title: String, icon: String, index: Int) -> some View {
        let selected = selectedTab == index
        return Button { selectedTab = index } label: {
            VStack(spacing: 2) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: selected ? .semibold : .regular))
                Text(title)
                    .font(.system(size: 10, weight: selected ? .semibold : .regular))
            }
            .foregroundColor(selected ? .accentColor : .secondary)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(selected ? Color.accentColor.opacity(0.12) : Color.clear)
            )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var tabContent: some View {
        switch selectedTab {
        case 0: MazeTabView(vm: vm)
        case 1: AlgorithmTabView(vm: vm)
        default: RunTabView(vm: vm)
        }
    }

    // MARK: - 컨트롤 헬퍼

    private var playIcon: String {
        vm.simState == .running ? "pause.fill" : "play.fill"
    }

    private var playColor: Color {
        switch vm.simState {
        case .solved: return .green
        case .stuck:  return .red
        default:      return .accentColor
        }
    }

    private func playPause() {
        switch vm.simState {
        case .running:        vm.pause()
        case .solved, .stuck: vm.reset(); vm.play()
        default:              vm.play()
        }
    }
}
