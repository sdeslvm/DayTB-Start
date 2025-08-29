import Foundation
import SwiftUI

struct DbeachEntryScreen: View {
    @StateObject private var loader: DbeachWebLoader

    init(loader: DbeachWebLoader) {
        _loader = StateObject(wrappedValue: loader)
    }

    var body: some View {
        ZStack {
            DbeachWebViewBox(loader: loader)
                .opacity(loader.state == .finished ? 1 : 0.5)
            switch loader.state {
            case .progressing(let percent):
                DbeachProgressIndicator(value: percent)
            case .failure(let err):
                DbeachErrorIndicator(err: err)  // err теперь String
            case .noConnection:
                DbeachOfflineIndicator()
            default:
                EmptyView()
            }
        }
    }
}

private struct DbeachProgressIndicator: View {
    let value: Double
    var body: some View {
        GeometryReader { geo in
            DbeachLoadingOverlay(progress: value)
                .frame(width: geo.size.width, height: geo.size.height)
                .background(Color.black)
        }
    }
}

private struct DbeachErrorIndicator: View {
    let err: String  // было Error, стало String
    var body: some View {
        Text("Ошибка: \(err)").foregroundColor(.red)
    }
}

private struct DbeachOfflineIndicator: View {
    var body: some View {
        Text("Нет соединения").foregroundColor(.gray)
    }
}
