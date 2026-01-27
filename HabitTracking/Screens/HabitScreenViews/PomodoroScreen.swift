import SwiftUI
import Combine

struct PomodoroScreen: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    @State private var days: Int = 0
    @State private var hours: Int = 0
    @State private var minutes: Int = 25
    @State private var seconds: Int = 0
    @State private var isRunning: Bool = false
    @State private var totalTime: TimeInterval = 25 * 60 // 25 minutes, 00 seconds
    @State private var timeRemaining: TimeInterval = 25  * 60
    @State private var showSettings: Bool = false
    
    // Previous values for flip detection
    @State private var prevDays: Int = 0
    @State private var prevHours: Int = 0
    @State private var prevMinutes: Int = 25
    @State private var prevSeconds: Int = 0
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ZStack {
            // Dark background
            Color.backgroundSecondary(for: colorScheme)
                .ignoresSafeArea()
            
            VStack(spacing: 50) {
                 // Header with back button
                HStack {
                    Button(action: { dismiss() }) {
                        HStack(spacing:12) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 23, weight: .semibold))
                            Text("Back")
                                .font(.system(size: 24, weight: .medium))
                            Spacer()
                        }
                        .foregroundColor(Color.textPrimary(for: colorScheme))
                        .padding(.horizontal,20)
                    }
                }
                Text("POMODORO")
                    .font(.system(size: 32, weight: .bold, design: .default))
                    .foregroundColor(Color.textPrimary(for:colorScheme))
                    .tracking(8)
                    .padding(.top, 60)
                
                Spacer()
                
                // Flip Clock Display
                HStack(spacing: 5) {
//
                    // Hours
                    VStack(spacing: 15) {
                        FlipClockDigitPair(
                            firstDigit: hours / 10,
                            secondDigit: hours % 10,
                            prevFirstDigit: prevHours / 10,
                            prevSecondDigit: prevHours % 10
                        )
                        
                        Text("HOURS")
                            .font(.system(size: 14, weight: .semibold, design: .default))
                            .foregroundColor(Color.textPrimary(for:colorScheme))
                            .tracking(2)
                    }
                    
                    // Separator dots
                    VStack(spacing: 15) {
                        Circle()
                            .fill(Color.textSecondary(for: colorScheme))
                            .frame(width: 8, height: 8)
                        Circle()
                            .fill(Color.textSecondary(for: colorScheme))
                            .frame(width: 8, height: 8)
                    }
                    .padding(.bottom, 30)
                    
                    // Minutes
                    VStack(spacing: 15) {
                        FlipClockDigitPair(
                            firstDigit: minutes / 10,
                            secondDigit: minutes % 10,
                            prevFirstDigit: prevMinutes / 10,
                            prevSecondDigit: prevMinutes % 10
                        )
                        
                        Text("MIN")
                            .font(.system(size: 14, weight: .semibold, design: .default))
                            .foregroundColor(Color.textPrimary(for:colorScheme))
                            .tracking(2)
                    }
                    
                    // Separator dots
                    VStack(spacing: 15) {
                        Circle()
                            .fill(Color.textSecondary(for: colorScheme))
                            .frame(width: 8, height: 8)
                        Circle()
                            .fill(Color.textSecondary(for: colorScheme))
                            .frame(width: 8, height: 8)
                    }
                    .padding(.bottom, 30)
                    
                    // Seconds
                      VStack(spacing: 15) {
                          FlipClockDigitPair(
                              firstDigit: seconds / 10,
                              secondDigit: seconds % 10,
                              prevFirstDigit: prevSeconds / 10,
                              prevSecondDigit: prevSeconds % 10
                          )

                          Text("SEC")
                              .font(.system(size: 14, weight: .semibold, design: .default))
                              .foregroundColor(Color.textPrimary(for:colorScheme))
                              .tracking(2)
                      }
                }
                
                Spacer()
                
                // Control Buttons
                HStack(spacing: 40) {
                    // Reset Button
                    Button(action: resetTimer) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundStyle(Color.textPrimary(for: colorScheme))
                            .frame(width: 60, height: 60)
                            .background(Color.backgroundTertiary(for: colorScheme))
                            .clipShape(Circle())
                    }
                    
                    // Play/Pause Button
                    Button(action: toggleTimer) {
                        Image(systemName: isRunning ? "pause.fill" : "play.fill")
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 80, height: 80)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        isRunning ? Color.darkBackground.opacity(0.7) : Color.green.opacity(0.7),
                                        isRunning ? Color.lightBackground.opacity(0.9) : Color.green.opacity(0.9)
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .clipShape(Circle())
                            .shadow(color: (isRunning ? Color.black : Color.green).opacity(0.4), radius: 15, x: 0, y: 5)
                    }
                    .scaleEffect(isRunning ? 1.05 : 1.0)
                    .animation(.spring(response: 0.3), value: isRunning)
                    
                    // Settings Button
                    Button(action: { showSettings = true }) {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundStyle(Color.textPrimary(for: colorScheme))
                            .frame(width: 60, height: 60)
                            .background(Color.backgroundTertiary(for: colorScheme))
                            .clipShape(Circle())
                    }
                }
                .padding(.bottom, 60)
            }
            .background(Color.backgroundPrimary(for: colorScheme))

        }

        .sheet(isPresented: $showSettings) {
            TimerSettingsView(
                 hours: $hours,
                minutes: $minutes,
                seconds: $seconds,
                onApply: updateTimer
            )
        }
        .onReceive(timer) { _ in
            guard isRunning else { return }
            
            if timeRemaining > 0 {
                // Store previous values
                prevDays = days
                prevHours = hours
                prevMinutes = minutes
                prevSeconds = seconds
                
                timeRemaining -= 1
                updateDisplayTime()
            } else {
                isRunning = false
                playCompletionEffect()
            }
        }
        .onAppear {
            updateDisplayTime()
            prevDays = days
            prevHours = hours
            prevMinutes = minutes
            prevSeconds = seconds
        }
    }
    
    private func toggleTimer() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            isRunning.toggle()
        }
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
    
    private func resetTimer() {
        withAnimation(.spring()) {
            isRunning = false
            timeRemaining = totalTime
            updateDisplayTime()
        }
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    private func updateTimer() {
        totalTime = TimeInterval(days * 86400 + hours * 3600 + minutes * 60 + seconds)
        timeRemaining = totalTime
        updateDisplayTime()
    }
    
    private func updateDisplayTime() {
        days = Int(timeRemaining) / 86400
        hours = (Int(timeRemaining) % 86400) / 3600
        minutes = (Int(timeRemaining) % 3600) / 60
        seconds = Int(timeRemaining) % 60
    }
    
    private func playCompletionEffect() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
}

