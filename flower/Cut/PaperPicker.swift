import SwiftUI

/// Picks the paper: four section tabs (classics, plaids, retro, cosy), and that section's
/// papers five to a row, each a little crooked, the chosen one inked and taped. Sits right
/// under the sheet (and on the tweak screen), so the sheet and flower change as you tap.
struct PaperPicker: View {
    @Binding var selection: Paper
    /// On the dark cutting mat (cream marks) or on the wall (ink marks).
    var onMat = true

    @State private var section: PaperGroup
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(selection: Binding<Paper>, onMat: Bool = true) {
        _selection = selection
        self.onMat = onMat
        _section = State(initialValue: selection.wrappedValue.group)
    }

    private static let perRow = 5
    private static let swatch: CGFloat = 44
    private static let tilts: [Double] = [-3, 2, -1.5, 3, -2.5, 1, -1, 2.5, -2, 1.5]

    private var papers: [Paper] { Paper.allCases.filter { $0.group == section } }
    /// Room for the biggest section, so the screen doesn't jump between tabs.
    private var rows: Int {
        let largest = PaperGroup.allCases.map { group in Paper.allCases.filter { $0.group == group }.count }.max() ?? 0
        return Int((Double(largest) / Double(Self.perRow)).rounded(.up))
    }

    var body: some View {
        VStack(spacing: 10) {
            tabs
            LazyVGrid(columns: Array(repeating: GridItem(.fixed(Self.swatch + 6), spacing: 8), count: Self.perRow),
                      spacing: 10) {
                ForEach(Array(papers.enumerated()), id: \.element) { index, paper in
                    swatch(paper, tilt: Self.tilts[index % Self.tilts.count])
                }
            }
            .frame(height: CGFloat(rows) * (Self.swatch + 10), alignment: .top)
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.15), value: selection)
    }

    private var tabs: some View {
        HStack(spacing: 6) {
            ForEach(PaperGroup.allCases, id: \.self) { group in
                let isChosen = group == section
                Button {
                    section = group
                } label: {
                    Text(group.name)
                        .font(Fonts.controlLabel())
                        .foregroundStyle(isChosen ? Color.ink : (onMat ? Color.cream : Color.ink))
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(isChosen ? Color.cream : (onMat ? Color.cream.opacity(0.12) : Color.kraft.toned(-0.06)))
                        .overlay(alignment: .bottom) {
                            if isChosen {
                                Rectangle().fill(Color.ink).frame(width: 26, height: 1.5).padding(.bottom, 8)
                            }
                        }
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(group.name) papers")
                .accessibilityAddTraits(isChosen ? .isSelected : [])
            }
        }
    }

    private func swatch(_ paper: Paper, tilt: Double) -> some View {
        let isChosen = paper == selection
        let mark = onMat ? Color.cream : Color.ink
        return Button {
            selection = paper
        } label: {
            PaperFill(paper: paper, scale: 6)
                .frame(width: Self.swatch, height: Self.swatch)
                .clipShape(.rect)
                .overlay { Rectangle().strokeBorder(mark, lineWidth: isChosen ? 2.5 : 0) }
                .background { Rectangle().fill(Color.ink.opacity(0.35)).offset(x: 2, y: 3) }
                .overlay(alignment: .top) {
                    if isChosen {
                        Rectangle().fill(Color.tape.opacity(0.9)).frame(width: 22, height: 8)
                            .rotationEffect(.degrees(-6)).offset(y: -4)
                    }
                }
                .rotationEffect(.degrees(tilt))
                .frame(width: Self.swatch + 6, height: Self.swatch + 6)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(paper.name) paper")
        .accessibilityAddTraits(isChosen ? .isSelected : [])
    }
}

#Preview {
    @Previewable @State var paper: Paper = .pumpkinPlaid
    PaperPicker(selection: $paper)
        .padding()
        .background(Color.mat)
}
