import SwiftUI

struct MazeTabView: View {
    @ObservedObject var vm: SimulationViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                presetSection
                Divider()
                randomSection
                Divider()
                infoSection
                Spacer()
            }
            .padding(16)
        }
    }

    // MARK: - 프리셋 선택

    private var presetSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("프리셋 미로", systemImage: "square.grid.3x3").font(.headline)
            ForEach(MazePreset.allCases) { preset in
                Button {
                    vm.selectPreset(preset)
                } label: {
                    HStack {
                        Image(systemName: vm.selectedPreset == preset ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(vm.selectedPreset == preset ? .accentColor : .secondary)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(preset.rawValue).font(.system(size: 13, weight: .medium))
                            Text(presetDescription(preset))
                                .font(.system(size: 11))
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - 랜덤 생성

    private var randomSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("랜덤 미로 생성", systemImage: "dice").font(.headline)
            Picker("생성 방식", selection: $vm.selectedGenerator) {
                ForEach(GeneratorType.allCases) { g in
                    Text(g.rawValue).tag(g)
                }
            }
            .pickerStyle(.menu)
            Text(generatorDescription(vm.selectedGenerator))
                .font(.system(size: 11))
                .foregroundColor(.secondary)
            Button {
                vm.generateRandomMaze()
            } label: {
                Label("새 미로 생성", systemImage: "arrow.clockwise")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
        }
    }

    // MARK: - 미로 정보

    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("미로 정보", systemImage: "info.circle").font(.headline)
            infoRow(label: "크기",  value: "16 × 16")
            infoRow(label: "시작",  value: "(\(vm.actualMaze.start.col), \(vm.actualMaze.start.row))")
            infoRow(label: "목표",  value: "중앙 2 × 2")
            infoRow(label: "전체 셀", value: "256")
        }
        .font(.system(size: 13))
    }

    private func infoRow(label: String, value: String) -> some View {
        HStack {
            Text(label).foregroundColor(.secondary)
            Spacer()
            Text(value).fontWeight(.medium)
        }
    }

    private func presetDescription(_ preset: MazePreset) -> String {
        switch preset {
        case .empty:   return "외벽만 있는 빈 미로 — 기본 테스트용"
        case .classic: return "실제 대회풍 복잡한 미로"
        case .spiral:  return "나선형 미로 — Wall Follower 극한 테스트"
        }
    }

    private func generatorDescription(_ gen: GeneratorType) -> String {
        switch gen {
        case .recursiveBacktracker: return "DFS 기반 — 긴 복도와 적은 분기"
        case .prim:                 return "Frontier 기반 — 짧은 분기가 많음"
        }
    }
}
