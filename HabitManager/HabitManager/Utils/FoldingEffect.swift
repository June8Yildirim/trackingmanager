import SwiftUI

struct ContentView2: View {
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    Text("Folding Paper Effect")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                        .padding(.top)
                    
                    Text("Tap on any item to see the folding animation")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .padding(.bottom, 20)
                    
                    FoldingCardView(
                        title: "Project Overview",
                        content: {
                            Text("Tap to see project details")
                                .foregroundColor(.gray)
                        },
                        expandedContent: {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Project Alpha")
                                    .font(.title3)
                                    .fontWeight(.semibold)
                                
                                Text("This project aims to create an innovative user experience with smooth animations and intuitive design.")
                                    .foregroundColor(.secondary)
                                
                                HStack {
                                    Label("75% Complete", systemImage: "chart.pie")
                                    Spacer()
                                    Label("Sep 30", systemImage: "calendar")
                                }
                                .font(.caption)
                                .foregroundColor(.blue)
                            }
                        }
                    )
                    
                    FoldingCardView(
                        title: "Team Members",
                        content: {
                            Text("View team information")
                                .foregroundColor(.gray)
                        },
                        expandedContent: {
                            VStack(spacing: 16) {
                                TeamMemberRow(name: "Alex Johnson", role: "Lead Designer", color: .blue)
                                TeamMemberRow(name: "Maria Garcia", role: "iOS Developer", color: .green)
                                TeamMemberRow(name: "David Kim", role: "Backend Engineer", color: .orange)
                                TeamMemberRow(name: "Sarah Chen", role: "Project Manager", color: .purple)
                            }
                        }
                    )
                    
                    FoldingCardView(
                        title: "Milestones",
                        content: {
                            Text("View project timeline")
                                .foregroundColor(.gray)
                        },
                        expandedContent: {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Project Timeline")
                                    .font(.headline)
                                    .padding(.bottom, 5)
                                
                                TimelineItem(date: "Aug 15", title: "Planning Completed", completed: true)
                                TimelineItem(date: "Sep 5", title: "Design Approved", completed: true)
                                TimelineItem(date: "Sep 25", title: "Development Phase", completed: false)
                                TimelineItem(date: "Oct 15", title: "Testing Phase", completed: false)
                                TimelineItem(date: "Nov 1", title: "Launch", completed: false)
                            }
                        }
                    )
                    
                    FoldingCardView(
                        title: "Technical Details",
                        content: {
                            Text("View technical specifications")
                                .foregroundColor(.gray)
                        },
                        expandedContent: {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Implementation Details")
                                    .font(.headline)
                                
                                Text("This folding animation uses SwiftUI's built-in 3D transformation capabilities combined with custom transitions. The effect mimics paper unfolding through careful manipulation of rotation and perspective.")
                                    .foregroundColor(.secondary)
                                    .font(.body)
                                
                                HStack {
                                    TechnologyBadge(name: "SwiftUI", color: .blue)
                                    TechnologyBadge(name: "Animation", color: .green)
                                    TechnologyBadge(name: "3D Effect", color: .orange)
                                }
                                .padding(.top, 5)
                            }
                        }
                    )
                }
                .padding()
            }
            .navigationTitle("Folding Demo")
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
        }
    }
}

// MARK: - Folding Card View
struct FoldingCardView<Content: View, ExpandedContent: View>: View {
    let title: String
    let content: Content
    let expandedContent: ExpandedContent
    
    @State private var isExpanded = false
    
    init(title: String, @ViewBuilder content: () -> Content, @ViewBuilder expandedContent: () -> ExpandedContent) {
        self.title = title
        self.content = content()
        self.expandedContent = expandedContent()
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header (always visible)
            HStack {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Image(systemName: "chevron.down")
                    .rotationEffect(.degrees(isExpanded ? 180 : 0))
                    .foregroundColor(.blue)
                    .animation(.easeInOut(duration: 0.3), value: isExpanded)
            }
            .padding()
            .contentShape(Rectangle())
            .onTapGesture {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    isExpanded.toggle()
                }
            }
            
            // Content area that folds/unfolds
            if isExpanded {
                expandedContentView
                    .transition(.fold)
            }
        }
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
    
    private var expandedContentView: some View {
        VStack(spacing: 0) {
            Divider()
            
            expandedContent
                .padding()
        }
    }
}

// MARK: - Custom Transitions
extension AnyTransition {
    static var fold: AnyTransition {
        .asymmetric(
            insertion: .modifier(
                active: FoldModifier(progress: 0),
                identity: FoldModifier(progress: 1)
            ),
            removal: .modifier(
                active: FoldModifier(progress: 0),
                identity: FoldModifier(progress: 1)
            )
        )
    }
}

struct FoldModifier: ViewModifier {
    let progress: Double
    
