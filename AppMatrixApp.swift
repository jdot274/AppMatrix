import SwiftUI
import AppKit

// MARK: - Main App
@main
struct AppMatrixApp: App {
    @StateObject private var appScanner = AppScanner()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appScanner)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1200, height: 800)
    }
}

// MARK: - App Model
struct InstalledApp: Identifiable, Codable {
    let id = UUID()
    let name: String
    let bundleIdentifier: String
    let path: String
    let icon: Data?
    var selectedCapabilities: Set<AppCapability> = []
    
    enum CodingKeys: String, CodingKey {
        case name, bundleIdentifier, path, icon, selectedCapabilities
    }
}

// MARK: - App Capabilities
enum AppCapability: String, Codable, CaseIterable, Identifiable {
    case codeGeneration = "Code Generation"
    case uiDesign = "UI/UX Design"
    case iconCreation = "Icon Creation"
    case imageEditing = "Image Editing"
    case codeEditing = "Code Editing"
    case building = "Building/Compiling"
    case testing = "Testing"
    case debugging = "Debugging"
    case versionControl = "Version Control"
    case deployment = "Deployment"
    case documentation = "Documentation"
    case collaboration = "Collaboration"
    case apiTesting = "API Testing"
    case database = "Database"
    case terminal = "Terminal"
    case aiAssistant = "AI Assistant"
    case designSystem = "Design System"
    case prototyping = "Prototyping"
    case animation = "Animation"
    case shaderDev = "Shader Development"
    case spatialComputing = "Spatial Computing"
    case mlTraining = "ML Training"
    case dataVisualization = "Data Visualization"
    case notes = "Note Taking"
    case projectManagement = "Project Management"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .codeGeneration: return "chevron.left.forwardslash.chevron.right"
        case .uiDesign: return "paintbrush"
        case .iconCreation: return "app.fill"
        case .imageEditing: return "photo"
        case .codeEditing: return "curlybraces"
        case .building: return "hammer.fill"
        case .testing: return "checkmark.circle"
        case .debugging: return "ladybug"
        case .versionControl: return "arrow.triangle.branch"
        case .deployment: return "arrow.up.circle.fill"
        case .documentation: return "doc.text"
        case .collaboration: return "person.2"
        case .apiTesting: return "network"
        case .database: return "cylinder.fill"
        case .terminal: return "terminal"
        case .aiAssistant: return "brain"
        case .designSystem: return "square.grid.3x3"
        case .prototyping: return "slider.horizontal.3"
        case .animation: return "play.circle"
        case .shaderDev: return "wand.and.stars"
        case .spatialComputing: return "visionpro"
        case .mlTraining: return "chart.bar.xaxis"
        case .dataVisualization: return "chart.line.uptrend.xyaxis"
        case .notes: return "note.text"
        case .projectManagement: return "list.clipboard"
        }
    }
    
    var color: Color {
        switch self {
        case .codeGeneration, .codeEditing: return .blue
        case .uiDesign, .iconCreation, .imageEditing: return .purple
        case .building, .testing, .debugging: return .orange
        case .versionControl, .deployment: return .green
        case .documentation, .notes: return .gray
        case .collaboration, .projectManagement: return .pink
        case .aiAssistant: return .indigo
        case .terminal, .database: return .cyan
        default: return .secondary
        }
    }
}

// MARK: - App Scanner
class AppScanner: ObservableObject {
    @Published var apps: [InstalledApp] = []
    @Published var isScanning = false
    @Published var searchText = ""
    @Published var filterCapability: AppCapability?
    
    var filteredApps: [InstalledApp] {
        var result = apps
        
        if !searchText.isEmpty {
            result = result.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
        
        if let filter = filterCapability {
            result = result.filter { $0.selectedCapabilities.contains(filter) }
        }
        
        return result.sorted { $0.name < $1.name }
    }
    
    init() {
        loadFromCache()
    }
    
    func scanApplications() {
        isScanning = true
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            var foundApps: [InstalledApp] = []
            
            let applicationsPaths = [
                "/Applications",
                "\(NSHomeDirectory())/Applications"
            ]
            
            for path in applicationsPaths {
                guard let enumerator = FileManager.default.enumerator(atPath: path) else { continue }
                
                for case let file as String in enumerator {
                    if file.hasSuffix(".app") {
                        let fullPath = "\(path)/\(file)"
                        
                        if let bundle = Bundle(path: fullPath),
                           let name = bundle.infoDictionary?["CFBundleName"] as? String,
                           let bundleID = bundle.bundleIdentifier {
                            
                            // Get app icon
                            let iconData = NSWorkspace.shared.icon(forFile: fullPath).tiffRepresentation
                            
                            let app = InstalledApp(
                                name: name,
                                bundleIdentifier: bundleID,
                                path: fullPath,
                                icon: iconData,
                                selectedCapabilities: []
                            )
                            
                            foundApps.append(app)
                        }
                        
                        // Don't traverse into .app bundles
                        enumerator.skipDescendants()
                    }
                }
            }
            
            DispatchQueue.main.async {
                self?.apps = foundApps.sorted { $0.name < $1.name }
                self?.isScanning = false
                self?.saveToCache()
            }
        }
    }
    
