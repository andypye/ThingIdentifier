import SwiftUI

enum AppMode: String, CaseIterable {
    case photo = "Photo"
    case live = "Live Detection"
}

struct ContentView: View {
    @State private var selectedMode: AppMode = .photo

    var body: some View {
        VStack(spacing: 0) {
            headerView

            Picker("Mode", selection: $selectedMode) {
                ForEach(AppMode.allCases, id: \.self) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .padding(.vertical, 8)

            Group {
                switch selectedMode {
                case .photo:
                    PhotoModeView()
                case .live:
                    LiveDetectionView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var headerView: some View {
        HStack {
            Image(systemName: "camera.viewfinder")
                .font(.title2)
                .foregroundStyle(.blue)
            Text("ThingIdentifier")
                .font(.title2)
                .fontWeight(.semibold)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial)
    }
}

#Preview {
    ContentView()
}
