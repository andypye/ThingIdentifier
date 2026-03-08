import SwiftUI
import PhotosUI
import UIKit

struct PhotoModeView: View {
    @StateObject private var viewModel = ImageClassifierViewModel()

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                imagePreview
                actionButtons

                if viewModel.isClassifying {
                    ProgressView("Classifying...")
                        .padding()
                }

                if let error = viewModel.errorMessage {
                    errorView(message: error)
                }

                if !viewModel.results.isEmpty {
                    resultsView
                }
            }
            .padding()
        }
        .sheet(isPresented: $viewModel.showCamera) {
            CameraPickerView { image in
                viewModel.selectedImage = image
                Task { await viewModel.classifyCurrentImage() }
            }
        }
        .onChange(of: viewModel.photoItem) { _, newItem in
            Task { await viewModel.loadImage(from: newItem) }
        }
    }

    private var imagePreview: some View {
        Group {
            if let image = viewModel.selectedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .shadow(radius: 4)
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray6))
                    .overlay {
                        VStack(spacing: 8) {
                            Image(systemName: "photo")
                                .font(.largeTitle)
                                .foregroundStyle(.secondary)
                            Text("No image selected")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(minHeight: 220)
    }

    private var actionButtons: some View {
        HStack(spacing: 12) {
            Button {
                viewModel.showCamera = true
            } label: {
                Label("Take Photo", systemImage: "camera")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .controlSize(.large)

            PhotosPicker(selection: $viewModel.photoItem, matching: .images) {
                Label("Choose Photo", systemImage: "photo.on.rectangle")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .controlSize(.large)
        }
    }

    private func errorView(message: String) -> some View {
        HStack {
            Image(systemName: "exclamationmark.triangle")
            Text(message)
                .font(.subheadline)
        }
        .foregroundStyle(.red)
        .padding()
        .background(Color.red.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var resultsView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Results")
                .font(.headline)

            ForEach(viewModel.results.indices, id: \.self) { index in
                ResultRowView(result: viewModel.results[index], rank: index + 1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct ResultRowView: View {
    let result: ClassificationResult
    let rank: Int

    var body: some View {
        HStack {
            Text("\(rank).")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(width: 24, alignment: .leading)

            VStack(alignment: .leading, spacing: 2) {
                Text(result.label.capitalized)
                    .font(rank == 1 ? .headline : .subheadline)

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(.systemGray4))
                        RoundedRectangle(cornerRadius: 4)
                            .fill(rank == 1 ? Color.blue : Color.blue.opacity(0.5))
                            .frame(width: geo.size.width * CGFloat(result.confidence))
                    }
                }
                .frame(height: 6)
            }

            Text(result.confidencePercentage)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(width: 52, alignment: .trailing)
        }
    }
}

struct CameraPickerView: UIViewControllerRepresentable {
    let onCapture: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss

    func makeCoordinator() -> Coordinator {
        Coordinator(onCapture: onCapture, dismiss: dismiss)
    }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onCapture: (UIImage) -> Void
        let dismiss: DismissAction

        init(onCapture: @escaping (UIImage) -> Void, dismiss: DismissAction) {
            self.onCapture = onCapture
            self.dismiss = dismiss
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage {
                onCapture(image)
            }
            dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            dismiss()
        }
    }
}

#Preview {
    PhotoModeView()
}