    func body(content: Content) -> some View {
        content
            .rotation3DEffect(
                .degrees(-90 * (1 - progress)),
                axis: (x: 1.0, y: 0.0, z: 0.0),
                perspective: 0.5
            )
            .scaleEffect(CGSize(width: 1, height: progress))
            .opacity(progress)
    }
}

// MARK: - Supporting Views
struct TeamMemberRow: View {
    let name: String
    let role: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(color.opacity(0.2))
                .frame(width: 40, height: 40)
                .overlay(
                    Text(String(name.prefix(1)))
                        .font(.headline)
                        .foregroundColor(color)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(role)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

struct TimelineItem: View {
    let date: String
    let title: String
    let completed: Bool
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack {
                Text(date)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(completed ? .blue : .secondary)
                    .frame(width: 50)
                
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(completed ? Color.blue : Color.gray.opacity(0.3))
                        .frame(width: 12, height: 12)
                    
                    Text(title)
                        .font(.subheadline)
                        .strikethrough(completed, color: .secondary)
                        .foregroundColor(completed ? .secondary : .primary)
                }
                
                if !completed {
                    Text("Upcoming")
                        .font(.caption2)
                        .foregroundColor(.orange)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.orange.opacity(0.1))
                        .cornerRadius(4)
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 6)
    }
}

struct TechnologyBadge: View {
    let name: String
    let color: Color
    
    var body: some View {
        Text(name)
            .font(.system(size: 12, weight: .medium))
            .foregroundColor(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(color.opacity(0.1))
            .cornerRadius(8)
    }
}

// MARK: - Preview
struct ContentView_Previews2: PreviewProvider {
    static var previews: some View {
        ContentView2()
    }
} 
import SwiftUI

struct ContentView3: View {
    @State private var expandedItem: Int? = nil
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
                LinearGradient(
                    gradient: Gradient(colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.1)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        Text("Accordion Menu")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                            .padding(.top)
                        
                        Text("Tap on any item to expand/collapse")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .padding(.bottom, 20)
                        
                        // Accordion items
                        ForEach(0..<accordionItems.count, id: \.self) { index in
                            AccordionItemView(
                                item: accordionItems[index],
                                isExpanded: Binding(
                                    get: { expandedItem == index },
                                    set: { isExpanded in
                                        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                                            if isExpanded {
                                                expandedItem = index
                                            } else {
                                                expandedItem = nil
                                            }
                                        }
                                    }
                                )
                            )
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Accordion Demo")
        }
    }
}

// Accordion Item Model
struct AccordionItem: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
    let color: Color
    let content: String
}

// Sample data
let accordionItems = [
    AccordionItem(
        title: "Personal Information",
        icon: "person.crop.circle",
        color: .blue,
        content: "Name: John Doe\nEmail: john.doe@example.com\nPhone: (555) 123-4567\nLocation: San Francisco, CA"
    ),
    AccordionItem(
        title: "Education",
        icon: "book.closed",
        color: .green,
        content: "BS in Computer Science - Stanford University (2015-2019)\nMS in Artificial Intelligence - MIT (2019-2021)\nRelevant Courses: Data Structures, Algorithms, Machine Learning"
    ),
    AccordionItem(
        title: "Work Experience",
        icon: "briefcase",
        color: .orange,
        content: "Senior iOS Developer - Apple Inc. (2021-Present)\nDeveloped innovative features for iOS applications\n\nSoftware Engineer - Google (2019-2021)\nWorked on mobile app performance optimization"
    ),
    AccordionItem(
        title: "Skills",
        icon: "star",
        color: .purple,
        content: "Programming: Swift, Objective-C, Python, JavaScript\nFrameworks: SwiftUI, UIKit, Core Data, Firebase\nTools: Xcode, Git, Figma, Jenkins\nLanguages: English (Native), Spanish (Intermediate)"
    ),
    AccordionItem(
        title: "Projects",
        icon: "folder",
        color: .red,
        content: "HealthTracker App - iOS app for monitoring health metrics (50K+ downloads)\nTaskMaster - Productivity app with team collaboration features\nWeatherNow - Real-time weather forecasting application"
    )
]

// Accordion Item View
struct AccordionItemView: View {
    let item: AccordionItem
    @Binding var isExpanded: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Image(systemName: item.icon)
                    .font(.system(size: 20))
                    .foregroundColor(.white)
                    .frame(width: 36, height: 36)
                    .background(item.color)
                    .cornerRadius(8)
                
                Text(item.title)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Image(systemName: "chevron.down")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.secondary)
                    .rotationEffect(.degrees(isExpanded ? 180 : 0))
                    .animation(.easeInOut(duration: 0.3), value: isExpanded)
            }
            .padding()
            .contentShape(Rectangle())
            .onTapGesture {
                isExpanded.toggle()
            }
            
            // Content
            if isExpanded {
                VStack(alignment: .leading, spacing: 12) {
                    Divider()
                    
                    Text(item.content)
                        .font(.body)
                        .foregroundColor(.secondary)
                        .padding(.horizontal)
                        .padding(.bottom)
                }
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
        .padding(.horizontal, 4)
    }
}

