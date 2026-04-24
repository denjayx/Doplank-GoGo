import SwiftUI

struct SessionListItem: View {
    let session: PlankSession
    
    var correctionLabel: String {
        session.mistakeCount == 1 ? "1 correction" : "\(session.mistakeCount) corrections"
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "clock.fill")
                .foregroundStyle(.secondary)
                .font(.title3)
                .frame(width: 44, height: 44)
                .background(Color(.systemGray5))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(session.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.subheadline).bold()
                HStack(spacing: 6) {
                    Circle()
                        .fill(session.rating.color)
                        .frame(width: 8, height: 8)
                    Text(session.date.formatted(date: .omitted, time: .shortened))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(session.duration.formatted())
                    .font(.subheadline).bold()
                Text(correctionLabel)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Image(systemName: "chevron.right")
                .font(.caption2).bold()
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

#Preview {
    VStack {
        if let session = PlankSession.samples.first {
            SessionListItem(session: session)
        }
    }
    .padding()
    .preferredColorScheme(.dark)
}
