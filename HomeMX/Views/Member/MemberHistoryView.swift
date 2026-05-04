import SwiftUI

struct MemberHistoryView: View {
    @State private var selectedSegment = 0 // 0 = Visits, 1 = Documents

    // Demo visit timeline
    private let visits: [(date: String, type: String, score: Int, trend: String)] = [
        ("January 18, 2026", "Quarterly", 81, "up"),
        ("October 5, 2025", "Quarterly", 78, "up"),
        ("July 12, 2025", "Service Request", 75, "flat"),
        ("April 8, 2025", "Quarterly", 74, "down"),
    ]

    // Demo baseline
    private let baselineScore = 61
    private let baselineDate = "February 2, 2025"

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Segment control
                Picker("", selection: $selectedSegment) {
                    Text("Visits").tag(0)
                    Text("Documents").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)

                if selectedSegment == 0 {
                    visitTimeline
                } else {
                    documentsView
                }
            }
            .background(Color.hmBackground)
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - Visit Timeline

    private var visitTimeline: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(Array(visits.enumerated()), id: \.offset) { _, visit in
                    NavigationLink {
                        ReportCardDetailView(visitDate: visit.date, score: visit.score)
                    } label: {
                        HMCard {
                            HStack(spacing: 14) {
                                // Score mini
                                ZStack {
                                    Circle()
                                        .stroke(Color.scoreColor(for: visit.score).opacity(0.2), lineWidth: 3)
                                    Circle()
                                        .trim(from: 0, to: CGFloat(visit.score) / 100)
                                        .stroke(Color.scoreColor(for: visit.score), style: StrokeStyle(lineWidth: 3, lineCap: .round))
                                        .rotationEffect(.degrees(-90))
                                    Text("\(visit.score)")
                                        .font(.hmScore(16))
                                        .foregroundStyle(Color.scoreColor(for: visit.score))
                                }
                                .frame(width: 44, height: 44)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(visit.date)
                                        .font(.hmBody(15))
                                        .fontWeight(.medium)
                                        .foregroundStyle(Color.hmNavy)

                                    Text(visit.type)
                                        .font(.hmCaption(13))
                                        .foregroundStyle(Color.hmSecondaryText)
                                }

                                Spacer()

                                // Trend indicator
                                Image(systemName: trendIcon(visit.trend))
                                    .font(.system(size: 14))
                                    .foregroundStyle(trendColor(visit.trend))

                                Image(systemName: "chevron.right")
                                    .font(.system(size: 12))
                                    .foregroundStyle(Color.hmSecondaryText)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }

                // Baseline score (pinned at bottom)
                HMCard {
                    VStack(spacing: 12) {
                        Text("Before HOME Mx \u{2014} Your Initial Assessment")
                            .font(.hmCaption(13))
                            .foregroundStyle(Color.hmSecondaryText)
                            .italic()

                        HStack(spacing: 14) {
                            ZStack {
                                Circle()
                                    .stroke(Color.scoreColor(for: baselineScore).opacity(0.2), lineWidth: 3)
                                Circle()
                                    .trim(from: 0, to: CGFloat(baselineScore) / 100)
                                    .stroke(Color.scoreColor(for: baselineScore), style: StrokeStyle(lineWidth: 3, lineCap: .round))
                                    .rotationEffect(.degrees(-90))
                                Text("\(baselineScore)")
                                    .font(.hmScore(16))
                                    .foregroundStyle(Color.scoreColor(for: baselineScore))
                            }
                            .frame(width: 44, height: 44)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(baselineDate)
                                    .font(.hmBody(15))
                                    .fontWeight(.medium)
                                    .foregroundStyle(Color.hmNavy)

                                Text("Guest Assessment")
                                    .font(.hmCaption(13))
                                    .foregroundStyle(Color.hmSecondaryText)
                            }

                            Spacer()
                        }
                    }
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.hmNavy.opacity(0.1), lineWidth: 1)
                )
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 100)
        }
    }

    // MARK: - Documents

    private var documentsView: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(DocumentCategory.allCases, id: \.self) { category in
                    NavigationLink {
                        DocumentCategoryDetailView(category: category)
                    } label: {
                        HMCard {
                            HStack(spacing: 14) {
                                Image(systemName: categoryIcon(category))
                                    .font(.system(size: 20))
                                    .foregroundStyle(Color.hmNavy)
                                    .frame(width: 40, height: 40)
                                    .background(Color.hmNavy.opacity(0.08))
                                    .clipShape(RoundedRectangle(cornerRadius: 10))

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(category.displayName)
                                        .font(.hmBody(16))
                                        .fontWeight(.medium)
                                        .foregroundStyle(Color.hmNavy)

                                    Text(categorySubtitle(category))
                                        .font(.hmCaption(13))
                                        .foregroundStyle(Color.hmSecondaryText)
                                }

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .font(.system(size: 12))
                                    .foregroundStyle(Color.hmSecondaryText)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 100)
        }
    }

    private func trendIcon(_ trend: String) -> String {
        switch trend {
        case "up": return "arrow.up.right"
        case "down": return "arrow.down.right"
        default: return "arrow.right"
        }
    }

    private func trendColor(_ trend: String) -> Color {
        switch trend {
        case "up": return .hmScoreGreen
        case "down": return .hmScoreRed
        default: return .hmSecondaryText
        }
    }

    private func categoryIcon(_ cat: DocumentCategory) -> String {
        switch cat {
        case .warranty: return "shield.checkered"
        case .manual: return "book.fill"
        case .permit: return "doc.text.fill"
        case .report: return "chart.bar.doc.horizontal.fill"
        case .other: return "folder.fill"
        }
    }

    private func categorySubtitle(_ cat: DocumentCategory) -> String {
        switch cat {
        case .warranty: return "Warranty Documents"
        case .manual: return "Appliance Manuals"
        case .permit: return "Permits"
        case .report: return "Reports"
        case .other: return "Other Documents"
        }
    }
}

