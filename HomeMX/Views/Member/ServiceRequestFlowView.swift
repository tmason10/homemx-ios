import SwiftUI
import PhotosUI

struct ServiceRequestFlowView: View {
    @Environment(\.dismiss) var dismiss
    @State private var description = ""
    @State private var urgency = ""
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var photoData: Data?
    @State private var submitted = false

    var body: some View {
        NavigationStack {
            if submitted {
                // Confirmation
                VStack(spacing: 24) {
                    Spacer()
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(Color.hmScoreGreen)

                    Text("We've received your request.")
                        .font(.hmHeading(22))
                        .foregroundStyle(Color.hmNavy)

                    Text("Our team will be in touch.")
                        .font(.hmBody(16))
                        .foregroundStyle(Color.hmSecondaryText)

                    Spacer()

                    HMPrimaryButton(title: "Done") { dismiss() }
                        .padding(.horizontal, 32)
                        .padding(.bottom, 40)
                }
                .background(Color.hmBackground)
            } else {
                ScrollView {
                    VStack(spacing: 24) {
                        // Description
                        VStack(alignment: .leading, spacing: 8) {
                            Text("What's going on?")
                                .font(.hmSubheading(18))
                                .foregroundStyle(Color.hmNavy)

                            TextEditor(text: $description)
                                .font(.hmBody(16))
                                .frame(minHeight: 120)
                                .padding(14)
                                .background(Color.hmCardBackground)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.hmDivider))
                                .scrollContentBackground(.hidden)
                        }

                        // Photo
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Attach a photo (optional)")
                                .font(.hmCaption(14))
                                .foregroundStyle(Color.hmSecondaryText)

                            PhotosPicker(selection: $selectedPhoto, matching: .images) {
                                HStack {
                                    Image(systemName: "camera.fill")
                                    Text(photoData != nil ? "Photo attached" : "Take or choose photo")
                                }
                                .font(.hmBody(15))
                                .foregroundStyle(Color.hmNavy)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color.hmNavy.opacity(0.06))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            .onChange(of: selectedPhoto) { _, newItem in
                                Task {
                                    if let data = try? await newItem?.loadTransferable(type: Data.self) {
                                        photoData = data
                                    }
                                }
                            }

                            if let photoData, let uiImage = UIImage(data: photoData) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 80, height: 80)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }

                        // Urgency
                        VStack(alignment: .leading, spacing: 8) {
                            Text("How urgent is this?")
                                .font(.hmSubheading(16))
                                .foregroundStyle(Color.hmNavy)
                                .italic()

                            VStack(spacing: 10) {
                                urgencyButton("Handle at next visit", value: "next_visit")
                                urgencyButton("Soon as possible", value: "soon")
                                urgencyButton("It's urgent", value: "urgent")
                            }
                        }

                        HMPrimaryButton(title: "Submit") {
                            withAnimation { submitted = true }
                        }
                        .disabled(description.trimmingCharacters(in: .whitespaces).isEmpty || urgency.isEmpty)
                        .opacity(description.isEmpty || urgency.isEmpty ? 0.5 : 1)
                        .padding(.bottom, 40)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                }
                .background(Color.hmBackground)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Cancel") { dismiss() }
                            .foregroundStyle(Color.hmNavy)
                    }
                }
                .navigationTitle("Service Request")
                .navigationBarTitleDisplayMode(.inline)
            }
        }
    }

    private func urgencyButton(_ title: String, value: String) -> some View {
        Button {
            urgency = value
        } label: {
            HStack {
                Text(title)
                    .font(.hmBody(16))
                Spacer()
                if urgency == value {
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .bold))
                }
            }
            .foregroundStyle(urgency == value ? .white : Color.hmNavy)
            .padding(.vertical, 16)
            .padding(.horizontal, 20)
            .background(urgency == value ? Color.hmNavy : Color.hmCardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.hmNavy.opacity(0.15), lineWidth: 1))
        }
    }
}
