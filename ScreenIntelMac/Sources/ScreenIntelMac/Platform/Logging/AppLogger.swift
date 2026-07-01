import os

/// A thin `os.Logger` wrapper providing one subsystem-scoped logger per
/// feature area, so log output is filterable in Console.app.
enum AppLogger {
    private static let subsystem = "com.screenintel.mac"

    static let capture = Logger(subsystem: subsystem, category: "Capture")
    static let ocr = Logger(subsystem: subsystem, category: "OCR")
    static let translate = Logger(subsystem: subsystem, category: "Translate")
    static let search = Logger(subsystem: subsystem, category: "Search")
    static let history = Logger(subsystem: subsystem, category: "History")
    static let settings = Logger(subsystem: subsystem, category: "Settings")
    static let permissions = Logger(subsystem: subsystem, category: "Permissions")
    static let shortcuts = Logger(subsystem: subsystem, category: "Shortcuts")
    static let app = Logger(subsystem: subsystem, category: "App")
}
