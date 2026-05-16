import SwiftUI

struct AlgorithmTabView: View {
    @ObservedObject var vm: SimulationViewModel

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                algorithmGrid
                Divider()
                descriptionSection
                Divider()
                comparisonSection
                Spacer()
            }
            .padding(16)
        }
    }

    // MARK: - 알고리즘 2열 그리드

    private var algorithmGrid: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("알고리즘 선택", systemImage: "cpu").font(.headline)
            LazyVGrid(columns: columns, alignment: .leading, spacing: 8) {
                ForEach(AlgorithmType.allCases) { type in
                    Button {
                        vm.selectAlgorithm(type)
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: vm.selectedAlgorithmType == type
                                  ? "circle.fill" : "circle")
                                .foregroundColor(vm.selectedAlgorithmType == type
                                                 ? .accentColor : .secondary)
                                .font(.system(size: 12))
                            Text(type.rawValue)
                                .font(.system(size: 12))
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        .padding(.vertical, 4)
                        .padding(.horizontal, 6)
                        .background(
                            vm.selectedAlgorithmType == type
                            ? Color.accentColor.opacity(0.12)
                            : Color.clear
                        )
                        .cornerRadius(6)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - 알고리즘 설명

    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("설명", systemImage: "text.alignleft").font(.headline)
            Text(vm.selectedAlgorithmType.description)
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - 비교 모드

    private var comparisonSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("비교 모드", systemImage: "arrow.left.arrow.right").font(.headline)
            Toggle("비교 모드 활성화", isOn: Binding(
                get: { vm.comparisonMode },
                set: { vm.comparisonMode = $0; vm.applyComparisonMode() }
            ))
            .font(.system(size: 13))

            if vm.comparisonMode {
                HStack {
                    Text("비교 알고리즘")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                    Spacer()
                    Picker("", selection: Binding(
                        get: { vm.comparisonAlgorithmType },
                        set: { vm.comparisonAlgorithmType = $0; vm.applyComparisonMode() }
                    )) {
                        ForEach(AlgorithmType.allCases) { t in
                            Text(t.rawValue).tag(t)
                        }
                    }
                    .pickerStyle(.menu)
                    .labelsHidden()
                }
                HStack(spacing: 6) {
                    Circle().fill(Color.orange).frame(width: 10, height: 10)
                    Text(vm.selectedAlgorithmType.rawValue).font(.system(size: 11))
                    Text("vs").foregroundColor(.secondary).font(.system(size: 11))
                    Circle().fill(Color.cyan).frame(width: 10, height: 10)
                    Text(vm.comparisonAlgorithmType.rawValue).font(.system(size: 11))
                }
            }
        }
    }
}
