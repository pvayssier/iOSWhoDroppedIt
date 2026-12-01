import Foundation

struct Rule: Identifiable {
    let id = UUID()
    let step: Int
    let icon: String
    let title: String
    let bullets: [String]

    static let all: [Rule] = [
        Rule(
            step: 1,
            icon: "headphones",
            title: "Prépare ton Drop\n(en secret)",
            bullets: [
                "Rejoins la room grâce au code d'invitation partagé par le Host.",
                "Cherche et ajoute tes musiques sans que personne ne le voie. Garde ta poker face."
            ]
        ),
        Rule(
            step: 2,
            icon: "flame.fill",
            title: "Le son tourne",
            bullets: [
                "Le Host lance la partie.",
                "Un extrait de 30 secondes, choisi parmi les sons des joueurs, est diffusé de manière totalement anonyme."
            ]
        ),
        Rule(
            step: 3,
            icon: "target",
            title: "Démasque tes potes",
            bullets: [
                "Qui a bien pu mettre ce morceau ?",
                "Pendant que le chrono tourne, tape sur l'avatar du joueur que tu soupçonnes. "
                    + "Tu peux changer ton vote jusqu'à la dernière seconde !"
            ]
        ),
        Rule(
            step: 4,
            icon: "trophy.fill",
            title: "Révélation & Scores",
            bullets: [
                "Le temps est écoulé : la carte se retourne et révèle le vrai coupable.",
                "Démasque les bons joueurs pour marquer un maximum de points et rafler la soirée."
            ]
        )
    ]
}
