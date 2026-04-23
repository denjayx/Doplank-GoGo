import SwiftUI

struct HistoryView: View {
	var body: some View {
		ScrollView {
			VStack(spacing: 32) {

				// Subtitle di bawah large title
				HStack {
					Text("All 23 sessions")
						.font(.subheadline)
						.foregroundStyle(.secondary)
					Spacer()
				}
				.padding(.horizontal)
				.padding(.top, 4)

				// SECTION: Stats Summary Cards
				HStack(spacing: 16) {
					// Card 1: Total Time
					VStack(alignment: .leading, spacing: 8) {
						Image(systemName: "clock.fill")
							.foregroundStyle(.orange)
							.font(.title3)
						Text("48:23")
							.font(.title2).bold()
						Text("Total Time")
							.font(.caption)
							.foregroundStyle(.secondary)
					}
					.frame(maxWidth: .infinity, alignment: .leading)
					.padding(16)
					.background(Color(.systemGray6))
					.clipShape(RoundedRectangle(cornerRadius: 20))

					// Card 2: Avg Score
					VStack(alignment: .leading, spacing: 8) {
						Image(systemName: "chart.line.uptrend.xyaxis")
							.foregroundStyle(.green)
							.font(.title3)
						Text("90")
							.font(.title2).bold()
						Text("Avg Score")
							.font(.caption)
							.foregroundStyle(.secondary)
					}
					.frame(maxWidth: .infinity, alignment: .leading)
					.padding(16)
					.background(Color(.systemGray6))
					.clipShape(RoundedRectangle(cornerRadius: 20))
				}
				.padding(.horizontal)

				// LIST: Session List
				// LIST: Session List
				VStack(spacing: 32) {
					// --- THIS WEEK ---
					VStack(alignment: .leading, spacing: 16) {
						Text("THIS WEEK")
							.font(.caption).bold()
							.foregroundStyle(.secondary)
							.padding(.horizontal, 24)

						VStack(spacing: 1) {
							// Row: Mon, Apr 21
							NavigationLink(destination: SessionDetailView()) {
								HStack(spacing: 12) {
									Image(systemName: "clock.fill")
										.foregroundStyle(.secondary)
										.font(.title3)
										.frame(width: 44, height: 44)
										.background(Color(.systemGray5))
										.clipShape(Circle())
									VStack(alignment: .leading, spacing: 4) {
										Text("Mon, Apr 21")
											.font(.subheadline).bold()
										HStack(spacing: 6) {
											Circle().fill(.green).frame(
												width: 8,
												height: 8
											)
											Text("07:14 AM").font(.caption)
												.foregroundStyle(.secondary)
										}
									}
									Spacer()
									VStack(alignment: .trailing, spacing: 4) {
										Text("2:48").font(.subheadline).bold()
										Text("1 correction").font(.caption)
											.foregroundStyle(.secondary)
									}
									Image(systemName: "chevron.right")
										.font(.caption2).bold()
										.foregroundStyle(.secondary)
								}
								.padding(16)
								.background(Color(.systemGray6))
							}

							// Row: Sun, Apr 20
							NavigationLink(destination: SessionDetailView()) {
								HStack(spacing: 12) {
									Image(systemName: "clock.fill")
										.foregroundStyle(.secondary)
										.font(.title3)
										.frame(width: 44, height: 44)
										.background(Color(.systemGray5))
										.clipShape(Circle())
									VStack(alignment: .leading, spacing: 4) {
										Text("Sun, Apr 20")
											.font(.subheadline).bold()
										HStack(spacing: 6) {
											Circle().fill(.green).frame(
												width: 8,
												height: 8
											)
											Text("06:52 AM").font(.caption)
												.foregroundStyle(.secondary)
										}
									}
									Spacer()
									VStack(alignment: .trailing, spacing: 4) {
										Text("3:12").font(.subheadline).bold()
										Text("3 corrections").font(.caption)
											.foregroundStyle(.secondary)
									}
									Image(systemName: "chevron.right")
										.font(.caption2).bold()
										.foregroundStyle(.secondary)
								}
								.padding(16)
								.background(Color(.systemGray6))
							}
						}
						.clipShape(RoundedRectangle(cornerRadius: 20))
						.padding(.horizontal)
					}

					// --- LAST WEEK ---
					VStack(alignment: .leading, spacing: 16) {
						Text("LAST WEEK")
							.font(.caption).bold()
							.foregroundStyle(.secondary)
							.padding(.horizontal, 24)

						VStack(spacing: 1) {
							// Row: Fri, Apr 18
							NavigationLink(destination: SessionDetailView()) {
								HStack(spacing: 12) {
									Image(systemName: "clock.fill")
										.foregroundStyle(.secondary)
										.font(.title3)
										.frame(width: 44, height: 44)
										.background(Color(.systemGray5))
										.clipShape(Circle())
									VStack(alignment: .leading, spacing: 4) {
										Text("Fri, Apr 18")
											.font(.subheadline).bold()
										HStack(spacing: 6) {
											Circle().fill(.blue).frame(
												width: 8,
												height: 8
											)
											Text("07:30 AM").font(.caption)
												.foregroundStyle(.secondary)
										}
									}
									Spacer()
									VStack(alignment: .trailing, spacing: 4) {
										Text("2:30").font(.subheadline).bold()
										Text("5 corrections").font(.caption)
											.foregroundStyle(.secondary)
									}
									Image(systemName: "chevron.right")
										.font(.caption2).bold()
										.foregroundStyle(.secondary)
								}
								.padding(16)
								.background(Color(.systemGray6))
							}

							// Row: Wed, Apr 16
							NavigationLink(destination: SessionDetailView()) {
								HStack(spacing: 12) {
									Image(systemName: "clock.fill")
										.foregroundStyle(.secondary)
										.font(.title3)
										.frame(width: 44, height: 44)
										.background(Color(.systemGray5))
										.clipShape(Circle())
									VStack(alignment: .leading, spacing: 4) {
										Text("Wed, Apr 16")
											.font(.subheadline).bold()
										HStack(spacing: 6) {
											Circle().fill(.blue).frame(
												width: 8,
												height: 8
											)
											Text("08:00 AM").font(.caption)
												.foregroundStyle(.secondary)
										}
									}
									Spacer()
									VStack(alignment: .trailing, spacing: 4) {
										Text("2:05").font(.subheadline).bold()
										Text("6 corrections").font(.caption)
											.foregroundStyle(.secondary)
									}
									Image(systemName: "chevron.right")
										.font(.caption2).bold()
										.foregroundStyle(.secondary)
								}
								.padding(16)
								.background(Color(.systemGray6))
							}

							// Row: Mon, Apr 14
							NavigationLink(destination: SessionDetailView()) {
								HStack(spacing: 12) {
									Image(systemName: "clock.fill")
										.foregroundStyle(.secondary)
										.font(.title3)
										.frame(width: 44, height: 44)
										.background(Color(.systemGray5))
										.clipShape(Circle())
									VStack(alignment: .leading, spacing: 4) {
										Text("Mon, Apr 14")
											.font(.subheadline).bold()
										HStack(spacing: 6) {
											Circle().fill(.orange).frame(
												width: 8,
												height: 8
											)
											Text("07:22 AM").font(.caption)
												.foregroundStyle(.secondary)
										}
									}
									Spacer()
									VStack(alignment: .trailing, spacing: 4) {
										Text("1:55").font(.subheadline).bold()
										Text("8 corrections").font(.caption)
											.foregroundStyle(.secondary)
									}
									Image(systemName: "chevron.right")
										.font(.caption2).bold()
										.foregroundStyle(.secondary)
								}
								.padding(16)
								.background(Color(.systemGray6))
							}
						}
						.clipShape(RoundedRectangle(cornerRadius: 20))
						.padding(.horizontal)
					}

					// --- APR 7 – APR 13 ---
					VStack(alignment: .leading, spacing: 16) {
						Text("APR 7 – APR 13")
							.font(.caption).bold()
							.foregroundStyle(.secondary)
							.padding(.horizontal, 24)

						VStack(spacing: 1) {
							// Row: Sat, Apr 12
							NavigationLink(destination: SessionDetailView()) {
								HStack(spacing: 12) {
									Image(systemName: "clock.fill")
										.foregroundStyle(.secondary)
										.font(.title3)
										.frame(width: 44, height: 44)
										.background(Color(.systemGray5))
										.clipShape(Circle())
									VStack(alignment: .leading, spacing: 4) {
										Text("Sat, Apr 12")
											.font(.subheadline).bold()
										HStack(spacing: 6) {
											Circle().fill(.green).frame(
												width: 8,
												height: 8
											)
											Text("09:00 AM").font(.caption)
												.foregroundStyle(.secondary)
										}
									}
									Spacer()
									VStack(alignment: .trailing, spacing: 4) {
										Text("3:00").font(.subheadline).bold()
										Text("2 corrections").font(.caption)
											.foregroundStyle(.secondary)
									}
									Image(systemName: "chevron.right")
										.font(.caption2).bold()
										.foregroundStyle(.secondary)
								}
								.padding(16)
								.background(Color(.systemGray6))
							}
						}
						.clipShape(RoundedRectangle(cornerRadius: 20))
						.padding(.horizontal)
					}
				}
				.buttonStyle(.plain)
			}
			.padding(.bottom, 40)
		}
		.navigationTitle("History")
		.navigationBarTitleDisplayMode(.large)
		.background(Color.black)
		.toolbar {
			ToolbarItem(placement: .navigationBarTrailing) {
				Button {
					// Action: Start new session
				} label: {
					HStack(spacing: 6) {
						Image(systemName: "bolt.fill")
						Text("New Session")
					}
					.font(.subheadline).bold()
				}
				.buttonStyle(.bordered)
				.tint(.green)
			}
		}
		.preferredColorScheme(.dark)
	}
}
#Preview {
	HistoryView()
}
