import SwiftUI
import PhotosUI

struct TechChecklistView: View {
    @State private var completedTasks: Set<String> = []
    @State private var taskPhotos: [String: PhotosPickerItem?] = [:]
    @State private var taskPhotoData: [String: Data] = [:]
    @State private var collapsedSections: Set<String> = []
    @State private var showHXTooltip = false

    // Demo: 250-item grid filtered to current quarter + property
    // Showing Q2 (Spring/Summer) tasks for Sarah Mitchell's property
    private let sections: [(system: String, icon: String, tasks: [DemoTask])] = [
        ("HVAC", "thermometer.medium", [
            DemoTask(name: "Change air filters (all units)", performer: .handyman, required: true),
            DemoTask(name: "Clean condenser coils", performer: .handyman, required: true),
            DemoTask(name: "Test thermostat calibration", performer: .handyman, required: true),
            DemoTask(name: "Inspect ductwork for leaks", performer: .handyman, required: false),
            DemoTask(name: "Schedule annual AC tune-up", performer: .contractor, required: true),
        ]),
        ("Plumbing", "drop.fill", [
            DemoTask(name: "Check all faucets for drips", performer: .handyman, required: true),
            DemoTask(name: "Test water heater T&P valve", performer: .handyman, required: true),
            DemoTask(name: "Inspect under-sink connections", performer: .handyman, required: true),
            DemoTask(name: "Check water softener salt level", performer: .handyman, required: false),
        ]),
        ("Electrical", "bolt.fill", [
            DemoTask(name: "Test all GFCI outlets", performer: .handyman, required: true),
            DemoTask(name: "Check panel for tripped breakers", performer: .handyman, required: true),
            DemoTask(name: "Inspect outdoor outlet covers", performer: .handyman, required: false),
        ]),
        ("Roof", "house.fill", [
            DemoTask(name: "Visual inspection from ground", performer: .handyman, required: true),
            DemoTask(name: "Check gutters and downspouts", performer: .handyman, required: true),
            DemoTask(name: "Inspect flashing at penetrations", performer: .contractor, required: false),
        ]),
        ("Exterior", "building.2.fill", [
            DemoTask(name: "Check caulking around windows/doors", performer: .handyman, required: true),
            DemoTask(name: "Inspect paint/siding condition", performer: .handyman, required: true),
            DemoTask(name: "Test garage door auto-reverse", performer: .handyman, required: true),
        ]),
    ]

    private var totalTasks: Int {
        sections.flatMap(\.tasks).count
    }