    func toggleCapability(_ capability: AppCapability, for app: InstalledApp) {
        guard let index = apps.firstIndex(where: { $0.id == app.id }) else { return }
        
        if apps[index].selectedCapabilities.contains(capability) {
            apps[index].selectedCapabilities.remove(capability)
        } else {
            apps[index].selectedCapabilities.insert(capability)
        }
        
        saveToCache()
    }
    
    func exportMCPManifest() -> String {
        var manifest = """
        {
          "name": "AppMatrix MCP Server",
          "version": "1.0.0",
          "apps": [
        
        """
        
        for (index, app) in apps.enumerated() {
            let capabilities = app.selectedCapabilities.map { capability in "\"\(capability.rawValue)\"" }.joined(separator: ", ")
            manifest += """
                {
                  "name": "\(app.name)",
                  "bundle_id": "\(app.bundleIdentifier)",
                  "path": "\(app.path)",
                  "capabilities": [\(capabilities)]
                }
            """
            
            if index < apps.count - 1 {
                manifest += ","
            }
            
            manifest += "\n"
        }
        
        manifest += """
          ]
        }
        """
        
        return manifest
    }
    
    // MARK: - Persistence
    private var cacheURL: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("AppMatrix")
            .appendingPathComponent("apps.json")
    }
    
    private func saveToCache() {
        do {
            let directory = cacheURL.deletingLastPathComponent()
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            
            let data = try JSONEncoder().encode(apps)
            try data.write(to: cacheURL)
        } catch {
            print("Failed to save: \\(error)")
        }
    }
    
    private func loadFromCache() {
        do {
            let data = try Data(contentsOf: cacheURL)
            apps = try JSONDecoder().decode([InstalledApp].self, from: data)
        } catch {
            print("No cache found, will scan fresh")
        }
    }
}

// MARK: - Main View
struct ContentView: View {
    @EnvironmentObject var scanner: AppScanner
    @State private var selectedApp: InstalledApp?
    @State private var showExportSheet = false
    @State private var exportedManifest = ""
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [
                    Color(red: 0.1, green: 0.1, blue: 0.15),
                    Color(red: 0.15, green: 0.1, blue: 0.2)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HeaderView(
                    onScan: { scanner.scanApplications() },
                    onExport: {
                        exportedManifest = scanner.exportMCPManifest()
                        showExportSheet = true
                    }
                )
                
                // Search and filter
                SearchFilterBar()
                    .environmentObject(scanner)
                
                Divider()
                    .background(Color.white.opacity(0.1))
                
                // Main content
                HSplitView {
                    // App list
                    AppListView(selectedApp: $selectedApp)
                        .frame(minWidth: 300)
                    
                    Divider()
                        .background(Color.white.opacity(0.1))
                    
                    // Capability selector
                    if let app = selectedApp {
                        CapabilityView(app: app)
                            .frame(minWidth: 400)
                    } else {
                        EmptyStateView()
                    }
                }
            }
        }
        .sheet(isPresented: $showExportSheet) {
            ExportSheet(manifest: exportedManifest)
        }
        .onAppear {
            if scanner.apps.isEmpty {
                scanner.scanApplications()
            }
        }
    }
}

// MARK: - Header View
struct HeaderView: View {
    let onScan: () -> Void
    let onExport: () -> Void
    
    var body: some View {
        HStack {
            // Title
            VStack(alignment: .leading, spacing: 4) {
                Text("AppMatrix")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text("Map capabilities to your installed apps")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
            }
            
            Spacer()
            
            // Actions
            HStack(spacing: 12) {
                Button(action: onScan) {
                    Label("Scan Apps", systemImage: "arrow.clockwise")
                        .font(.system(size: 14, weight: .medium))
                }
                .buttonStyle(GlassButtonStyle(color: .blue))
                
                Button(action: onExport) {
                    Label("Export MCP", systemImage: "square.and.arrow.up")
                        .font(.system(size: 14, weight: .medium))
                }
                .buttonStyle(GlassButtonStyle(color: .green))
            }
        }
        .padding()
        .background(.ultraThinMaterial)
    }
}

// MARK: - Search Filter Bar
struct SearchFilterBar: View {
    @EnvironmentObject var scanner: AppScanner
    
    var body: some View {
        HStack {
            // Search
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.white.opacity(0.5))
                
                TextField("Search apps...", text: $scanner.searchText)
                    .textFieldStyle(.plain)
                    .foregroundColor(.white)
                
                if !scanner.searchText.isEmpty {
                    Button(action: { scanner.searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.white.opacity(0.5))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(8)
            .background(Color.white.opacity(0.1))
            .cornerRadius(8)
            
            // Filter by capability
            Menu {
                Button("All Apps") {
                    scanner.filterCapability = nil
                }
                
                Divider()
                
                ForEach(AppCapability.allCases) { capability in
                    Button(action: {
                        scanner.filterCapability = capability
                    }) {
                        Label(capability.rawValue, systemImage: capability.icon)
                    }
                }
            } label: {
                HStack {
                    Image(systemName: "line.3.horizontal.decrease.circle")
                    Text(scanner.filterCapability?.rawValue ?? "Filter")
                }
                .font(.system(size: 14, weight: .medium))
            }
            .buttonStyle(GlassButtonStyle(color: .purple))
            
            // Stats
            Text("\\(scanner.filteredApps.count) apps")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.white.opacity(0.6))
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(Color.black.opacity(0.2))
    }
}

// MARK: - App List View
struct AppListView: View {
    @EnvironmentObject var scanner: AppScanner
    @Binding var selectedApp: InstalledApp?
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 1) {
                ForEach(scanner.filteredApps) { app in
                    AppRow(
                        app: app,
                        isSelected: selectedApp?.id == app.id
                    )
                    .onTapGesture {
                        selectedApp = app
                    }
                }
            }
        }
        .background(Color.black.opacity(0.2))
    }
}