// MARK: - Document Category Detail

struct DocumentCategoryDetailView: View {
    let category: DocumentCategory

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            HMCard {
                VStack(spacing: 12) {
                    Image(systemName: "doc.text")
                        .font(.system(size: 32))
                        .foregroundStyle(Color.hmSecondaryText.opacity(0.5))

                    Text("No documents uploaded yet.")
                        .font(.hmBody(16))
                        .foregroundStyle(Color.hmNavy)

                    Text("Your HOME Mx team will add documents after your first visit.")
                        .font(.hmBody(14))
                        .foregroundStyle(Color.hmSecondaryText)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            }
            .padding(.horizontal, 20)
            Spacer()
        }
        .background(Color.hmBackground)
        .navigationTitle("Documents for \(category.displayName)")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Report Card Detail

struct ReportCardDetailView: View {
    let visitDate: String
    let score: Int
    @State private var showPdfAlert = false

    // Demo system scores
    private let systems: [(system: String, score: Int, status: String, note: String)] = [
        ("HVAC", 92, "Good", "Filters replaced, system running efficiently"),
        ("Plumbing", 78, "Monitor", "Slow drain in master bath noted, recommended follow-up"),
        ("Electrical", 95, "Good", "All outlets tested, GFCI functioning"),
        ("Roof", 65, "Attention Needed", "Minor granule loss on south-facing shingles"),
        ("Exterior", 88, "Good", "Paint touch-up recommended on west fascia"),
        ("Interior", 90, "Good", "All systems nominal"),
        ("Appliances", 85, "Good", "Dishwasher seal starting to show wear"),
        ("Security", 92, "Good", "All locks and sensors functional"),
        ("Foundation", 80, "Monitor", "Hairline crack in garage slab, monitoring"),
        ("Landscaping", 88, "Good", "Drainage grade adequate, sprinklers operational"),
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header
                VStack(spacing: 8) {
                    Text(visitDate)
                        .font(.hmCaption(14))
                        .foregroundStyle(Color.hmSecondaryText)

                    ScoreGauge(score: score, size: 140)

                    Text("Crew: Robert, Alex")
                        .font(.hmBody(14))
                        .foregroundStyle(Color.hmSecondaryText)
                }
                .padding(.top, 16)

                // System-by-system breakdown
                ForEach(systems, id: \.system) { sys in
                    HMCard {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: HomeSystem(rawValue: sys.system.lowercased())?.icon ?? "wrench.fill")
                                    .foregroundStyle(Color.hmNavy)

                                Text(sys.system)
                                    .font(.hmBody(16))
                                    .fontWeight(.medium)
                                    .foregroundStyle(Color.hmNavy)

                                Spacer()

                                Text(sys.status)
                                    .font(.hmCaption(12))
                                    .foregroundStyle(statusColor(sys.status))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(statusColor(sys.status).opacity(0.1))
                                    .clipShape(Capsule())
                            }

                            Text(sys.note)
                                .font(.hmBody(14))
                                .foregroundStyle(Color.hmSecondaryText)
                        }
                    }
                }

                // Export button
                Button {
                    showPdfAlert = true
                } label: {
                    HStack {
                        Image(systemName: "square.and.arrow.up")
                        Text("Export as PDF")
                    }
                    .font(.hmBody(15))
                    .foregroundStyle(Color.hmNavy)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.hmNavy.opacity(0.06))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .alert("PDF Export", isPresented: $showPdfAlert) {
                    Button("OK", role: .cancel) { }
                } message: {
                    Text("PDF export will be available after your first visit.")
                }
                .padding(.bottom, 40)
            }
            .padding(.horizontal, 20)
        }
        .background(Color.hmBackground)
        .navigationTitle("Report Card")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func statusColor(_ status: String) -> Color {
        switch status {
        case "Good": return .hmScoreGreen
        case "Monitor": return .hmScoreAmber
        default: return .hmScoreRed
        }
    }
}
