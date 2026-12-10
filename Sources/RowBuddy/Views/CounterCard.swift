import SwiftUI

struct CounterCard: View {
    let title: String
    let value: Int
    var subtitle: String? = nil
    /// Lights the card up (e.g. on an increase row).
    var highlighted = false
    var badge: String? = nil
    /// nil hides the −/+ buttons (e.g. when the value is computed automatically).
    var onDecrement: (() -> Void)? = nil
    var onIncrement: (() -> Void)? = nil
    var decrementShortcut: KeyEquivalent? = nil
    var incrementShortcut: KeyEquivalent? = nil

    private let highlightColor = Color.rowBuddyHighlight

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 4) {
                Text(title)
                if let badge {
                    Image(systemName: "arrow.up.circle.fill")
                        .foregroundStyle(highlightColor)
                        .help(badge)
                        .accessibilityLabel(badge)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            Text("\(value)")
                .font(.system(size: 36, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(highlighted ? highlightColor : .primary)
                .contentTransition(.numericText(value: Double(value)))

            Text(subtitle ?? " ")
                .font(.caption2)
                .foregroundStyle(highlighted ? AnyShapeStyle(highlightColor) : AnyShapeStyle(.secondary))
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            HStack(spacing: 8) {
                if let onDecrement, let onIncrement {
                    stepButton("minus", action: onDecrement, shortcut: decrementShortcut)
                    stepButton("plus", action: onIncrement, shortcut: incrementShortcut)
                } else {
                    Text("Auto")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                        .frame(height: 22)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .padding(.horizontal, 6)
        .background(
            highlighted ? AnyShapeStyle(highlightColor.opacity(0.12)) : AnyShapeStyle(.quaternary.opacity(0.6)),
            in: RoundedRectangle(cornerRadius: 10)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(highlightColor, lineWidth: highlighted ? 2 : 0)
        )
        .animation(.snappy, value: value)
        .animation(.snappy, value: highlighted)
    }

    @ViewBuilder
    private func stepButton(_ symbol: String, action: @escaping () -> Void, shortcut: KeyEquivalent?) -> some View {
        let button = Button(action: action) {
            Image(systemName: symbol)
                .frame(width: 22, height: 16)
        }
        .buttonStyle(.bordered)
        .buttonBorderShape(.capsule)

        if let shortcut {
            button.keyboardShortcut(shortcut, modifiers: [])
        } else {
            button
        }
    }
}
