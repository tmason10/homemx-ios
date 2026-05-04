import SwiftUI

struct TechQueueView: View {
    @State private var filter = "All"
    @State private var showNoteSheet = false
    @State private var noteText = ""
    @State private var savedNotes: [UUID: String] = [:]
    @State private var acknowledgedIds: Set<UUID> = []
    @State private var photoCount: [UUID: Int] = [:]
    private let filters = ["All", "Urgent", "Soon", "Next Visit", "My Properties"]

    // Demo service requests
    private let requests: [DemoServiceRequest] = [
        DemoServiceRequest(
            memberName: "Sarah Mitchell",
            address: "4823 River Oaks Blvd",
            description: "Slow drain in master bathroom sink. Gets worse over time.",
            priority: "soon",
            status: "new",
            timeSince: "2 days ago",
            hasPhoto: true
        ),
    ]

    private var filteredRequests: [DemoServiceRequest] {
        switch filter {
        case "All": return requests
        case "Soon": return requests.filter { $0.priority == "soon" }
        case "Urgent": return requests.filter { $0.priority == "urgent" }
        case "Next Visit": return requests.filter { $0.priority == "next_visit" }
        default: return requests
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Filter chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(filters, id: \.self) { f in
                            Button {
                                filter = f
                            } label: {
                                Text(f)
                                    .font(.hmCaption(13))
                                    .fontWeight(.medium)
                                    .foregroundStyle(filter == f ? .white : Color.hmNavy)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(filter == f ? Color.hmNavy : Color.hmNavy.opacity(0.08))
                                    .clipShape(Capsule())
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                }

                // Request list
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(filteredRequests) { request in
                            requestCard(request)
                        }

                        if filteredRequests.isEmpty {
                            VStack(spacing: 16) {
                                Image(systemName: "tray")
                                    .font(.system(size: 40))
                                    .foregroundStyle(Color.hmSecondaryText.opacity(0.5))
                                Text("No requests matching \"\(filter)\"")
                                    .font(.hmBody(16))
                                    .foregroundStyle(Color.hmSecondaryText)
                            }
                            .padding(.top, 60)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
                }
                .sheet(isPresented: $showNoteSheet) {
                    NavigationStack {
                        VStack(spacing: 16) {
                            TextEditor(text: $noteText)
                                .font(.hmBody(16))
                                .frame(minHeight: 120)
                                .padding(12)
                                .background(Color.hmCardBackground)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.hmDivider))
                                .scrollContentBackground(.hidden)
                                .padding(.horizontal, 20)

                            Spacer()
                        }
                        .padding(.top, 20)
                        .background(Color.hmTechBackground)
                        .navigationTitle("Add Note")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .topBarTrailing) {
                                Button("Save") {
                                    if let req = filteredRequests.first {
                                        savedNotes[req.id] = noteText
                                    }
                                    showNoteSheet = false
                                }
                                .foregroundStyle(Color.hmNavy)
                            }
                            ToolbarItem(placement: .topBarLeading) {
                                Button("Cancel") { showNoteSheet = false }
                                    .foregroundStyle(Color.hmSecondaryText)
                            }
                        }
                    }
                    .presentationDetents([.medium])
                }
            }
            .background(Color.hmTechBackground)
            .navigationTitle("Service Queue")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private func requestCard(_ request: DemoServiceRequest) -> some View {
        HMCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(request.memberName)
                            .font(.hmBody(16))
                            .fontWeight(.medium)
                            .foregroundStyle(Color.hmNavy)
                        Text(request.address)
                            .font(.hmCaption(13))
                            .foregroundStyle(Color.hmSecondaryText)
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 4) {
                        priorityBadge(request.priority)
                        Text(request.timeSince)
                            .font(.hmCaption(11))
                            .foregroundStyle(Color.hmSecondaryText)
                    }
                }

                Text(request.description)
                    .font(.hmBody(14))
                    .foregroundStyle(Color.hmNavy)
                    .lineLimit(3)

                if request.hasPhoto {
                    HStack(spacing: 4) {
                        Image(systemName: "photo")
                            .font(.system(size: 12))
                        Text("Photo attached")
                            .font(.hmCaption(12))
                    }
                    .foregroundStyle(Color.hmSecondaryText)
                }

                // Status badge
                HStack(spacing: 4) {
                    Circle()
                        .fill(acknowledgedIds.contains(request.id) ? statusColor("acknowledged") : statusColor(request.status))
                        .frame(width: 8, height: 8)
                    Text(acknowledgedIds.contains(request.id) ? "Acknowledged" : request.status.capitalized)
                        .font(.hmCaption(12))
                        .foregroundStyle(acknowledgedIds.contains(request.id) ? statusColor("acknowledged") : statusColor(request.status))
                }

                // Saved note display
                if let note = savedNotes[request.id], !note.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: "note.text")
                            .font(.system(size: 11))
                        Text(note)
                            .font(.hmCaption(12))
                            .lineLimit(1)
                    }
                    .foregroundStyle(Color.hmSecondaryText)
                }

                // Photo count
                if let count = photoCount[request.id], count > 0 {
                    HStack(spacing: 4) {
                        Image(systemName: "photo")
                            .font(.system(size: 11))
                        Text("\(count) photo\(count > 1 ? "s" : "")")
                            .font(.hmCaption(12))
                    }
                    .foregroundStyle(Color.hmSecondaryText)
                }

                // Actions
                HStack(spacing: 10) {
                    Button {
                        acknowledgedIds.insert(request.id)
                    } label: {
                        Text(acknowledgedIds.contains(request.id) ? "Acknowledged" : "Acknowledge")
                            .font(.hmBody(14))
                            .fontWeight(.medium)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 11)
                            .background(acknowledgedIds.contains(request.id) ? Color.hmNavy.opacity(0.5) : Color.hmNavy)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .disabled(acknowledgedIds.contains(request.id))

                    Button {
                        noteText = savedNotes[request.id] ?? ""
                        showNoteSheet = true
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "note.text")
                            Text("Note")
                        }
                        .font(.hmBody(14))
                        .foregroundStyle(Color.hmNavy)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background(Color.hmNavy.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }

                    Button {
                        photoCount[request.id, default: 0] += 1
                    } label: {
                        Image(systemName: "camera")
                            .font(.system(size: 16))
                            .foregroundStyle(Color.hmNavy)
                            .frame(width: 44, height: 40)
                            .background(Color.hmNavy.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
        }
    }

    private func priorityBadge(_ priority: String) -> some View {
        let color: Color = {
            switch priority {
            case "urgent": return .hmScoreRed
            case "soon": return .hmScoreAmber
            default: return .hmSecondaryText
            }
        }()

        return Text(priority.capitalized)
            .font(.hmCaption(11))
            .fontWeight(.semibold)
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.1))
            .clipShape(Capsule())
    }

    private func statusColor(_ status: String) -> Color {
        switch status {
        case "new": return .hmScoreAmber
        case "acknowledged": return .hmNavy
        case "in_progress": return .hmScoreGreen
        case "resolved": return .hmSecondaryText
        default: return .hmSecondaryText
        }
    }
}

struct DemoServiceRequest: Identifiable {
    let id = UUID()
    let memberName: String
    let address: String
    let description: String
    let priority: String
    let status: String
    let timeSince: String
    let hasPhoto: Bool
}
