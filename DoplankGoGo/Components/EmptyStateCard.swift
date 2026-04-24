import SwiftUI

struct EmptyStateCard: View {
    let iconName: String
    let title: String
    let message: String
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: iconName)
                .font(.system(size: 40))
                .foregroundStyle(.secondary)
                .padding(.bottom, 4)
            
            Text(title)
                .font(.headline)
            
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .padding(.horizontal, 24)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

#Preview {
    EmptyStateCard(
        iconName: "figure.strengthtraining.functional",
        title: "No sessions recorded yet",
        message: "Start from camera, then tap stop to save a real result."
    )
    .padding()
    .preferredColorScheme(.dark)
}