// Custom transition for accordion effect
extension AnyTransition {
    static var accordion: AnyTransition {
        .asymmetric(
            insertion: .scale(scale: 0.9, anchor: .top).combined(with: .opacity),
            removal: .scale(scale: 0.9, anchor: .top).combined(with: .opacity)
        )
    }
}

// Preview
struct ContentView_Previews3: PreviewProvider {
    static var previews: some View {
        ContentView3()
    }
}
import SwiftUI
import SwiftUI
//
//struct ContentView4: View {
//    @State private var temperature: Double = 22.0
//    @State private var isEditing: Bool = false
//    @State private var hvacMode: HVACMode = .cooling
//    @State private var showDetails: Bool = false
//    
//    var body: some View {
//        NavigationView {
//            ZStack {
//                // Background with gradient that changes based on temperature
//                backgroundGradient
//                    .ignoresSafeArea()
//                
//                ScrollView {
//                    VStack(spacing: 30) {
//                        // Header
//                        VStack(spacing: 8) {
//                            Text("Living Room")
//                                .font(.title2)
//                                .fontWeight(.semibold)
//                            
//                            Text("Temperature Control")
//                                .font(.subheadline)
//                                .foregroundColor(.secondary)
//                        }
//                        .padding(.top)
//                        
//                        // Main temperature circle
//                        TemperatureCircle(
//                            temperature: $temperature,
//                            isEditing: $isEditing,
//                            hvacMode: $hvacMode
//                        )
//                        .padding(.vertical, 20)
//                        
//                        // HVAC mode selector
//                        HStack(spacing: 20) {
//                            ForEach(HVACMode.allCases, id: \.self) { mode in
//                                HVACModeButton(
//                                    mode: mode,
//                                    isSelected: hvacMode == mode,
//                                    action: { hvacMode = mode }
//                                )
//                            }
//                        }
//                        .padding(.horizontal)
//                        
//                        // Additional controls
//                        VStack(spacing: 20) {
//                            ControlRow(
//                                icon: "humidity",
//                                title: "Humidity",
//                                value: "45%",
//                                color: .blue
//                            )
//                            
//                            ControlRow(
//                                icon: "fan",
//                                title: "Fan Speed",
//                                value: "Medium",
//                                color: .green
//                            )
//                            
//                            ControlRow(
//                                icon: "clock",
//                                title: "Schedule",
//                                value: "7:00 AM - 10:00 PM",
//                                color: .orange
//                            )
//                        }
//                        .padding()
//                        .background(
//                            RoundedRectangle(cornerRadius: 16)
//                                .fill(.ultraThinMaterial)
//                        )
//                        .padding(.horizontal)
//                        
//                        // Energy saving tip
//                        EnergySavingTipView()
//                            .padding()
//                    }
//                }
//            }
//            .navigationTitle("Smart Home")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .navigationBarTrailing) {
//                    Button(action: { showDetails.toggle() }) {
//                        Image(systemName: "info.circle")
//                    }
//                }
//            }
//            .sheet(isPresented: $showDetails) {
//                TemperatureDetailsView(temperature: temperature)
//            }
//        }
//    }
//    
//    private var backgroundGradient: LinearGradient {
//        let coolColor = Color.blue.opacity(0.3)
//        let warmColor = Color.orange.opacity(0.3)
//        let hotColor = Color.red.opacity(0.2)
//        
//        let baseColor: Color
//        if temperature < 18 {
//            baseColor = coolColor
//        } else if temperature < 24 {
//            baseColor = warmColor
//        } else {
//            baseColor = hotColor
//        }
//        
//        return LinearGradient(
//            gradient: Gradient(colors: [baseColor, baseColor.opacity(0.1)]),
//            startPoint: .topLeading,
//            endPoint: .bottomTrailing
//        )
//    }
//}
//
//// MARK: - Main Temperature Circle Component
//struct TemperatureCircle: View {
//    @Binding var temperature: Double
//    @Binding var isEditing: Bool
//    @Binding var hvacMode: HVACMode
//    
//    @State private var rotation: Double = 0
//    @State private var previousTemperature: Double = 22.0
//    
//    let minTemperature: Double = 10
//    let maxTemperature: Double = 30
//    
//    var body: some View {
//        ZStack {
//            // Background circle
//            Circle()
//                .fill(
//                    AngularGradient(
//                        gradient: Gradient(colors: [
//                            .blue,
//                            .cyan,
//                            .green,
//                            .yellow,
//                            .orange,
//                            .red,
//                            .purple,
//                            .blue
//                        ]),
//                        center: .center,
//                        startAngle: .degrees(0),
//                        endAngle: .degrees(360)
//                    )
//                )
//                .blur(radius: 20)
//                .opacity(0.3)
//                .scaleEffect(1.1)
//            
//            // Track circle
//            Circle()
//                .stroke(
//                    LinearGradient(
//                        gradient: Gradient(colors: [
//                            .white,.gray
//                        ]),
//                        startPoint: .leading,
//                        endPoint: .trailing
//                    ),
//                    lineWidth: 44
//                )
//                .rotationEffect(.degrees(-90))
//            
//            // Progress circle
//            Circle()
//                .trim(from: 0, to: CGFloat((temperature - minTemperature) / (maxTemperature - minTemperature)))
//                .stroke(
//                    hvacMode.gradient,
//                    style: StrokeStyle(lineWidth: 40, lineCap: .round)
//                )
//                .rotationEffect(.degrees(-90))
//                .animation(.spring(response: 0.6), value: temperature)
//            
//            // Center content
//            VStack(spacing: 8) {
//                Text("\(temperature, specifier: "%.1f")°")
//                    .font(.system(size: 48, weight: .bold, design: .rounded))
//                    .foregroundColor(.primary)
//                    .contentTransition(.numericText())
//                    .animation(.spring(response: 0.5), value: temperature)
//                
//                Text(hvacMode.rawValue)
//                    .font(.caption)
//                    .foregroundColor(hvacMode.color)
//                    .padding(.horizontal, 12)
//                    .padding(.vertical, 4)
//                    .background(hvacMode.color.opacity(0.2))
//                    .cornerRadius(8)
//            }
//            
//            // Drag gesture circle
//            Circle()
//                .fill(Color.white)
//                .frame(width: 30, height: 30)
//                .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 2)
//                .overlay(
//                    Circle()
//                        .fill(hvacMode.color)
//                        .frame(width: 20, height: 20)
//                )
//                .offset(y: -110)
//                .rotationEffect(.degrees(rotation))
//                .gesture(
//                    DragGesture()
//                        .onChanged { value in
//                            withAnimation(.interactiveSpring(response: 0.3)) {
//                                isEditing = true
//                                let vector = CGVector(dx: value.location.x, dy: value.location.y)
//                                let angle = atan2(vector.dy, vector.dx) + .pi/2
//                                var degrees = angle * 180 / .pi
//                                if degrees < 0 { degrees += 360 }
//                                
//                                rotation = degrees
//                                let progress = degrees / 360
//                                temperature = minTemperature + (maxTemperature - minTemperature) * progress
//                            }
//                        }
//                        .onEnded { _ in
//                            withAnimation(.spring(response: 0.6)) {
//                                isEditing = false
//                            }
//                        }
//                )
//        }
//        .frame(width: 250, height: 250)
//        .rotationEffect(.degrees(isEditing ? 2 : 0))
//        .scaleEffect(isEditing ? 1.05 : 1.0)
//        .animation(.spring(response: 0.4), value: isEditing)
//    }
//}
//
//// MARK: - HVAC Mode
//enum HVACMode: String, CaseIterable {
//    case cooling = "Cooling"
//    case heating = "Heating"
//    case auto = "Auto"
//    case fan = "Fan Only"
//    
//    var color: Color {
//        switch self {
//        case .cooling: return .blue
//        case .heating: return .orange
//        case .auto: return .green
//        case .fan: return .cyan
//        }
//    }
//    
//    var gradient: LinearGradient {
//        LinearGradient(
//            gradient: Gradient(colors: [color, color.opacity(0.7)]),
//            startPoint: .leading,
//            endPoint: .trailing
//        )
//    }
//    
//    var icon: String {
//        switch self {
//        case .cooling: return "snowflake"
//        case .heating: return "flame"
//        case .auto: return "automatic"
//        case .fan: return "fan"
//        }
//    }
//}
//
//// MARK: - HVAC Mode Button
//struct HVACModeButton: View {
//    let mode: HVACMode
//    let isSelected: Bool
//    let action: () -> Void
//    
//    var body: some View {
//        Button(action: action) {
//            VStack(spacing: 8) {
//                Image(systemName: mode.icon)
//                    .font(.system(size: 20))
//                    .foregroundColor(isSelected ? .white : mode.color)
//                
//                Text(mode.rawValue)
//                    .font(.caption2)
//                    .foregroundColor(isSelected ? .white : .primary)
//            }
//            .frame(width: 70, height: 60)
//            .background(
//                RoundedRectangle(cornerRadius: 12)
//                    .fill(isSelected ? mode.color : Color.clear)
//                    .overlay(
//                        RoundedRectangle(cornerRadius: 12)
//                            .stroke(mode.color, lineWidth: isSelected ? 0 : 2)
//                    )
//            )
//        }
//        .buttonStyle(ScaleButtonStyle())
//    }
//}
//
//// MARK: - Supporting Components
//struct ControlRow: View {
//    let icon: String
//    let title: String
//    let value: String
//    let color: Color
//    
//    var body: some View {
//        HStack {
//            Image(systemName: icon)
//                .foregroundColor(color)
//                .frame(width: 30)
//            
//            Text(title)
//                .foregroundColor(.primary)
//            
//            Spacer()
//            
//            Text(value)
//                .foregroundColor(.secondary)
//        }
//        .font(.subheadline)
//    }
//}
//
//struct EnergySavingTipView: View {
//    var body: some View {
//        HStack(spacing: 12) {
//            Image(systemName: "leaf.fill")
//                .foregroundColor(.green)
//                .font(.title3)
//            
//            VStack(alignment: .leading, spacing: 4) {
//                Text("Energy Saving Tip")
//                    .font(.caption)
//                    .fontWeight(.semibold)
//                    .foregroundColor(.green)
//                
//                Text("Setting to 22°C can save up to 10% on cooling costs")
//                    .font(.caption2)
//                    .foregroundColor(.secondary)
//                    .fixedSize(horizontal: false, vertical: true)
//            }
//            
//            Spacer()
//        }
//        .padding()
//        .background(
//            RoundedRectangle(cornerRadius: 12)
//                .fill(Color.green.opacity(0.1))
//        )
//    }
//}
//
//struct ScaleButtonStyle: ButtonStyle {
//    func makeBody(configuration: Configuration) -> some View {
//        configuration.label
//            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
//            .animation(.easeInOut(duration: 0.2), value: configuration.isPressed)
//    }
//}
//
//struct TemperatureDetailsView: View {
//    let temperature: Double
//    
//    var body: some View {
//        NavigationView {
//            VStack(spacing: 20) {
//                Text("Current Temperature Details")
//                    .font(.headline)
//                
//                Gauge(value: temperature, in: 10...30) {
//                    Text("°C")
//                } currentValueLabel: {
//                    Text("\(temperature, specifier: "%.1f")")
//                }
//                .gaugeStyle(.accessoryCircularCapacity)
//                .scaleEffect(2)
//                .padding(40)
//                
//                Text("Ideal temperature range: 20°C - 24°C")
//                    .font(.subheadline)
//                    .foregroundColor(.secondary)
//                
//                Spacer()
//            }
//            .padding()
//            .navigationTitle("Details")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .navigationBarTrailing) {
//                    Button("Done") {
//                        // Dismiss action
//                    }
//                }
//            }
//        }
//    }
//}
//
//// MARK: - Preview
//struct ContentView_Previews4: PreviewProvider {
//    static var previews: some View {
//        ContentView4()
//    }
//}
//import SwiftUI
//
//struct ContentView4: View {
//    @State private var temperature: Double = 22.0
//    @State private var isEditing: Bool = false
//    @State private var hvacMode: HVACMode = .cooling
//    @State private var showDetails: Bool = false
//    
//    var body: some View {
//        NavigationView {
//            ZStack {
//                // Background with gradient
//                LinearGradient(
//                    gradient: Gradient(colors: [Color.blue.opacity(0.2), Color.purple.opacity(0.2)]),
//                    startPoint: .topLeading,
//                    endPoint: .bottomTrailing
//                )
//                .ignoresSafeArea()
//                
//                VStack(spacing: 30) {
//                    // Header
//                    VStack(spacing: 8) {
//                        Text("Living Room")
//                            .font(.title2)
//                            .fontWeight(.semibold)
//                        
//                        Text("Temperature Control")
//                            .font(.subheadline)
//                            .foregroundColor(.secondary)
//                    }
//                    .padding(.top)
//                    
//                    // Arch temperature control
//                    ArchTemperatureControl(
//                        temperature: $temperature,
//                        isEditing: $isEditing,
//                        hvacMode: $hvacMode
//                    )
//                    .frame(height: 300)
//                    .padding(.vertical, 20)
//                    
//                    // Temperature display
//                    VStack(spacing: 4) {
//                        Text("\(temperature, specifier: "%.1f")°C")
//                            .font(.system(size: 48, weight: .bold, design: .rounded))
//                            .foregroundColor(.primary)
//                        
//                        Text(hvacMode.rawValue)
//                            .font(.caption)
//                            .foregroundColor(hvacMode.color)
//                            .padding(.horizontal, 12)
//                            .padding(.vertical, 4)
//                            .background(hvacMode.color.opacity(0.2))
//                            .cornerRadius(8)
//                    }
//                    
//                    // HVAC mode selector
//                    HStack(spacing: 20) {
//                        ForEach(HVACMode.allCases, id: \.self) { mode in
//                            HVACModeButton(
//                                mode: mode,
//                                isSelected: hvacMode == mode,
//                                action: { hvacMode = mode }
//                            )
//                        }
//                    }
//                    .padding(.horizontal)
//                    
//                    Spacer()
//                }
//            }
//            .navigationTitle("Smart Home")
//            .navigationBarTitleDisplayMode(.inline)
//        }
//    }
//}
//
//// MARK: - Arch Temperature Control
//struct ArchTemperatureControl: View {
//    @Binding var temperature: Double
//    @Binding var isEditing: Bool
//    @Binding var hvacMode: HVACMode
//    
//    let minTemperature: Double = 10
//    let maxTemperature: Double = 30
//    let archAngle: Double = 180 // 180 degrees for semi-circle arch
//    
//    var body: some View {
//        ZStack {
//            // Background arch glow
//            Circle()
//                .trim(from: 0.0, to: 0.5)
//                .stroke(
//                    AngularGradient(
//                        gradient: Gradient(colors: [
//                            .blue,
//                            .cyan,
//                            .green,
//                            .yellow,
//                            .orange,
//                            .red,
//                            .purple,
//                            .blue
//                        ]),
//                        center: .center,
//                        startAngle: .degrees(0),
//                        endAngle: .degrees(360)
//                    ),
//                    style: StrokeStyle(lineWidth: 60, lineCap: .round)
//                )
//                .blur(radius: 20)
//                .opacity(0.3)
//                .scaleEffect(1.1)
//                .rotationEffect(.degrees(180))
//                .offset(y: 75)
//            
//            // Track arch
//            Circle()
//                .trim(from: 0.0, to: 0.5)
//                .stroke(
//                    LinearGradient(
//                        gradient: Gradient(colors: [.white, .gray]),
//                        startPoint: .leading,
//                        endPoint: .trailing
//                    ),
//                    style: StrokeStyle(lineWidth: 44, lineCap: .round)
//                )
//                .rotationEffect(.degrees(180))
//                .offset(y: 75)
//            
//            // Progress arch
//            Circle()
//                .trim(from: 0.0, to: CGFloat((temperature - minTemperature) / (maxTemperature - minTemperature)) * 0.5)
//                .stroke(
//                    hvacMode.gradient,
//                    style: StrokeStyle(lineWidth: 40, lineCap: .round)
//                )
//                .rotationEffect(.degrees(180))
//                .offset(y: 75)
//                .animation(.spring(response: 0.6), value: temperature)
//            
//            // Drag handle
//            ArchHandle(
//                temperature: $temperature,
//                isEditing: $isEditing,
//                hvacMode: $hvacMode,
//                minTemperature: minTemperature,
//                maxTemperature: maxTemperature,
//                archAngle: archAngle
//            )
//            .offset(y: 75)
//        }
//    }
//}
//
//// MARK: - Arch Handle
//struct ArchHandle: View {
//    @Binding var temperature: Double
//    @Binding var isEditing: Bool
//    @Binding var hvacMode: HVACMode
//    
//    let minTemperature: Double
//    let maxTemperature: Double
//    let archAngle: Double
//    
//    @State private var rotation: Double = 0
//    
//    var body: some View {
//        GeometryReader { geometry in
//            let radius = geometry.size.width / 2 - 20
//            let angle = rotation - 90 // Adjust for arch starting from left
//            
//            Circle()
//                .fill(Color.white)
//                .frame(width: 44, height: 44)
//                .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 3)
//                .overlay(
//                    Circle()
//                        .fill(hvacMode.color)
//                        .frame(width: 34, height: 34)
//                )
//                .overlay(
//                    Image(systemName: "chevron.up")
//                        .font(.system(size: 16, weight: .bold))
//                        .foregroundColor(.white)
//                        .rotationEffect(.degrees(90))
//                )
//                .position(
//                    x: geometry.size.width / 2 + radius * cos(angle * .pi / 180),
//                    y: geometry.size.height / 2 + radius * sin(angle * .pi / 180)
//                )
//                .gesture(
//                    DragGesture()
//                        .onChanged { value in
//                            withAnimation(.interactiveSpring(response: 0.3)) {
//                                isEditing = true
//                                
//                                let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
//                                let vector = CGVector(dx: value.location.x - center.x, dy: value.location.y - center.y)
//                                var angle = atan2(vector.dy, vector.dx) * 180 / .pi
//                                
//                                // Constrain to arch range (0 to 180 degrees from left to right)
//                                if angle < 0 { angle += 360 }
//                                if angle > 180 && angle < 270 { angle = 180 }
//                                if angle >= 270 && angle < 360 { angle = 0 }
//                                
//                                rotation = angle
//                                let progress = angle / archAngle
//                                temperature = minTemperature + (maxTemperature - minTemperature) * progress
//                            }
//                        }
//                        .onEnded { _ in
//                            withAnimation(.spring(response: 0.6)) {
//                                isEditing = false
//                            }
//                        }
//                )
//        }
//    }
//}
//
//// MARK: - HVAC Mode
//enum HVACMode: String, CaseIterable {
//    case cooling = "Cooling"
//    case heating = "Heating"
//    case auto = "Auto"
//    case fan = "Fan Only"
//    
//    var color: Color {
//        switch self {
//        case .cooling: return .blue
//        case .heating: return .orange
//        case .auto: return .green
//        case .fan: return .cyan
//        }
//    }
//    
//    var gradient: LinearGradient {
//        LinearGradient(
//            gradient: Gradient(colors: [color, color.opacity(0.7)]),
//            startPoint: .leading,
//            endPoint: .trailing
//        )
//    }
//    
//    var icon: String {
//        switch self {
//        case .cooling: return "snowflake"
//        case .heating: return "flame"
//        case .auto: return "automatic"
//        case .fan: return "fan"
//        }
//    }
//}
//
//// MARK: - HVAC Mode Button
//struct HVACModeButton: View {
//    let mode: HVACMode
//    let isSelected: Bool
//    let action: () -> Void
//    
//    var body: some View {
//        Button(action: action) {
//            VStack(spacing: 8) {
//                Image(systemName: mode.icon)
//                    .font(.system(size: 20))
//                    .foregroundColor(isSelected ? .white : mode.color)
//                
//                Text(mode.rawValue)
//                    .font(.caption2)
//                    .foregroundColor(isSelected ? .white : .primary)
//            }
//            .frame(width: 70, height: 60)
//            .background(
//                RoundedRectangle(cornerRadius: 12)
//                    .fill(isSelected ? mode.color : Color.clear)
//                    .overlay(
//                        RoundedRectangle(cornerRadius: 12)
//                            .stroke(mode.color, lineWidth: isSelected ? 0 : 2)
//                    )
//            )
//        }
//        .buttonStyle(ScaleButtonStyle())
//    }
//}
//
//// MARK: - Button Style
//struct ScaleButtonStyle: ButtonStyle {
//    func makeBody(configuration: Configuration) -> some View {
//        configuration.label
//            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
//            .animation(.easeInOut(duration: 0.2), value: configuration.isPressed)
//    }
//}
//
//// MARK: - Temperature Labels
//struct TemperatureLabels: View {
//    let minTemperature: Double
//    let maxTemperature: Double
//    
//    var body: some View {
//        HStack {
//            Text("\(Int(minTemperature))°")
//                .font(.caption)
//                .foregroundColor(.secondary)
//            
//            Spacer()
//            
//            Text("\(Int(maxTemperature))°")
//                .font(.caption)
//                .foregroundColor(.secondary)
//        }
//        .padding(.horizontal, 40)
//    }
//}
//
//// MARK: - Preview
//struct ContentView_Previews4: PreviewProvider {
//    static var previews: some View {
//        ContentView4()
//    }
//}
import SwiftUI