// MARK: - Flip Clock Digit Pair
struct FlipClockDigitPair: View {
    let firstDigit: Int
    let secondDigit: Int
    let prevFirstDigit: Int
    let prevSecondDigit: Int
    
    var body: some View {
        HStack(spacing: 8) {
            FlipClockDigit(
                currentValue: firstDigit,
                previousValue: prevFirstDigit
            )
            
            FlipClockDigit(
                currentValue: secondDigit,
                previousValue: prevSecondDigit
            )
        }
    }
}

// MARK: - Flip Clock Digit
struct FlipClockDigit: View {
    let currentValue: Int
    let previousValue: Int
    
    @State private var isFlipping = false
    
    var hasChanged: Bool {
        currentValue != previousValue
    }
    
    var body: some View {
        ZStack {
            // Static card background
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(red: 0.2, green: 0.2, blue: 0.2))
                .frame(width: 55, height: 75)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.5), radius: 10, x: 0, y: 5)
            
            // Center divider line
            Rectangle()
                .fill(Color.black.opacity(0.3))
                .frame(width: 55, height: 2)
            
            if hasChanged && isFlipping {
                // Flipping animation
                FlipAnimation(
                    currentValue: currentValue,
                    previousValue: previousValue
                )
            } else {
                // Static display
                Text("\(currentValue)")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(width: 55, height: 75)
            }
        }
        .onChange(of: currentValue) { oldValue, newValue in
            if oldValue != newValue {
                withAnimation(.easeInOut(duration: 0.6)) {
                    isFlipping = true
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                    isFlipping = false
                }
            }
        }
    }
}

