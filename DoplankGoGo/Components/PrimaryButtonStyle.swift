import SwiftUI

struct PrimaryButtonStyle: ButtonStyle {
    var color: Color = .orange
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline).bold()
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(color)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.easeOut(duration: 0.2), value: configuration.isPressed)
    }
}

// Helper Extension to apply the style easier
extension View {
    func primaryButtonStyle(color: Color = .orange) -> some View {
        self.buttonStyle(PrimaryButtonStyle(color: color))
    }
}

#Preview {
    VStack(spacing: 20) {
        Button {
            // action
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "figure.strengthtraining.functional")
                Text("Start Session")
            }
        }
        .primaryButtonStyle(color: .orange)
        
        Button {
            // action
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "checkmark")
                Text("Done")
            }
        }
        .primaryButtonStyle(color: .green)
    }
    .padding()
    .preferredColorScheme(.dark)
}