    private var completedCount: Int {
        completedTasks.count
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Progress bar
                HStack {
                    Text("\(completedCount) of \(totalTasks) tasks complete")
                        .font(.hmBody(14))
                        .foregroundStyle(Color.hmSecondaryText)
                    Spacer()
                    Text("\(Int(Double(completedCount) / Double(max(totalTasks, 1)) * 100))%")
                        .font(.hmScore(16))
                        .foregroundStyle(Color.hmNavy)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.hmDivider)
                            .frame(height: 6)
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.hmScoreGreen)
                            .frame(width: geo.size.width * CGFloat(completedCount) / CGFloat(max(totalTasks, 1)), height: 6)
                            .animation(.easeInOut, value: completedCount)
                    }
                }
                .frame(height: 6)
                .padding(.horizontal, 20)

                // Seasonal badge
                HStack {
                    Image(systemName: "sun.max.fill")
                        .foregroundStyle(Color.hmScoreAmber)
                    Text("Q2 2026 \u{2014} Spring/Summer Tasks")
                        .font(.hmCaption(13))
                        .foregroundStyle(Color.hmSecondaryText)
                }
                .padding(.vertical, 8)

                // Task list by system
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(sections, id: \.system) { section in
                            VStack(alignment: .leading, spacing: 10) {
                                // System header (tappable to collapse)
                                Button {
                                    withAnimation {
                                        if collapsedSections.contains(section.system) {
                                            collapsedSections.remove(section.system)
                                        } else {
                                            collapsedSections.insert(section.system)
                                        }
                                    }
                                } label: {
                                    HStack(spacing: 8) {
                                        Image(systemName: section.icon)
                                            .font(.system(size: 16))
                                            .foregroundStyle(Color.hmNavy)

                                        Text(section.system)
                                            .font(.hmSubheading(16))
                                            .foregroundStyle(Color.hmNavy)

                                        Spacer()

                                        Image(systemName: collapsedSections.contains(section.system) ? "chevron.right" : "chevron.down")
                                            .font(.system(size: 12))
                                            .foregroundStyle(Color.hmSecondaryText)
                                    }
                                    .padding(.horizontal, 4)
                                }
                                .buttonStyle(.plain)

                                if !collapsedSections.contains(section.system) {
                                    ForEach(section.tasks) { task in
                                        taskRow(task, section: section.system)
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
                }

                // Sticky completion button
                if allRequiredDone {
                    VStack {
                        Button {
                            // Return to visit
                        } label: {
                            Text("All Required Tasks Done \u{2014} Return to Visit")
                                .font(.hmBody(15))
                                .fontWeight(.semibold)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Color.hmScoreGreen)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 16)
                    }
                    .background(Color.hmTechBackground)
                }
            }
            .background(Color.hmTechBackground)
            .navigationTitle("Checklist")
            .navigationBarTitleDisplayMode(.large)
            .alert("H = HOME Mx crew handles this task\nX = Licensed contractor required", isPresented: $showHXTooltip) {
                Button("Got it", role: .cancel) { }
            }
        }
    }

    private var allRequiredDone: Bool {
        let requiredTasks = sections.flatMap { section in
            section.tasks.filter(\.required).map { "\(section.system):\($0.name)" }
        }
        return !requiredTasks.isEmpty && requiredTasks.allSatisfy { completedTasks.contains($0) }
    }

    private func taskRow(_ task: DemoTask, section: String) -> some View {
        let key = "\(section):\(task.name)"
        let isDone = completedTasks.contains(key)

        return HMCard {
            HStack(spacing: 12) {
                // Completion toggle
                Button {
                    if isDone {
                        completedTasks.remove(key)
                    } else {
                        completedTasks.insert(key)
                    }
                } label: {
                    Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 24))
                        .foregroundStyle(isDone ? Color.hmScoreGreen : Color.hmDivider)
                }
                .accessibilityLabel(isDone ? "Mark incomplete" : "Mark complete")

                VStack(alignment: .leading, spacing: 4) {
                    Text(task.name)
                        .font(.hmBody(15))
                        .foregroundStyle(isDone ? Color.hmSecondaryText : Color.hmNavy)
                        .strikethrough(isDone)

                    HStack(spacing: 8) {
                        // Performer type badge (tappable for tooltip)
                        Button {
                            showHXTooltip = true
                        } label: {
                            Text(task.performer == .handyman ? "H" : "X")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundStyle(task.performer == .handyman ? Color.hmNavy : Color.hmScoreAmber)
                                .frame(width: 20, height: 20)
                                .background((task.performer == .handyman ? Color.hmNavy : Color.hmScoreAmber).opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 4))
                        }

                        Text(task.performer.displayName)
                            .font(.hmCaption(11))
                            .foregroundStyle(Color.hmSecondaryText)

                        if task.required {
                            Text("Required")
                                .font(.hmCaption(10))
                                .foregroundStyle(Color.hmScoreRed)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.hmScoreRed.opacity(0.1))
                                .clipShape(Capsule())
                        }
                    }
                }

                Spacer()

                // Photo picker per task
                VStack(spacing: 4) {
                    PhotosPicker(selection: Binding(
                        get: { taskPhotos[key] ?? nil },
                        set: { newItem in
                            taskPhotos[key] = newItem
                            Task {
                                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                                    taskPhotoData[key] = data
                                }
                            }
                        }
                    ), matching: .images) {
                        ZStack {
                            if taskPhotoData[key] != nil, let data = taskPhotoData[key], let img = UIImage(data: data) {
                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 40, height: 40)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            } else {
                                Image(systemName: "camera")
                                    .font(.system(size: 16))
                                    .foregroundStyle(Color.hmNavy)
                                    .frame(width: 40, height: 40)
                                    .background(Color.hmNavy.opacity(0.06))
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                }
                .accessibilityLabel("Take photo for \(task.name)")
            }
        }
    }
}

struct DemoTask: Identifiable {
    let id = UUID()
    let name: String
    let performer: PerformerType
    let required: Bool
}
