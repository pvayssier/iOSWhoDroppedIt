import SwiftUI
import DesignSystem

public struct AddTrackView: View {
    @State private var viewModel: SearchViewModel
    let onConfirmed: () -> Void

    public init(roomCode: String, onConfirmed: @escaping () -> Void) {
        self._viewModel = State(initialValue: SearchViewModel(roomCode: roomCode))
        self.onConfirmed = onConfirmed
    }

    /// Raccourcis de recherche : des artistes plutôt que des genres — un nom
    /// d'artiste renvoie des titres identifiables tout de suite, là où un genre
    /// remontait souvent des morceaux inconnus qui cassaient le jeu.
    private let chips = ["Daft Punk", "Billie Eilish", "The Weeknd", "AC/DC"]

    public var body: some View {
        ZStack {
            DSColors.background.ignoresSafeArea()

            VStack(spacing: 0) {
                header
                ScrollView {
                    VStack(alignment: .leading, spacing: DSSpacing.m) {
                        AddTrackSearchBar(query: $viewModel.query)
                        AddTrackSuggestionChips(suggestions: chips) { suggestion in
                            viewModel.query = suggestion
                        }
                        if viewModel.selectedTrackId != nil {
                            AddTrackSelectionBanner()
                        }
                        resultsContent
                    }
                    .padding(.horizontal, DSSpacing.screenHorizontal)
                    .padding(.vertical, DSSpacing.m)
                    .padding(.bottom, 100)
                }
            }

            if viewModel.selectedTrackId != nil {
                VStack {
                    Spacer()
                    DSPrimaryButton(
                        "Valider ce son",
                        isLoading: viewModel.isSubmittingTrack
                    ) {
                        Task {
                            if await viewModel.confirmSelection() {
                                onConfirmed()
                            }
                        }
                    }
                    .padding(.horizontal, DSSpacing.screenHorizontal)
                    .padding(.bottom, DSSpacing.xl)
                }
            }
        }
        .navigationBarHidden(true)
        .alert("Erreur", isPresented: errorBinding) {
            Button("OK") { viewModel.clearError() }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.clearError() } }
        )
    }

    // MARK: - Inline

    private var header: some View {
        HStack {
            DSGlassIconButton(systemImage: "chevron.left") { onConfirmed() }
            Spacer()
            VStack(spacing: 2) {
                DSEyebrow("Ajoute ton son")
                Text(viewModel.roomCode)
                    .font(DSTypography.monoSmall)
                    .foregroundStyle(DSColors.text)
            }
            Spacer()
            Color.clear.frame(width: 44, height: 44)
        }
        .padding(.horizontal, DSSpacing.screenHorizontal)
        .padding(.top, DSSpacing.s)
    }

    @ViewBuilder
    private var resultsContent: some View {
        if viewModel.isLoading {
            ProgressView()
                .padding(.top, DSSpacing.l)
                .frame(maxWidth: .infinity)
        } else if let searchError = viewModel.searchErrorMessage {
            // En ligne et non bloquant : la recherche part toute seule en
            // tapant, une alerte modale par échec serait insupportable.
            emptyState(searchError)
        } else if viewModel.results.isEmpty && !viewModel.query.isEmpty {
            emptyState("Aucun résultat. Essaye un autre terme.")
        } else {
            LazyVStack(spacing: 0) {
                ForEach(viewModel.results) { track in
                    AddTrackResultRow(
                        track: track,
                        isSelected: track.id == viewModel.selectedTrackId,
                        hasSelection: viewModel.selectedTrackId != nil,
                        isTaken: viewModel.isTaken(track)
                    ) {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            viewModel.toggleSelection(track.id)
                        }
                    }
                }
            }
        }
    }

    private func emptyState(_ message: String) -> some View {
        Text(message)
            .font(DSTypography.bodySmall)
            .foregroundStyle(DSColors.textMuted)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.top, DSSpacing.l)
    }
}
