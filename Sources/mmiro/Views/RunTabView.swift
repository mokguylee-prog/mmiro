import SwiftUI

struct RunTabView: View {
    @ObservedObject var vm: SimulationViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                playbackSection
                Divider()
                displaySection
                Divider()
                statsSection
                Spacer()
            }
            .padding(16)
        }
    }

    // MARK: - 재생 컨트롤

    private var playbackSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("컨트롤", systemImage: "play.circle").font(.headline)
            HStack(spacing: 10) {
                Button { vm.reset() } label: {
                    Image(systemName: "backward.end.fill")
                }
                .help("리셋")
                .buttonStyle(.bordered)

                Button { playPause() } label: {
                    Image(systemName: vm.simState == .running ? "pause.fill" : "play.fill")
                }
                .help(vm.simState == .running ? "일시정지" : "재생")
                .buttonStyle(.borderedProminent)

                Button { vm.step() } label: {
                    Image(systemName: "forward.end.fill")
                }
                .help("한 스텝")
                .buttonStyle(.bordered)
                .disabled(vm.simState == .running || vm.simState == .solved || vm.simState == .stuck)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("속도: \(String(format: "%.1f", vm.speed)) step/s")
                    .font(.caption).foregroundColor(.secondary)
                Slider(value: $vm.speed, in: 0.5...30) { _ in vm.updateSpeed() }
            }
        }
    }

    // MARK: - 표시 옵션

    private var displaySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("표시 옵션", systemImage: "eye").font(.headline)
            Group {
                Toggle("Flood Fill 거리값", isOn: $vm.showFloodValues)
                    .disabled(vm.selectedAlgorithmType != .floodFill)
                Toggle("이동 경로", isOn: $vm.showPath)
                Toggle("발견된 벽 점선", isOn: $vm.showKnownWalls)
                Toggle("센서 범위", isOn: $vm.showSensorRange)
                Toggle("최단 경로 표시", isOn: Binding(
                    get: { vm.showShortestPath },
                    set: { vm.showShortestPath = $0 }
                ))
            }
            .font(.system(size: 13))
        }
    }

    // MARK: - 통계

    private var statsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("통계", systemImage: "chart.bar").font(.headline)

            if vm.comparisonMode {
                // 비교 모드: 헤더
                HStack {
                    Text("").frame(width: 60, alignment: .leading)
                    Spacer()
                    Circle().fill(Color.orange).frame(width: 8, height: 8)
                    Text(shortName(vm.selectedAlgorithmType))
                        .font(.system(size: 11)).foregroundColor(.secondary)
                    Circle().fill(Color.cyan).frame(width: 8, height: 8)
                    Text(shortName(vm.comparisonAlgorithmType))
                        .font(.system(size: 11)).foregroundColor(.secondary)
                }
                compareRow(label: "스텝",
                           v1: "\(vm.mouse.stepCount)",
                           v2: "\(vm.comparisonStepCount)")
                compareRow(label: "방문 셀",
                           v1: "\(vm.visitedCount)",
                           v2: "\(vm.comparisonVisitedCount)")
            } else {
                statRow(label: "스텝",     value: "\(vm.mouse.stepCount)")
                statRow(label: "방문 셀",  value: "\(vm.visitedCount) / 256")
            }
            statRow(label: "상태", value: stateLabel)

            if !vm.shortestPath.isEmpty {
                statRow(label: "최단 경로", value: "\(vm.shortestPath.count + 1) 셀")
            }
        }
        .font(.system(size: 13))
    }

    private func statRow(label: String, value: String) -> some View {
        HStack {
            Text(label).foregroundColor(.secondary)
            Spacer()
            Text(value).fontWeight(.medium)
        }
    }

    private func compareRow(label: String, v1: String, v2: String) -> some View {
        HStack {
            Text(label).foregroundColor(.secondary).frame(width: 60, alignment: .leading)
            Spacer()
            Text(v1).fontWeight(.medium).foregroundColor(.orange)
            Text("|").foregroundColor(.secondary)
            Text(v2).fontWeight(.medium).foregroundColor(.cyan)
        }
    }

    private var stateLabel: String {
        switch vm.simState {
        case .idle:    return "대기"
        case .running: return "탐색 중"
        case .paused:  return "일시정지"
        case .solved:  return "도달 완료"
        case .stuck:   return "막힘"
        }
    }

    private func shortName(_ type: AlgorithmType) -> String {
        String(type.rawValue.prefix(8))
    }

    private func playPause() {
        switch vm.simState {
        case .running:          vm.pause()
        case .solved, .stuck:   vm.reset(); vm.play()
        default:                vm.play()
        }
    }
}