struct ContentView5: View {
    @State private var temperature: Double = 22.0
    @State private var isEditing: Bool = false
    @State private var hvacMode: HVACMode = .cooling
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background with gradient
                LinearGradient(
                    gradient: Gradient(colors: [Color.blue.opacity(0.2), Color.purple.opacity(0.2)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    // Header
                    VStack(spacing: 8) {
                        Text("Living Room")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text("Temperature Control")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top)
                    
                    // Arch temperature control
                    ArchTemperatureControl(
                        temperature: $temperature,
                        isEditing: $isEditing,
                        hvacMode: $hvacMode
                    )
                    .frame(height: 300)
                    .padding(.vertical, 20)
                    
                    // Temperature display
                    VStack(spacing: 4) {
                        Text("\(temperature, specifier: "%.1f")°C")
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .foregroundColor(.primary)
                            .contentTransition(.numericText())
                        
                        Text(hvacMode.rawValue)
                            .font(.caption)
                            .foregroundColor(hvacMode.color)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 4)
                            .background(hvacMode.color.opacity(0.2))
                            .cornerRadius(8)
                    }
                    
                    // HVAC mode selector
                    HStack(spacing: 20) {
                        ForEach(HVACMode.allCases, id: \.self) { mode in
                            HVACModeButton(
                                mode: mode,
                                isSelected: hvacMode == mode,
                                action: { hvacMode = mode }
                            )
                        }
                    }
                    .padding(.horizontal)
                    
                    // Temperature labels
                    HStack {
                        Text("10°")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        Text("30°")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 60)
                    
                    Spacer()
                }
            }
            .navigationTitle("Smart Home")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - Arch Shape
struct ArchShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        
        path.addArc(
            center: center,
            radius: radius,
            startAngle: .degrees(180),
            endAngle: .degrees(0),
            clockwise: false
        )
        