// MARK: - Flip Animation
struct FlipAnimation: View {
    let currentValue: Int
    let previousValue: Int
    
    @State private var flipProgress: Double = 0
    
    var body: some View {
        ZStack {
            // Top half - shows previous value
            FlipCardHalf(
                value: previousValue,
                isTop: true,
                rotation: 0
            )
            .opacity(flipProgress < 0.5 ? 1 : 0)
            
            // Flipping top half (previous value)
            FlipCardHalf(
                value: previousValue,
                isTop: true,
                rotation: flipProgress * 180
            )
            .opacity(flipProgress < 0.5 ? 1 : 0)
            .rotation3DEffect(
                .degrees(flipProgress * 180),
                axis: (x: 1.0, y: 0.0, z: 0.0),
                anchor: .bottom,
                perspective: 0.3
            )
            
            // Bottom half - shows current value
            FlipCardHalf(
                value: currentValue,
                isTop: false,
                rotation: 0
            )
            
            // Flipping bottom half (current value)
            FlipCardHalf(
                value: currentValue,
                isTop: false,
                rotation: (1 - flipProgress) * 180
            )
            .opacity(flipProgress >= 0.5 ? 1 : 0)
            .rotation3DEffect(
                .degrees(-180 + flipProgress * 180),
                axis: (x: 1.0, y: 0.0, z: 0.0),
                anchor: .top,
                perspective: 0.3
            )
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.6)) {
                flipProgress = 1.0
            }
        }
    }
}

// MARK: - Flip Card Half
struct FlipCardHalf: View {
    let value: Int
    let isTop: Bool
    let rotation: Double
    
    var body: some View {
        ZStack {
            if isTop {
                // Top half
                VStack(spacing: 0) {
                    Text("\(value)")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(width: 55, height: 75)
                        .background(Color(red: 0.25, green: 0.25, blue: 0.25))
                        .mask(
                            Rectangle()
                                .frame(width: 55, height: 37.5)
                                .offset(y: -18.75)
                        )
                    
                    Spacer()
                }
                .frame(width: 55, height: 37.5)
                .background(Color(red: 0.25, green: 0.25, blue: 0.25))
                .cornerRadius(8, corners: [.topLeft, .topRight])
            } else {
                // Bottom half
                VStack(spacing: 0) {
                    Spacer()
                    
                    Text("\(value)")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(width: 55, height: 75)
                        .background(Color(red: 0.2, green: 0.2, blue: 0.2))
                        .mask(
                            Rectangle()
                                .frame(width: 55, height: 37.5)
                                .offset(y: 18.75)
                        )
                }
                .frame(width: 55, height: 37.5)
                .background(Color(red: 0.2, green: 0.2, blue: 0.2))
                .cornerRadius(8, corners: [.bottomLeft, .bottomRight])
            }
        }
    }
}

// MARK: - Timer Settings View
struct TimerSettingsView: View {
     @Binding var hours: Int
    @Binding var minutes: Int
    @Binding var seconds: Int
    let onApply: () -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.backgroundPrimary(for:colorScheme)
                    .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    // Time Picker
                    HStack(spacing: 15) {
                         TimePickerComponent(title: "HOURS", value: $hours, range: 0...23)
                        TimePickerComponent(title: "MIN", value: $minutes, range: 0...59)
                        TimePickerComponent(title: "SEC", value: $seconds, range: 0...59)
                    }
                    .padding(.top, 40)
                    
