import SwiftUI
import FeatureHome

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
