import SwiftUI

struct SessionDetailView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                
                // SECTION 1: Header
                VStack(spacing: 12) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(.yellow)
                        .frame(width: 80, height: 80)
                        .background(.yellow.opacity(0.2))
                        .clipShape(Circle())
                    
                    Text("Session Complete!")
                        .font(.title).bold()
                    
                    Text("Outstanding endurance!")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 40)
                
                // SECTION 2: Duration Card
                VStack(spacing: 20) {
                    Text("EFFECTIVE PLANK DURATION")
                        .font(.caption).bold()
                        .foregroundStyle(.secondary)
                        .tracking(1)
                    
                    HStack(spacing: 4) {
                        // Alasan Custom: .largeTitle (~34pt) tidak cukup besar. Desain butuh ~60pt untuk timer display.
                        Text("02")
                            .font(.system(size: 60, weight: .bold, design: .rounded))
                        Text(":")
                            .font(.system(size: 60, weight: .bold, design: .rounded))
                            .foregroundStyle(.secondary)
                        Text("48")
                            .font(.system(size: 60, weight: .bold, design: .rounded))
                    }
                    
                    HStack(spacing: 6) {
                        Image(systemName: "trophy.fill")
                            .font(.caption)
                        Text("New Personal Best!")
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
                
                // SECTION 3: Stats Grid
                HStack(spacing: 16) {
                    // Card 1: Corrections
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 6) {
                            Image(systemName: "exclamationmark.shield.fill")
                            Text("CORRECTIONS")
                        }
                        .font(.caption).bold()
                        .foregroundStyle(.orange)
                        
                        Text("1")
                            .font(.title).bold()
                        Text("Form adjustments")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 20))

                    // Card 2: Form Score
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 6) {
                            Image(systemName: "star.fill")
                            Text("FORM SCORE")
                        }
                        .font(.caption).bold()
                        .foregroundStyle(.yellow)
                        
                        Text("98")
                            .font(.title).bold()
                        Text("Out of 100")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                }
                .padding(.horizontal)
                
                // SECTION 4: Form Quality Bar
                VStack(spacing: 16) {
                    HStack {
                        Text("FORM QUALITY")
                            .font(.caption).bold()
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text("98%")
                            .font(.caption).bold()
                            .foregroundStyle(.green)
                    }
                    
                    // Alasan Custom: ProgressView native tidak mendukung styling yang cukup (warna, tinggi, radius).
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color(.systemGray4))
                                .frame(height: 10)
                            RoundedRectangle(cornerRadius: 6)
                                .fill(.green)
                                .frame(width: geometry.size.width * 0.98, height: 10)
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
                
                // SECTION 5: Bottom Buttons
                HStack(spacing: 16) {
                    // Done button — kembali ke halaman sebelumnya
                    Button {
                        dismiss()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark")
                            Text("Done").font(.headline).bold()
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Color(.systemGray5))
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                    }
                    
                    // Repeat button — CTA utama
                    Button { } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "arrow.counterclockwise")
                            Text("Repeat").font(.headline).bold()
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(.green)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                    }
                }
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
        SessionDetailView()
    }
    .preferredColorScheme(.dark)
}