                    // Presets
                    VStack(alignment: .leading, spacing: 15) {
                        Text("QUICK PRESETS")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.5))
                            .tracking(2)
                            .padding(.horizontal, 20)
                        
                        VStack(spacing: 10) {
                            HStack(spacing: 10) {
                                PresetButton(title: "1 min", time: (0, 0, 1, 0))
                                PresetButton(title: "5 min", time: (0, 0, 5, 0))
                                PresetButton(title: "10 min", time: (0, 0, 10, 0))
                            }
                            
                            HStack(spacing: 10) {
                                PresetButton(title: "15 min", time: (0, 0, 15, 0))
                                PresetButton(title: "25 min", time: (0, 0, 25, 0))
                                PresetButton(title: "1 hour", time: (0, 1, 0, 0))
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    Spacer()
                    
                    // Apply Button
                    Button(action: {
                        onApply()
                        dismiss()
                    }) {
                        Text("APPLY")
                            .font(.system(.body, design: .rounded))
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .tracking(2)
                            .frame(maxWidth: .infinity)
                            .padding()
//                            .background(
//                                Color.buttonPrimary(for:colorScheme)
//                            )
                            .cornerRadius(12)
                            .padding(.horizontal, 20)
                    }
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Timer Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.blue)
                }
            }
        }
//        .preferredColorScheme(.dark)
    }
    
    private func PresetButton(title: String, time: (Int, Int, Int, Int)) -> some View {
        Button(action: {
             hours = time.1
            minutes = time.2
            seconds = time.3
        }) {
            Text(title)
                .font(.system(.caption, design: .rounded))
                .fontWeight(.medium)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.white.opacity(0.15))
                .cornerRadius(8)
        }
    }
}

// MARK: - Time Picker Component
struct TimePickerComponent: View {
    let title: String
    @Binding var value: Int
    let range: ClosedRange<Int>
    
    var body: some View {
        VStack(spacing: 10) {
            Text(title)
                .font(.system(.caption2, design: .rounded))
                .foregroundColor(.white.opacity(0.5))
                .tracking(1)
            
            Picker("", selection: $value) {
                ForEach(range, id: \.self) { number in
                    Text(String(format: "%02d", number))
                        .font(.system(.title3, design: .monospaced))
                        .foregroundColor(.white)
                }
            }
            .pickerStyle(.wheel)
            .frame(width: 70, height: 120)
            .background(Color.white.opacity(0.05))
            .cornerRadius(10)
        }
    }
}

// MARK: - Corner Radius Extension
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

// MARK: - Preview
struct PomodoroScreen_Previews: PreviewProvider {
    static var previews: some View {
        PomodoroScreen()
    }
}


struct TimeCounter: View {
    @State private var elapsedTime: TimeInterval = 0
    @State private var isRunning = false
    @State private var timer: Timer?
    
    var body: some View {
        VStack(spacing: 20) {
            // Time Display
            Text(timeString(from: elapsedTime))
                .font(.system(size: 48, weight: .bold, design: .monospaced))
                .foregroundStyle(.primary)
            
            // Controls
            HStack(spacing: 20) {
                // Start/Pause Button
                Button(action: toggleTimer) {
                    Image(systemName: isRunning ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(isRunning ? .orange : .green)
                }
                
                // Reset Button
                Button(action: resetTimer) {
                    Image(systemName: "arrow.clockwise.circle.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(.red)
                }
                .disabled(elapsedTime == 0)
                .opacity(elapsedTime == 0 ? 0.5 : 1.0)
            }
        }
        .padding()
    }
    
    private func toggleTimer() {
        if isRunning {
            stopTimer()
        } else {
            startTimer()
        }
    }
    
    private func startTimer() {
        isRunning = true
        timer = Timer.scheduledTimer(withTimeInterval: 0.01, repeats: true) { _ in
            elapsedTime += 0.01
        }
    }
    
    private func stopTimer() {
        isRunning = false
        timer?.invalidate()
        timer = nil
    }
    
    private func resetTimer() {
        stopTimer()
        elapsedTime = 0
    }
    
    private func timeString(from timeInterval: TimeInterval) -> String {
        let hours = Int(timeInterval) / 3600
        let minutes = Int(timeInterval) / 60 % 60
        let seconds = Int(timeInterval) % 60
        let milliseconds = Int((timeInterval.truncatingRemainder(dividingBy: 1)) * 100)
        
        if hours > 0 {
            return String(format: "%02d:%02d:%02d.%02d", hours, minutes, seconds, milliseconds)
        } else {
            return String(format: "%02d:%02d.%02d", minutes, seconds, milliseconds)
        }
    }
}

#Preview {
    TimeCounter()
}
