import SwiftUI
import SwiftData
import AVFoundation

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Recording.createdAt, order: .reverse) private var recordings: [Recording]

    @StateObject private var viewModel = RecordViewModel()
    @State private var selectedRecording: Recording?
    @State private var permissionDenied = false
    @State private var recordingToRename: Recording?
    @State private var renameText = ""

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()

                VStack(spacing: 20) {
                    VStack(spacing: 4) {
                        Text("Voice Notes")
                            .font(.system(.title2, design: .rounded).bold())
                            .foregroundStyle(Theme.textPrimary)
                        Text("Record. Listen. Relive.")
                            .font(.caption)
                            .foregroundStyle(Theme.textSecondary)
                    }
                    .padding(.top, 8)

                    VStack(spacing: 10) {
                        WaveformView(amplitudes: viewModel.amplitudes)
                            .frame(height: 56)
                            .opacity(viewModel.isRecording ? 1 : 0.15)

                        Text(formattedElapsed)
                            .font(.system(.body, design: .monospaced))
                            .foregroundStyle(Theme.textSecondary)
                            .opacity(viewModel.isRecording ? 1 : 0)
                    }
                    .padding(.horizontal)
                    .frame(height: 90)

                    RecordButton(isRecording: viewModel.isRecording) {
                        Task { await handleRecordTap() }
                    }
                    if recordings.isEmpty {
                        Spacer()
                    } else {
                        HStack {
                            Text("RECORDINGS")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(Theme.textSecondary)
                                .tracking(1.2)
                            Spacer()
                        }
                        .padding(.horizontal)
                        .padding(.top, 4)
                    }
                    List {
                        ForEach(recordings) { recording in
                            RecordingRow(recording: recording)
                                .onTapGesture { selectedRecording = recording }
                                .transition(.asymmetric(
                                    insertion: .move(edge: .top).combined(with: .opacity),
                                    removal: .opacity
                                ))
                                .listRowBackground(Theme.background)
                                .listRowSeparator(.hidden)
                                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                                .swipeActions(edge: .trailing) {
                                    Button(role: .destructive) {
                                        delete(recording)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                                .swipeActions(edge: .leading) {
                                    Button {
                                        recordingToRename = recording
                                        renameText = recording.title
                                    } label: {
                                        Label("Rename", systemImage: "pencil")
                                    }
                                    .tint(Theme.accent)
                                }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .toolbarBackground(Theme.background, for: .navigationBar)
            .sheet(item: $selectedRecording) { recording in
                PlaybackSheet(recording: recording)
                    .presentationDetents([.medium])
                    .presentationDragIndicator(.visible)
                    .presentationBackground(Theme.background)
                    .presentationCornerRadius(28)
            }
            .alert("Microphone Access Needed", isPresented: $permissionDenied) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Please enable microphone access in Settings to record audio notes.")
            }
            .alert("Rename Recording", isPresented: Binding(
                get: { recordingToRename != nil },
                set: { if !$0 { recordingToRename = nil } }
            )) {
                TextField("Title", text: $renameText)
                Button("Cancel", role: .cancel) { recordingToRename = nil }
                Button("Save") {
                    if let recording = recordingToRename, !renameText.trimmingCharacters(in: .whitespaces).isEmpty {
                        recording.title = renameText.trimmingCharacters(in: .whitespaces)
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    }
                    recordingToRename = nil
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private var formattedElapsed: String {
        let minutes = Int(viewModel.elapsedTime) / 60
        let seconds = Int(viewModel.elapsedTime) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    private func handleRecordTap() async {
        if viewModel.isRecording {
            guard let result = viewModel.toggleRecording() else { return }
            saveRecording(fileName: result.fileName, duration: result.duration)
        } else {
            let granted = await viewModel.recorder.requestPermission()
            guard granted else {
                permissionDenied = true
                return
            }
            _ = viewModel.toggleRecording()
        }
    }

    private func saveRecording(fileName: String, duration: TimeInterval) {
        let count = recordings.count + 1
        let recording = Recording(title: "Recording \(count)", fileName: fileName, duration: duration)
        modelContext.insert(recording)
    }

    private func delete(_ recording: Recording) {
        try? FileManager.default.removeItem(at: recording.fileURL)
        modelContext.delete(recording)
    }
}

//#Preview {
//    ContentView()
//}
