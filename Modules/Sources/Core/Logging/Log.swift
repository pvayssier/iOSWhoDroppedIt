import Foundation
import OSLog

/// Façade autour de `os.Logger` — permet de centraliser le sous-système
/// et les catégories utilisées dans toute l'app.
///
/// Avantages d'OSLog vs print() :
///   - Visible dans Console.app avec filtres
///   - Niveaux respectés (debug n'apparaît qu'en debug build)
///   - Performance native, pas de string interpolation si désactivé
public enum Log {
    private static let subsystem = "com.whodroppedit.ios"

    public static let app = Logger(subsystem: subsystem, category: "App")
    public static let network = Logger(subsystem: subsystem, category: "Network")
    public static let socket = Logger(subsystem: subsystem, category: "Socket")
    public static let room = Logger(subsystem: subsystem, category: "Room")
    public static let game = Logger(subsystem: subsystem, category: "Game")
    public static let music = Logger(subsystem: subsystem, category: "Music")
}
