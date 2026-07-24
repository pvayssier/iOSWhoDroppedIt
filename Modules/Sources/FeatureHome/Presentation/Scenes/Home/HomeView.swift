import SwiftUI
import DesignSystem

public struct HomeView: View {
    @Bindable var viewModel: HomeViewModel
    let coordinator: HomeCoordinator

    @State private var showsNicknameSheet: Bool = false
    @State private var showsRulesSheet: Bool = false

    public init(viewModel: HomeViewModel, coordinator: HomeCoordinator) {
        self.viewModel = viewModel
        self.coordinator = coordinator
    }

    public var body: some View {
        ZStack {
            DSColors.background.ignoresSafeArea()
            DSNeonAmbience(intensity: 0.9)

            VStack(spacing: 0) {
                topBar
                ScrollView {
                    VStack(alignment: .leading, spacing: DSSpacing.xl) {
                        greeting
//                        statStrip
                        ctaStack
                    }
                    .padding(.horizontal, DSSpacing.screenHorizontal)
                    .padding(.top, DSSpacing.xl)
                    .padding(.bottom, 120)
                }
            }

//            VStack {
//                Spacer()
//                HomeFriendsBand()
//                    .padding(.horizontal, DSSpacing.screenHorizontal)
//                    .padding(.bottom, DSSpacing.xl)
//            }
        }
        .navigationBarHidden(true)
        .navigationDestination(for: HomeRoute.self) { route in
            switch route {
            case .joinRoom:
                JoinRoomView(viewModel: viewModel, coordinator: coordinator)
            }
        }
        .sheet(isPresented: $showsNicknameSheet) {
            HomeNicknameSheet(viewModel: viewModel)
                .presentationDetents(nicknameSheetDetents)
        }
        .sheet(isPresented: $showsRulesSheet) {
            RulesView()
        }
    }

    /// La sheet profil accueille le sélecteur de thème (+ un toggle Dev/Prod en
    /// DEBUG) → hauteur ajustée en conséquence.
    private var nicknameSheetDetents: Set<PresentationDetent> {
        #if DEBUG
        [.height(500)]
        #else
        [.height(360)]
        #endif
    }

    // MARK: - Inline sections (trop courtes pour mériter un Component)

    private var topBar: some View {
        HStack {
            DSWordmark(size: 20)
            Spacer()
            DSGlassIconButton(systemImage: "person.fill") {
                showsNicknameSheet = true
            }
        }
        .padding(.horizontal, DSSpacing.screenHorizontal)
        .padding(.top, DSSpacing.s)
    }

    private var greeting: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xs) {
            Button { showsNicknameSheet = true } label: {
                HStack(spacing: 4) {
                    Text("Bonsoir, \(viewModel.sanitizedNickname)")
                        .font(DSTypography.displaySmall)
                        .foregroundStyle(DSColors.textMuted)
                    Image(systemName: "pencil")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(DSColors.textFaint)
                }
            }
            .buttonStyle(.plain)

            (Text("Prêt à\n") + Text("bluffer?").foregroundColor(DSColors.primary))
                .font(DSTypography.displayHero)
                .foregroundStyle(DSColors.text)
                .lineSpacing(-4)
                .tracking(-1)
        }
    }

    private var statStrip: some View {
        HStack(spacing: DSSpacing.s) {
            HomeStatCard(value: "47", label: "Parties")
            HomeStatCard(value: "62%", label: "Win rate")
            HomeStatCard(value: "4", label: "Streak")
        }
    }

    private var ctaStack: some View {
        VStack(spacing: DSSpacing.s) {
            // Créer
            Button {
                coordinator.onCreateRoom?(viewModel.sanitizedNickname)
            } label: {
                HomeCTACard(
                    title: "Créer une room",
                    subtitle: "Tu mènes la danse",
                    iconName: "plus",
                    background: DSColors.primary,
                    foreground: .white,
                    iconBackground: Color.white.opacity(0.18)
                )
            }
            .disabled(!viewModel.canCreate)
            .opacity(viewModel.canCreate ? 1 : 0.5)

            // Rejoindre
            Button { coordinator.showJoinRoom() } label: {
                HomeCTACard(
                    title: "Rejoindre",
                    subtitle: "Avec un code à 6 chiffres",
                    iconName: "arrow.right",
                    background: DSColors.surface,
                    foreground: DSColors.text,
                    iconBackground: DSColors.secondary,
                    iconForeground: DSColors.text,
                    strokeColor: DSColors.stroke
                )
            }

            // Règles (ghost)
            Button { showsRulesSheet = true } label: {
                HStack(spacing: DSSpacing.s) {
                    Image(systemName: "questionmark.circle")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(DSColors.primary)
                        .frame(width: 36, height: 36)
                        .background(DSColors.accent.opacity(0.4), in: RoundedRectangle(cornerRadius: 12))
                    Text("Règles du jeu").font(DSTypography.displayBody)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(DSColors.textFaint)
                }
                .foregroundStyle(DSColors.text)
                .padding(.horizontal, DSSpacing.l)
                .frame(height: 64)
                .overlay(
                    RoundedRectangle(cornerRadius: DSRadius.button)
                        .stroke(DSColors.stroke, lineWidth: 1.5)
                )
            }
        }
    }
}
