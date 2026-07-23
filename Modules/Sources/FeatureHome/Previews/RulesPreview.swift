import SwiftUI
import FeatureHome

// RulesView est autonome (aucune dépendance) → preview directe.
// Bascule l'aperçu Xcode en Light/Dark pour valider l'adaptation des couleurs.

#Preview("Rules — Dark") {
    Color.clear.sheet(isPresented: .constant(true)) {
        RulesView()
    }
    .preferredColorScheme(.dark)
}

#Preview("Rules — Light") {
    Color.clear.sheet(isPresented: .constant(true)) {
        RulesView()
    }
    .preferredColorScheme(.light)
}
