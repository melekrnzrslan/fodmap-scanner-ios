import SwiftUI

// MARK: - FODMAP Badge (Large — Result Screen)
// 96×96 circle with status icon + label below.
// Design rule: always the most prominent element on the result screen.

struct FODMAPBadge: View {
    let status: FODMAPStatus
    var animate: Bool = true

    @State private var appeared = false

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(status.backgroundColor)
                    .frame(width: 96, height: 96)
                    .shadow(
                        color: status.color.opacity(0.25),
                        radius: 12, x: 0, y: 4
                    )

                Image(systemName: status.sfSymbol)
                    .font(.system(size: 40, weight: .semibold))
                    .foregroundStyle(status.color)
            }
            .scaleEffect(appeared ? 1.0 : 0.6)
            .animation(
                animate
                    ? .spring(response: 0.5, dampingFraction: 0.65)
                    : .none,
                value: appeared
            )

            Text(status.label)
                .font(.appHeadline)
                .foregroundStyle(status.color)
                .opacity(appeared ? 1 : 0)
                .animation(.easeIn(duration: 0.25).delay(0.25), value: appeared)
        }
        .onAppear { appeared = true }
    }
}

// MARK: - Small Status Badge (List / History rows)

struct SmallStatusBadge: View {
    let status: FODMAPStatus

    var body: some View {
        ZStack {
            Circle()
                .fill(status.backgroundColor)
                .frame(width: 32, height: 32)
            Image(systemName: status.sfSymbol)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(status.color)
        }
    }
}

// MARK: - Status Dot (Ingredient rows)

struct StatusDot: View {
    let status: FODMAPStatus
    var size: CGFloat = 8

    var body: some View {
        Circle()
            .fill(status.color)
            .frame(width: size, height: size)
    }
}

// MARK: - Previews

#Preview("Large Badge") {
    VStack(spacing: 32) {
        HStack(spacing: 24) {
            FODMAPBadge(status: .safe,    animate: false)
            FODMAPBadge(status: .caution, animate: false)
            FODMAPBadge(status: .avoid,   animate: false)
            FODMAPBadge(status: .unknown, animate: false)
        }
        HStack(spacing: 16) {
            SmallStatusBadge(status: .safe)
            SmallStatusBadge(status: .caution)
            SmallStatusBadge(status: .avoid)
            SmallStatusBadge(status: .unknown)
        }
    }
    .padding()
}
