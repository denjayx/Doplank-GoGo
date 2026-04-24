import SwiftUI

struct SessionDetailView: View {
    @Environment(\.dismiss) private var dismiss

    let session: PlankSession
    var onDone: (() -> Void)? = nil

    private var scoreProgress: CGFloat {
        CGFloat(max(0, min(100, session.score))) / 100
    }

    private var headerMessage: String {
        switch session.rating {
        case .excellent:
            return "Outstanding endurance!"
        case .good:
            return "Strong hold and stable form."
        case .fair:
            return "Nice effort. Keep refining your alignment."
        case .poor:
            return "Good attempt. Let's improve posture consistency."
        }
    }

    private var correctionLabel: String {
        session.mistakeCount == 1 ? "1 form adjustment" : "\(session.mistakeCount) form adjustments"
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                VStack(spacing: 12) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(session.rating.color)
                        .frame(width: 80, height: 80)
                        .background(session.rating.color.opacity(0.2))
                        .clipShape(Circle())

                    Text("Session Complete!")
                        .font(.title).bold()

                    Text(headerMessage)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 40)

                VStack(spacing: 20) {
                    Text("EFFECTIVE PLANK DURATION")
                        .font(.caption).bold()
                        .foregroundStyle(.secondary)
                        .tracking(1)

                    Text(session.duration.formatted())
                        .font(.system(size: 60, weight: .bold, design: .rounded))

                    HStack(spacing: 32) {
                        VStack(spacing: 4) {
                            Text("PERFECT FORM")
                                .font(.caption2).bold()
                                .foregroundStyle(.secondary)
                            Text(session.perfectDuration.formatted())
                                .font(.title3).bold()
                                .foregroundStyle(.green)
                        }
                        
                        Divider()
                            .frame(height: 30)

                        VStack(spacing: 4) {
                            Text("NEEDS WORK")
                                .font(.caption2).bold()
                                .foregroundStyle(.secondary)
                            Text(session.imperfectDuration.formatted())
                                .font(.title3).bold()
                                .foregroundStyle(.orange)
                        }
                    }
                    .padding(.top, 4)

                    HStack(spacing: 6) {
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.caption)
                        Text(session.date.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption).bold()
                    }
                    .foregroundStyle(.green)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(.green.opacity(0.15))
                    .clipShape(Capsule())
                }
                .frame(maxWidth: .infinity)
                .padding(24)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .padding(.horizontal)

                HStack(spacing: 16) {
                    StatMetricCard(
                        title: "CORRECTIONS",
                        iconName: "exclamationmark.shield.fill",
                        value: "\(session.mistakeCount)",
                        subtitle: correctionLabel,
                        tintColor: .orange
                    )

                    StatMetricCard(
                        title: "FORM SCORE",
                        iconName: "star.fill",
                        value: "\(session.score)",
                        subtitle: "Out of 100",
                        tintColor: .yellow
                    )
                }
                .padding(.horizontal)

                VStack(spacing: 16) {
                    HStack {
                        Text("FORM QUALITY")
                            .font(.caption).bold()
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text("\(session.score)%")
                            .font(.caption).bold()
                            .foregroundStyle(session.rating.color)
                    }

                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color(.systemGray4))
                                .frame(height: 10)
                            RoundedRectangle(cornerRadius: 6)
                                .fill(session.rating.color)
                                .frame(width: geometry.size.width * scoreProgress, height: 10)
                        }
                    }
                    .frame(height: 10)

                    HStack {
                        Text("Poor")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text("Excellent")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(16)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .padding(.horizontal)

                if !session.mistakes.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("FORM TIMELINE")
                            .font(.caption).bold()
                            .foregroundStyle(.secondary)

                        ForEach(session.mistakes.prefix(5)) { mistake in
                            HStack {
                                Text(mistake.timestamp.formatted())
                                    .font(.caption)
                                    .monospacedDigit()
                                    .foregroundStyle(.secondary)
                                Text(mistake.label)
                                    .font(.subheadline)
                                Spacer()
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .padding(.horizontal)
                }

                Button {
                    if let onDone {
                        onDone()
                    } else {
                        dismiss()
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark")
                        Text("Done")
                    }
                }
                .primaryButtonStyle(color: .green)
                .padding(.horizontal)
                .padding(.top, 16)
                .padding(.bottom, 40)
            }
        }
        .background(Color.black)
        .navigationTitle("Session Detail")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        SessionDetailView(session: PlankSession.samples.first!)
    }
    .preferredColorScheme(.dark)
}