// MARK: - App Row
struct AppRow: View {
    let app: InstalledApp
    let isSelected: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            // App icon
            if let iconData = app.icon,
               let nsImage = NSImage(data: iconData) {
                Image(nsImage: nsImage)
                    .resizable()
                    .frame(width: 32, height: 32)
                    .cornerRadius(8)
            } else {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 32, height: 32)
                    .overlay(
                        Image(systemName: "app")
                            .foregroundColor(.white.opacity(0.5))
                    )
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(app.name)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                
                Text("\\(app.selectedCapabilities.count) capabilities")
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.5))
            }
            
            Spacer()
            
            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.blue)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(isSelected ? Color.blue.opacity(0.2) : Color.clear)
        .contentShape(Rectangle())
    }
}

// MARK: - Capability View
struct CapabilityView: View {
    @EnvironmentObject var scanner: AppScanner
    let app: InstalledApp
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // App header
                HStack(spacing: 16) {
                    if let iconData = app.icon,
                       let nsImage = NSImage(data: iconData) {
                        Image(nsImage: nsImage)
                            .resizable()
                            .frame(width: 64, height: 64)
                            .cornerRadius(12)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(app.name)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text(app.bundleIdentifier)
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    
                    Spacer()
                }
                .padding()
                .background(Color.white.opacity(0.05))
                .cornerRadius(12)
                
                // Capabilities grid
                Text("Select Capabilities")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 12) {
                    ForEach(AppCapability.allCases) { capability in
                        CapabilityCard(
                            capability: capability,
                            isSelected: app.selectedCapabilities.contains(capability),
                            onToggle: {
                                scanner.toggleCapability(capability, for: app)
                            }
                        )
                    }
                }
            }
            .padding()
        }
        .background(Color.black.opacity(0.2))
    }
}

// MARK: - Capability Card
struct CapabilityCard: View {
    let capability: AppCapability
    let isSelected: Bool
    let onToggle: () -> Void
    
    var body: some View {
        Button(action: onToggle) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: capability.icon)
                        .font(.system(size: 20))
                        .foregroundColor(capability.color)
                    
                    Spacer()
                    
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                    }
                }
                
                Text(capability.rawValue)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(12)
            .background(isSelected ?
                        capability.color.opacity(0.2) :
                        Color.white.opacity(0.05)
            )
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(
                        isSelected ? capability.color : Color.clear,
                        lineWidth: 2
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Empty State
struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "arrow.left")
                .font(.system(size: 48))
                .foregroundColor(.white.opacity(0.3))
            
            Text("Select an app to map capabilities")
                .font(.title3)
                .foregroundColor(.white.opacity(0.5))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.opacity(0.2))
    }
}

// MARK: - Export Sheet
struct ExportSheet: View {
    @Environment(\.dismiss) var dismiss
    let manifest: String
    @State private var copied = false
    
    var body: some View {
        VStack(spacing: 20) {
            Text("MCP Manifest")
                .font(.title)
                .fontWeight(.bold)
            
            ScrollView {
                Text(manifest)
                    .font(.system(.body, design: .monospaced))
                    .textSelection(.enabled)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.black.opacity(0.2))
                    .cornerRadius(8)
            }
            .frame(height: 400)
            
            HStack {
                Button("Copy to Clipboard") {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(manifest, forType: .string)
                    copied = true
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        copied = false
                    }
                }
                .buttonStyle(.borderedProminent)
                
                if copied {
                    Text("✓ Copied!")
                        .foregroundColor(.green)
                }
                
                Spacer()
                
                Button("Save to File") {
                    let panel = NSSavePanel()
                    panel.nameFieldStringValue = "appmatrix-manifest.json"
                    panel.allowedContentTypes = [.json]
                    
                    if panel.runModal() == .OK, let url = panel.url {
                        try? manifest.write(to: url, atomically: true, encoding: .utf8)
                    }
                }
                .buttonStyle(.bordered)
                
                Button("Close") {
                    dismiss()
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(30)
        .frame(width: 600)
    }
}

// MARK: - Glass Button Style
struct GlassButtonStyle: ButtonStyle {
    let color: Color
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(color.opacity(configuration.isPressed ? 0.3 : 0.2))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(color.opacity(0.5), lineWidth: 1)
            )
            .foregroundColor(.white)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
    }
}
