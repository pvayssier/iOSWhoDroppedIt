import Foundation
import OSLog

public enum Log {
    private static let subsystem = "com.whodroppedit.ios"

    public static let app = Logger(subsystem: subsystem, category: "App")
    public static let network = Logger(subsystem: subsystem, category: "Network")
    public static let socket = Logger(subsystem: subsystem, category: "Socket")
    public static let room = Logger(subsystem: subsystem, category: "Room")
    public static let game = Logger(subsystem: subsystem, category: "Game")
    public static let music = Logger(subsystem: subsystem, category: "Music")
}
