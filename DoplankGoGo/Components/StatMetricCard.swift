import SwiftUI

struct StatMetricCard: View {
    let title: String
    let iconName: String
    let value: String
    let subtitle: String?
    let tintColor: Color
    var valueColor: Color = .primary

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 6) {
                Image(systemName: iconName)
                Text(title)
            }
            .font(.caption).bold()
            .foregroundStyle(tintColor)

            Text(value)
                .font(.largeTitle).bold()
                .foregroundStyle(valueColor)
            
            if let subtitle {
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

#Preview {
    HStack {
        StatMetricCard(
            title: "Day Streak",
            iconName: "flame.fill",
            value: "32",
            subtitle: "You're on fire! Keep the momentum going.",
            tintColor: .orange
        )
        
        StatMetricCard(
            title: "Best Time",
            iconName: "medal.fill",
            value: "-",
            subtitle: "Push yourself to\nset a record.",
            tintColor: .green,
            valueColor: .secondary
        )
    }
    .padding()
    .preferredColorScheme(.dark)
}
