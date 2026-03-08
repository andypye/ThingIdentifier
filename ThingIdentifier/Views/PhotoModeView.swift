import SwiftUI
import PhotosUI
import UIKit

struct PhotoModeView: View {
    @StateObject private var viewModel = ImageClassifierViewModel()

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            // Full-screen image or empty state
            if let image = viewModel.selectedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                emptyState
            }

            // Bottom panel — always visible
            VStack {
                Spacer()
                bottomPanel
            }
            .ignoresSafeArea(edges: .bottom)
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

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "camera.viewfinder")
                .font(.system(size: 72, weight: .ultraLight))
                .foregroundStyle(.white.opacity(0.3))
            Text("Take or choose a photo\nto identify it")
                .font(.title3)
                .foregroundStyle(.white.opacity(0.4))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.bottom, 200)
    }

    // MARK: - Bottom Panel

    private var bottomPanel: some View {
        VStack(spacing: 0) {
            // Results or classifying indicator
            if viewModel.isClassifying {
                HStack(spacing: 10) {
                    ProgressView()
                        .tint(.white)
                    Text("Identifying…")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.8))
                }
                .padding(.vertical, 20)
                .frame(maxWidth: .infinity)
            } else if let error = viewModel.errorMessage {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.yellow)
                    Text(error)
                        .font(.subheadline)
                        .foregroundStyle(.white)
                        .lineLimit(2)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .frame(maxWidth: .infinity, alignment: .leading)
            } else if !viewModel.results.isEmpty {
                resultsPanel
            }

            Divider().overlay(.white.opacity(0.15))

            // Action buttons
            HStack(spacing: 16) {
                Button {
                    viewModel.showCamera = true
                } label: {
                    VStack(spacing: 6) {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 22))
                        Text("Camera")
                            .font(.caption.weight(.medium))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 14))
                }

                PhotosPicker(selection: $viewModel.photoItem, matching: .images) {
                    VStack(spacing: 6) {
                        Image(systemName: "photo.fill")
                            .font(.system(size: 22))
                        Text("Library")
                            .font(.caption.weight(.medium))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 14))
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 36)
        }
        .background(.ultraThinMaterial.opacity(0.9))
        .background(Color.black.opacity(0.6))
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .padding(.horizontal, 12)
        .padding(.bottom, 8)
    }

    // MARK: - Results

    private var resultsPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Top result — big
            if let top = viewModel.results.first {
                HStack(alignment: .firstTextBaseline) {
                    Text(top.label.capitalized)
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Spacer()
                    Text(top.confidencePercentage)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.green)
                }
                // Confidence bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(.white.opacity(0.15))
                        RoundedRectangle(cornerRadius: 4)
                            .fill(.green)
                            .frame(width: geo.size.width * CGFloat(top.confidence))
                    }
                }
                .frame(height: 5)
            }

            // Runner-up results
            if viewModel.results.count > 1 {
                HStack(spacing: 8) {
                    ForEach(viewModel.results.dropFirst()) { result in
                        HStack(spacing: 4) {
                            Text(result.label.capitalized)
                                .lineLimit(1)
                            Text(result.confidencePercentage)
                                .foregroundStyle(.white.opacity(0.5))
                        }
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.white.opacity(0.7))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(.white.opacity(0.1), in: Capsule())
                    }
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 16)
    }
}

// MARK: - Camera Picker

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