        return path
    }
}

// MARK: - Arch Temperature Control
struct ArchTemperatureControl: View {
    @Binding var temperature: Double
    @Binding var isEditing: Bool
    @Binding var hvacMode: HVACMode
    
    let minTemperature: Double = 0
    let maxTemperature: Double = 30
    
    var body: some View {
        ZStack {
            // Background arch glow
            ArchShape()
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: [
                            .blue,
                            .cyan,
                            .green,
                            .yellow,
                            .orange,
                            .red,
                            .purple,
                            .blue
                        ]),
                        center: .center,
                        startAngle: .degrees(0),
                        endAngle: .degrees(360)
                    ),
                    style: StrokeStyle(lineWidth: 60, lineCap: .round)
                )
                .blur(radius: 20)
                .opacity(0.3)
                .scaleEffect(1.1)
            
            // Track arch
            ArchShape()
                .stroke(
                    LinearGradient(
                        gradient: Gradient(colors: [.white.opacity(0.8), .gray.opacity(0.6)]),
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    style: StrokeStyle(lineWidth: 44, lineCap: .round)
                )
            
            // Interactive Progress Arch with Handle
            InteractiveProgressArch(
                temperature: $temperature,
                isEditing: $isEditing,
                hvacMode: $hvacMode,
                minTemperature: minTemperature,
                maxTemperature: maxTemperature
            )
        }
        .frame(width: 450, height: 325)
