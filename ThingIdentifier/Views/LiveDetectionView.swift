import SwiftUI
import UIKit

struct LiveDetectionView: View {
    @StateObject private var viewModel = ObjectDetectionViewModel()

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                if viewModel.cameraManager.permissionGranted {
                    // Camera fills entire screen including safe areas
                    CameraPreviewView(session: viewModel.cameraManager.session)
                        .frame(
                            width: proxy.size.width + proxy.safeAreaInsets.leading + proxy.safeAreaInsets.trailing,
                            height: proxy.size.height + proxy.safeAreaInsets.top + proxy.safeAreaInsets.bottom
                        )
                        .offset(
                            x: -proxy.safeAreaInsets.leading,
                            y: -proxy.safeAreaInsets.top
                        )

                    // Bounding boxes use the same full-screen size
                    BoundingBoxView(
                        detections: viewModel.detections,
                        viewSize: CGSize(
                            width: proxy.size.width + proxy.safeAreaInsets.leading + proxy.safeAreaInsets.trailing,
                            height: proxy.size.height + proxy.safeAreaInsets.top + proxy.safeAreaInsets.bottom
                        )
                    )
                    .offset(x: -proxy.safeAreaInsets.leading, y: -proxy.safeAreaInsets.top)

                    // Detection count badge — top right, below mode switcher
                    if !viewModel.detections.isEmpty {
                        VStack {
                            HStack {
                                Spacer()
                                detectionBadge
                                    .padding(.top, proxy.safeAreaInsets.top + 56)
                                    .padding(.trailing, 16)
                            }
                            Spacer()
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
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(Color.red.opacity(0.85), in: Capsule())
                            .padding(.bottom, proxy.safeAreaInsets.bottom + 100)
                    }
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .ignoresSafeArea()
        .task {
            await viewModel.startDetection()
        }
        .onDisappear {
            viewModel.stopDetection()
        }
    }

    private var detectionBadge: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(.green)
                .frame(width: 7, height: 7)
            Text("\(viewModel.detections.count) object\(viewModel.detections.count == 1 ? "" : "s")")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(.black.opacity(0.5), in: Capsule())
    }

    private var permissionView: some View {
        VStack(spacing: 20) {
            Image(systemName: "camera.fill")
                .font(.system(size: 60, weight: .ultraLight))
                .foregroundStyle(.white.opacity(0.3))
            Text("Camera Access Required")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)
            Text("Enable camera access in Settings\nto use live detection.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.5))
                .multilineTextAlignment(.center)
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(.bottom, 100)
    }
}

#Preview {
    LiveDetectionView()
}
