import SwiftUI

@main
struct CounterApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @State private var count = 0

    var body: some View {
        VStack(spacing: 24) {
            Text("\(count)")
                .font(.system(size: 96, weight: .bold, design: .rounded))
                .monospacedDigit()
                .accessibilityIdentifier("count")
            HStack(spacing: 16) {
                Button("−") { count -= 1 }
                Button("Reset") { count = 0 }
                Button("+") { count += 1 }
            }
            .font(.title)
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
