import SwiftUI

// MARK: - Протоколы для улучшения расширяемости

protocol ProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol BackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Расширенная структура загрузки

struct DbeachLoadingOverlay: View, ProgressDisplayable {
    let progress: Double
    @State private var pulse = false
    var progressPercentage: Int { Int(progress * 100) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Фон: logo + затемнение
                Image("logo")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .ignoresSafeArea()
                    .overlay(Color.black.opacity(0.45))

                VStack {
                    Spacer()
                    // Пульсирующий логотип
                    Image("logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: geo.size.width * 0.38)
                        .scaleEffect(pulse ? 1.02 : 0.82)
                        .shadow(color: .black.opacity(0.25), radius: 16, y: 8)
                        .animation(
                            Animation.easeInOut(duration: 1.1).repeatForever(autoreverses: true),
                            value: pulse
                        )
                        .onAppear { pulse = true }
                        .padding(.bottom, 36)
                    // Прогрессбар и проценты
                    VStack(spacing: 14) {
                        Text("Loading \(progressPercentage)%")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.white)
                            .shadow(radius: 1)
                        DbeachProgressBar(value: progress)
                            .frame(width: geo.size.width * 0.52, height: 10)
                    }
                    .padding(14)
                    .background(Color.black.opacity(0.22))
                    .cornerRadius(14)
                    .padding(.bottom, geo.size.height * 0.18)
                    Spacer()
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
        }
    }
}

// MARK: - Фоновые представления

struct DbeachBackground: View, BackgroundProviding {
    func makeBackground() -> some View {
        Image("background")
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
    }

    var body: some View {
        makeBackground()
    }
}

// MARK: - Индикатор прогресса с анимацией

struct DbeachProgressBar: View {
    let value: Double
    @State private var waveOffset: CGFloat = 0
    @State private var bubbles: [WaveBubble] = []
    @State private var liquidPulse: CGFloat = 1.0

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Фоновый контейнер
                backgroundContainer(height: geometry.size.height)

                // Волновая жидкость
                liquidProgress(in: geometry)

                // Плавающие пузырьки
                bubblesOverlay(in: geometry)
            }
            .onAppear {
                startWaveAnimation()
                startLiquidPulse()
                generateBubbles(width: geometry.size.width, height: geometry.size.height)
            }
        }
    }

    private func backgroundContainer(height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: height / 2)
            .fill(
                LinearGradient(
                    colors: [
                        Color(hex: "#1a1a1a"),
                        Color(hex: "#2d2d2d"),
                        Color(hex: "#1a1a1a"),
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(
                RoundedRectangle(cornerRadius: height / 2)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color(hex: "#00D4FF").opacity(0.4),
                                Color(hex: "#0099CC").opacity(0.2),
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: Color.black.opacity(0.3), radius: 6, y: 3)
    }

    private func liquidProgress(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width
        let height = geometry.size.height

        return ZStack {
            // Основная жидкость
            RoundedRectangle(cornerRadius: height / 2)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(hex: "#00D4FF").opacity(0.9),
                            Color(hex: "#0099FF"),
                            Color(hex: "#0066CC"),
                            Color(hex: "#004499"),
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: width, height: height)
                .scaleEffect(y: liquidPulse)
                .shadow(color: Color(hex: "#00D4FF").opacity(0.6), radius: 8, y: 0)

            // Волновая поверхность
            if width > 0 {
                WaveShape(
                    progress: value,
                    waveHeight: height * 0.15,
                    waveLength: geometry.size.width * 0.8,
                    phase: waveOffset
                )
                .fill(
                    LinearGradient(
                        colors: [
                            Color(hex: "#66E5FF").opacity(0.8),
                            Color(hex: "#00D4FF").opacity(0.6),
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: geometry.size.width, height: height)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: height / 2))
            }

            // Блики на поверхности
            if width > height / 2 {
                Ellipse()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.white.opacity(0.6),
                                Color.white.opacity(0.2),
                                Color.clear,
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: height * 0.3
                        )
                    )
                    .frame(width: width * 0.6, height: height * 0.4)
                    .position(x: width * 0.7, y: height * 0.3)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: height / 2))
        .animation(.easeInOut(duration: 0.5), value: value)
    }

    private func bubblesOverlay(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width

        return ZStack {
            ForEach(bubbles.indices, id: \.self) { index in
                if bubbles[index].x <= width - bubbles[index].radius {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color.white.opacity(0.4),
                                    Color(hex: "#66E5FF").opacity(0.2),
                                    Color.clear,
                                ],
                                center: UnitPoint(x: 0.3, y: 0.3),
                                startRadius: 0,
                                endRadius: bubbles[index].radius
                            )
                        )
                        .frame(
                            width: bubbles[index].radius * 2,
                            height: bubbles[index].radius * 2
                        )
                        .position(
                            x: bubbles[index].x,
                            y: bubbles[index].y
                        )
                        .opacity(bubbles[index].opacity)
                        .scaleEffect(bubbles[index].scale)
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: geometry.size.height / 2))
    }

    private func startWaveAnimation() {
        withAnimation(
            Animation.linear(duration: 3.0)
                .repeatForever(autoreverses: false)
        ) {
            waveOffset = .pi * 2
        }
    }

    private func startLiquidPulse() {
        withAnimation(
            Animation.easeInOut(duration: 2.0)
                .repeatForever(autoreverses: true)
        ) {
            liquidPulse = 1.02
        }
    }

    private func generateBubbles(width: CGFloat, height: CGFloat) {
        bubbles = (0..<8).map { _ in
            WaveBubble(
                x: CGFloat.random(in: height / 2...width),
                y: CGFloat.random(in: height * 0.2...height * 0.8),
                radius: CGFloat.random(in: 1.5...4.0),
                opacity: Double.random(in: 0.3...0.7),
                scale: CGFloat.random(in: 0.8...1.2)
            )
        }
    }
}

private struct WaveBubble {
    let x: CGFloat
    let y: CGFloat
    let radius: CGFloat
    let opacity: Double
    let scale: CGFloat
}

private struct WaveShape: Shape {
    let progress: Double
    let waveHeight: CGFloat
    let waveLength: CGFloat
    let phase: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width * CGFloat(progress)
        let height = rect.height

        guard width > 0 else { return path }

        // Начинаем с левого нижнего угла
        path.move(to: CGPoint(x: 0, y: height))

        // Рисуем левую сторону до волнового уровня
        let waveY = height * 0.5
        path.addLine(to: CGPoint(x: 0, y: waveY + waveHeight))

        // Создаем волновую линию
        let waveWidth = min(width, rect.width)
        for x in stride(from: 0, through: waveWidth, by: 2) {
            let relativeX = x / waveLength
            let sine = sin(relativeX * 2 * .pi + phase)
            let y = waveY + sine * waveHeight
            path.addLine(to: CGPoint(x: x, y: y))
        }

        // Завершаем путь
        path.addLine(to: CGPoint(x: width, y: height))
        path.addLine(to: CGPoint(x: 0, y: height))

        return path
    }
}

// MARK: - Превью

#Preview("Vertical") {
    DbeachLoadingOverlay(progress: 0.2)
}

#Preview("Horizontal") {
    DbeachLoadingOverlay(progress: 0.2)
        .previewInterfaceOrientation(.landscapeRight)
}