//        .offset(y: 37.5) // Half the height to position correctly
    }
}

// MARK: - Interactive Progress Arch
struct InteractiveProgressArch: View {
    @Binding var temperature: Double
    @Binding var isEditing: Bool
    @Binding var hvacMode: HVACMode
    
    let minTemperature: Double
    let maxTemperature: Double
    
    var progress: CGFloat {
        CGFloat((temperature - minTemperature) / (maxTemperature - minTemperature))
    }
    
    var body: some View {
        ZStack {
            // Main progress arch
            ArchShape()
                .trim(from: 0.0, to: progress)
                .stroke(
                    hvacMode.gradient,
                    style: StrokeStyle(lineWidth: 40, lineCap: .round)
                )
                .animation(.spring(response: 0.6), value: temperature)
                .animation(.spring(response: 0.4), value: hvacMode)
            
            // Invisible overlay for capturing gestures
            ArchShape()
                .stroke(Color.clear, lineWidth: 60)
                .contentShape(ArchShape())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            updateTemperatureFromLocation(value.location, isDrag: true)
                        }
                        .onEnded { _ in
                            withAnimation(.spring(response: 0.6)) {
                                isEditing = false
                            }
                        }
                )
            
            // Interactive end cap
            
        }
    }
    
    private func updateTemperatureFromLocation(_ location: CGPoint, isDrag: Bool) {
        withAnimation(isDrag ? .interactiveSpring(response: 0.3) : .spring(response: 0.5)) {
            isEditing = isDrag
            
            let center = CGPoint(x: 125, y: 125) // Center of the arch shape
            let radius: CGFloat = 100
            
            // Calculate angle from center
            let dx = location.x - center.x
            let dy = location.y - center.y
            var angle = atan2(dy, dx) * 180 / .pi
            
            // Convert to 0-180 range (arch goes from left to right)
            angle += 90
            if angle < 0 { angle += 360 }
            angle = max(0, min(180, angle))
            
            // Convert angle to temperature
            let newProgress = angle / 180
            temperature = min(maxTemperature, max(minTemperature, minTemperature + (maxTemperature - minTemperature) * newProgress))
        }
    }
    
    private func getEndCapPosition() -> CGPoint {
        let center = CGPoint(x: 125, y: 125)
        let radius: CGFloat = 100
        let angle = progress * 180 - 90 // Convert progress to angle (-90 to 90 degrees)
        let radians = angle * .pi / 180
        
        return CGPoint(
            x: center.x + radius * cos(radians),
            y: center.y + radius * sin(radians)
        )
    }
}

