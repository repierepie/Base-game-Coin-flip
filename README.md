# Base-game-Coin-flip
Coin flip on Base
Caractéristiques du jeu :
🎲 Gameplay

Les joueurs parient de l'ETH sur pile (0) ou face (1)
Si victoire : gain de 2x la mise (moins 2% de frais)
Si défaite : perte de la mise

📊 Fonctionnalités

Statistiques des joueurs (victoires, défaites, taux de réussite)
Historique de toutes les parties
Limites de mise configurables (min/max)
Système de frais de maison (house edge)

🔧 Fonctions principales

play(uint8 _choice) : Jouer une partie (0=pile, 1=face)
getPlayerStats(address) : Voir ses statistiques
getGame(uint256) : Détails d'une partie
getContractBalance() : Solde du contrat

⚠️ Note importante : La génération aléatoire utilise block.prevrandao. Pour une production sérieuse, il faudrait utiliser Chainlink VRF pour un vrai aléatoire sécurisé.
Pour déployer sur Base :

Compiler avec Solidity 0.8.20+
Déployer via Remix, Hardhat ou Foundry
Alimenter le contrat avec fundContract()
Les joueurs peuvent commencer à jouer !
