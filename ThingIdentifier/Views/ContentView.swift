import SwiftUI

enum AppMode: String, CaseIterable {
    case photo = "Photo"
    case live = "Live"
}

struct ContentView: View {
    @State private var selectedMode: AppMode = .photo

    var body: some View {
        ZStack(alignment: .top) {
            Color.black.ignoresSafeArea()

            switch selectedMode {
            case .photo:
                PhotoModeView()
            case .live:
                LiveDetectionView()
            }

            modeSwitcher
        }
        .ignoresSafeArea()
    }

    private var modeSwitcher: some View {
        HStack(spacing: 0) {
            ForEach(AppMode.allCases, id: \.self) { mode in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedMode = mode
                    }
                } label: {
                    Text(mode.rawValue)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(selectedMode == mode ? .black : .white)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 20)
                        .background {
                            if selectedMode == mode {
                                Capsule().fill(.white)
                            }
                        }
                }
            }
        }
        .padding(4)
        .background(Capsule().fill(.black.opacity(0.45)))
        .padding(.top, 60)
    }
}

#Preview {
    ContentView()
}
