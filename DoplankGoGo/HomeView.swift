import SwiftUI

struct HomeView: View {
	// 1 = baru install, 2 = belum plank hari ini, 3 = sudah plank hari ini
	@State var homeState: Int

	init(homeState: Int = 1) {
		_homeState = State(initialValue: homeState)
	}

	var body: some View {
		NavigationStack {
			ZStack(alignment: .bottom) {
				// Main Content
				ScrollView {
					VStack(spacing: 32) {

						// SECTION 1: Header (Tap to toggle state!)
						VStack(spacing: 4) {
							Text("Today")
								.font(.title3).bold()
							Text("25 April 2026")
								.font(.footnote)
								.foregroundStyle(.secondary)
						}
						.padding(.top, 20)
						.contentShape(Rectangle())  // Biar seluruh area bisa di-tap
						.onTapGesture {
							withAnimation(
								.spring(response: 0.4, dampingFraction: 0.8)
							) {
								if homeState == 3 {
									homeState = 1
								} else {
									homeState += 1
								}
							}
						}

						// SECTION 2: Score / Welcome / Ready
						if homeState == 1 {
							VStack(spacing: 8) {
								Text("👋")
									.font(.system(size: 80))
								Text("Welcome!")
									.font(.headline).bold()
							}
						} else if homeState == 2 {
							VStack(spacing: 8) {
								Text("💪")
									.font(.system(size: 80))
								Text("Ready?")
									.font(.headline).bold()
							}
						} else {
							VStack(spacing: 8) {
								// Alasan Custom: .largeTitle (~34pt) tidak cukup besar. Desain butuh ~68pt
								Text("93")
									.font(.system(size: 80, weight: .black))
									.foregroundStyle(.green)
								Text("Score")
									.font(.headline).bold()
							}
						}

						// SECTION 3: Deskripsi / Ajakan
						if homeState == 1 {
							Text(
								"Start your first plank session\nand track your progress here."
							)
							.font(.subheadline)
							.foregroundStyle(.secondary)
							.multilineTextAlignment(.center)
							.padding(.horizontal, 40)
						} else if homeState == 2 {
							Text("You haven't planked today.\nLet's go! 🔥")
								.font(.subheadline)
								.foregroundStyle(.secondary)
								.multilineTextAlignment(.center)
								.padding(.horizontal, 40)
						} else {
							Text("43s of solid plank from\n59s total time")
								.font(.subheadline)
								.foregroundStyle(.secondary)
								.multilineTextAlignment(.center)
								.padding(.horizontal, 40)
						}

						// SECTION 4: Weekly Chart Card
						VStack(spacing: 24) {
							HStack {
								VStack(alignment: .leading, spacing: 2) {
									Text("This Week")
										.font(.headline).bold()
										.foregroundStyle(.white)
									Text("19-25 Apr 2026")
										.font(.caption)
										.foregroundStyle(.white)
								}
								Spacer()
								VStack(alignment: .trailing, spacing: 2) {
									Text(homeState == 1 ? "--:--" : "03:21")
										.font(.headline).bold()
										.foregroundStyle(.white)
									Text("Longest")
										.font(.caption)
										.foregroundStyle(.white)
								}
							}

							// Bar Chart (7 Bars - Abu = background, Orange = value)
							HStack(alignment: .bottom, spacing: 12) {
								// Sun
								VStack(spacing: 10) {
									ZStack(alignment: .bottom) {
										RoundedRectangle(cornerRadius: 20).fill(
											Color.white.opacity(0.3)
										).frame(width: 34, height: 100)
										if homeState != 1 {
											RoundedRectangle(cornerRadius: 20)
												.fill(.white).frame(
													width: 34,
													height: 30
												)
										}
									}
									Text("Sun").font(.caption2)
										.foregroundStyle(.white)
								}
								// Mon
								VStack(spacing: 10) {
									ZStack(alignment: .bottom) {
										RoundedRectangle(cornerRadius: 20).fill(
											Color.white.opacity(0.3)
										).frame(width: 34, height: 100)
										if homeState != 1 {
											RoundedRectangle(cornerRadius: 20)
												.fill(.white).frame(
													width: 34,
													height: 65
												)
										}
									}
									Text("Mon").font(.caption2)
										.foregroundStyle(.white)
								}
								// Tue
								VStack(spacing: 10) {
									ZStack(alignment: .bottom) {
										RoundedRectangle(cornerRadius: 20).fill(
											Color.white.opacity(0.3)
										).frame(width: 34, height: 100)
										if homeState != 1 {
											RoundedRectangle(cornerRadius: 20)
												.fill(.white).frame(
													width: 34,
													height: 50
												)
										}
									}
									Text("Tue").font(.caption2)
										.foregroundStyle(.white)
								}
								// Wed
								VStack(spacing: 10) {
									ZStack(alignment: .bottom) {
										RoundedRectangle(cornerRadius: 20).fill(
											Color.white.opacity(0.3)
										).frame(width: 34, height: 100)
										if homeState != 1 {
											RoundedRectangle(cornerRadius: 20)
												.fill(.white).frame(
													width: 34,
													height: 80
												)
										}
									}
									Text("Wed").font(.caption2)
										.foregroundStyle(.white)
								}
								// Thu
								VStack(spacing: 10) {
									ZStack(alignment: .bottom) {
										RoundedRectangle(cornerRadius: 20).fill(
											Color.white.opacity(0.3)
										).frame(width: 34, height: 100)
										if homeState != 1 {
											RoundedRectangle(cornerRadius: 20)
												.fill(.white).frame(
													width: 34,
													height: 55
												)
										}
									}
									Text("Thu").font(.caption2)
										.foregroundStyle(.white)
								}
								// Fri (belum ada data)
								VStack(spacing: 10) {
									ZStack(alignment: .bottom) {
										RoundedRectangle(cornerRadius: 20).fill(
											Color.white.opacity(0.3)
										).frame(width: 34, height: 100)
									}
									Text("Fri").font(.caption2)
										.foregroundStyle(.white)
								}
								// Sat (belum ada data)
								VStack(spacing: 10) {
									ZStack(alignment: .bottom) {
										RoundedRectangle(cornerRadius: 20).fill(
											Color.white.opacity(0.3)
										).frame(width: 34, height: 100)
									}
									Text("Sat").font(.caption2)
										.foregroundStyle(.white)
								}
							}
						}
						.padding(20)
						.background(.orange)
						.clipShape(RoundedRectangle(cornerRadius: 24))
						.padding(.horizontal)

						// SECTION 5: Stats Grid (2x2) - Inline Hardcoded
						LazyVGrid(
							columns: [
								GridItem(.flexible()), GridItem(.flexible()),
							],
							spacing: 16
						) {
							// Card 1: Day Streak
							VStack(alignment: .leading, spacing: 12) {
								HStack(spacing: 6) {
									Image(systemName: "flame.fill")
									Text("Day Streak")
								}
								.font(.caption).bold()
								.foregroundStyle(.orange)

								Text(homeState == 1 ? "-" : "32")
									.font(.largeTitle).bold()
									.foregroundStyle(
										homeState == 1 ? .secondary : .primary
									)
								
								Text(homeState == 1 ? "Start today to\nbuild your streak." : "You're on fire! Keep the momentum going.")
									.font(.caption)
									.foregroundStyle(.secondary)
									.fixedSize(horizontal: false, vertical: true)
							}
							.frame(maxWidth: .infinity, alignment: .leading)
							.padding(16)
							.background(Color(.systemGray6))
							.clipShape(RoundedRectangle(cornerRadius: 20))

							// Card 2: Best Time
							VStack(alignment: .leading, spacing: 12) {
								HStack(spacing: 6) {
									Image(systemName: "medal")
									Text("Best Time")
								}
								.font(.caption).bold()
								.foregroundStyle(.green)
								
								Text(homeState == 1 ? "-" : "3:12")
									.font(.largeTitle).bold()
									.foregroundStyle(
										homeState == 1 ? .secondary : .primary
									)
								
								Text(homeState == 1 ? "Push yourself to\nset a record." : "Your all-time record.\nReady to break it?")
									.font(.caption)
									.foregroundStyle(.secondary)
									.fixedSize(horizontal: false, vertical: true)
							}
							.frame(maxWidth: .infinity, alignment: .leading)
							.padding(16)
							.background(Color(.systemGray6))
							.clipShape(RoundedRectangle(cornerRadius: 20))
						}
						.padding(.horizontal)

						// SECTION 6: Recent Activity - Inline Hardcoded
						if homeState == 1 {
							VStack(spacing: 12) {
								HStack {
									Text("Recent Activity")
										.font(.title3).bold()
									Spacer()
								}

								VStack(spacing: 16) {
									Image(systemName: "figure.run")
										.font(.system(size: 40))
										.foregroundStyle(.secondary)

									Text(
										"No activity yet.\nComplete your first session\nto see it here."
									)
									.font(.subheadline)
									.foregroundStyle(.secondary)
									.multilineTextAlignment(.center)
								}
								.frame(maxWidth: .infinity)
								.padding(.vertical, 40)
							}
							.padding(.horizontal)
							.padding(.bottom, 120)
						} else {
							VStack(spacing: 12) {
								HStack {
									Text("Recent Activity")
										.font(.title3).bold()
									Spacer()
									NavigationLink(destination: HistoryView()) {
										Image(systemName: "clock.arrow.circlepath")
											.font(.footnote)
										Text("History")
									}
									.font(.subheadline).bold()
									.foregroundStyle(.orange)
								}

								// Row 1: Today
								HStack(spacing: 16) {
									Text("90s")
										.font(.body.bold())
										.frame(width: 44, height: 44)
										.background(Color(.systemGray5))
										.clipShape(Circle())

									VStack(alignment: .leading, spacing: 6) {
										Text("Today")
											.font(.subheadline).bold()
										Text("03:00PM")
											.font(.caption)
											.foregroundStyle(.secondary)
										ZStack(alignment: .leading) {
											Capsule().fill(Color(.systemGray5))
												.frame(height: 4)
											Capsule().fill(.green).frame(
												width: 90,
												height: 4
											)  // 75% width
										}
									}
									Spacer()
									VStack(alignment: .trailing, spacing: 6) {
										HStack(spacing: 4) {
											Text("1 Correction").font(.caption2)
												.foregroundStyle(.secondary)
											Image(systemName: "chevron.right")
												.font(.caption2)
												.foregroundStyle(.secondary)
										}
										Text("98").font(.caption).bold()
											.foregroundStyle(.green)
									}
								}
								.padding(16).background(Color(.systemGray6))
								.clipShape(RoundedRectangle(cornerRadius: 20))

								// Row 2: Yesterday
								HStack(spacing: 16) {
									Text("90s")
										.font(.body)
										.fontWeight(.bold)
										.frame(width: 44, height: 44)
										.background(Color(.systemGray5))
										.clipShape(Circle())

									VStack(alignment: .leading, spacing: 6) {
										Text("Yesterday")
											.font(.subheadline).bold()
										Text("03:00PM")
											.font(.caption)
											.foregroundStyle(.secondary)
										ZStack(alignment: .leading) {
											Capsule().fill(Color(.systemGray5))
												.frame(height: 4)
											Capsule().fill(.green).frame(
												width: 102,
												height: 4
											)  // 85% width
										}
									}
									Spacer()
									VStack(alignment: .trailing, spacing: 6) {
										HStack(spacing: 4) {
											Text("1 Correction").font(.caption2)
												.foregroundStyle(.secondary)
											Image(systemName: "chevron.right")
												.font(.caption2)
												.foregroundStyle(.secondary)
										}
										Text("98").font(.caption).bold()
											.foregroundStyle(.green)
									}
								}
								.padding(16).background(Color(.systemGray6))
								.clipShape(RoundedRectangle(cornerRadius: 20))

								// Row 3: Mon, 18 April 2026
								HStack(spacing: 16) {
									Text("90s")
										.font(.body.bold())
										.frame(width: 44, height: 44)
										.background(Color(.systemGray5))
										.clipShape(Circle())

									VStack(alignment: .leading, spacing: 6) {
										Text("Mon, 18 April 2026")
											.font(.subheadline).bold()
										Text("03:00PM")
											.font(.caption)
											.foregroundStyle(.secondary)
										ZStack(alignment: .leading) {
											Capsule().fill(Color(.systemGray5))
												.frame(height: 4)
											Capsule().fill(.green).frame(
												width: 102,
												height: 4
											)  // 85% width
										}
									}
									Spacer()
									VStack(alignment: .trailing, spacing: 6) {
										HStack(spacing: 4) {
											Text("1 Correction").font(.caption2)
												.foregroundStyle(.secondary)
											Image(systemName: "chevron.right")
												.font(.caption2)
												.foregroundStyle(.secondary)
										}
										Text("98").font(.caption).bold()
											.foregroundStyle(.green)
									}
								}
								.padding(16).background(Color(.systemGray6))
								.clipShape(RoundedRectangle(cornerRadius: 20))
							}
							.padding(.horizontal)
							.padding(.bottom, 120)
						}
					}
				}

				// Gradien penutup bawah (Cara agresif: VStack + Spacer + IgnoresSafeArea)
				VStack {
					Spacer()
					LinearGradient(
						colors: [.black.opacity(0), .black],
						startPoint: .top,
						endPoint: .bottom
					)
					.frame(height: 180)
				}
				.ignoresSafeArea()

				// SECTION 7: Start Session Button
				VStack {
					Spacer()
					NavigationLink(destination: CameraView()) {
						HStack(spacing: 8) {
							Image(
								systemName: "figure.strengthtraining.functional"
							)
							Text("Start Session").font(.headline).bold()
						}
						.frame(maxWidth: .infinity)
						.padding(.vertical, 18)
						.background(.orange)
						.foregroundStyle(.white)
						.clipShape(RoundedRectangle(cornerRadius: 20))
					}
					.padding(.horizontal)
					.padding(.bottom, 10)
				}
			}
			.background(Color.black)
		}
	}
}

#Preview("1: First Install") {
	HomeView(homeState: 1)
		.preferredColorScheme(.dark)
}

#Preview("2: No Session Today") {
	HomeView(homeState: 2)
		.preferredColorScheme(.dark)
}

#Preview("3: Has Data") {
	HomeView(homeState: 3)
		.preferredColorScheme(.dark)
}
