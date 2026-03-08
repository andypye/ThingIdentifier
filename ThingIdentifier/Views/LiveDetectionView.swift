import SwiftUI

struct LiveDetectionView: View {
    @StateObject private var viewModel = ObjectDetectionViewModel()

    var body: some View {
        ZStack {
            if viewModel.cameraManager.permissionGranted {
                GeometryReader { geo in
                    ZStack {
                        CameraPreviewView(session: viewModel.cameraManager.session)
                            .ignoresSafeArea()

                        BoundingBoxView(
                            detections: viewModel.detections,
                            viewSize: geo.size
                        )
                    }
                }
            } else {
                permissionView
            }

            if let error = viewModel.cameraManager.error ?? viewModel.errorMessage {
                VStack {
                    Spacer()
                    Text(error)
                        .font(.subheadline)
                        .foregroundStyle(.white)
                        .padding()
                        .background(Color.red.opacity(0.8))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .padding()
                }
            }
        }
        .task {
            await viewModel.startDetection()
        }
        .onDisappear {
            viewModel.stopDetection()
        }
    }

    private var permissionView: some View {
        VStack(spacing: 16) {
            Image(systemName: "camera.fill")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            Text("Camera Access Required")
                .font(.title3)
                .fontWeight(.semibold)
            Text("Please enable camera access in Settings to use live detection.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            .buttonStyle(.borderedProminent)
        }
    }
}

#Preview {
    LiveDetectionView()
}