// MARK: - HVAC Mode
enum HVACMode: String, CaseIterable {
    case cooling = "Cooling"
    case heating = "Heating"
    case auto = "Auto"
    case fan = "Fan Only"
    
    var color: Color {
        switch self {
        case .cooling: return .blue
        case .heating: return .orange
        case .auto: return .green
        case .fan: return .cyan
        }
    }
    
    var gradient: LinearGradient {
        LinearGradient(
            gradient: Gradient(colors: [color, color.opacity(0.7)]),
            startPoint: .leading,
            endPoint: .trailing
        )
    }
    
    var icon: String {
        switch self {
        case .cooling: return "snowflake"
        case .heating: return "flame"
        case .auto: return "automatic"
        case .fan: return "fan"
        }
    }
}

// MARK: - HVAC Mode Button
struct HVACModeButton: View {
    let mode: HVACMode
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: mode.icon)
                    .font(.system(size: 20))
                    .foregroundColor(isSelected ? .white : mode.color)
                
                Text(mode.rawValue)
                    .font(.caption2)
                    .foregroundColor(isSelected ? .white : .primary)
            }
            .frame(width: 70, height: 60)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? mode.color : Color.clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(mode.color, lineWidth: isSelected ? 0 : 2)
                    )
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Button Style
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.2), value: configuration.isPressed)
    }
}

// MARK: - Preview
struct ContentView_Previews5: PreviewProvider {
    static var previews: some View {
        ContentView5()
    }
}
