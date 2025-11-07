// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title CoinFlipGame
 * @dev Jeu de pile ou face sur Base blockchain
 * Les joueurs parient sur pile (0) ou face (1)
 */
contract CoinFlipGame {
    address public owner;
    uint256 public minBet;
    uint256 public maxBet;
    uint256 public houseEdge; // en pourcentage (ex: 2 = 2%)
    
    struct Game {
        address player;
        uint256 amount;
        uint8 choice; // 0 = pile, 1 = face
        bool resolved;
        bool won;
        uint256 timestamp;
    }
    
    mapping(uint256 => Game) public games;
    uint256 public gameCounter;
    
    mapping(address => uint256) public playerWins;
    mapping(address => uint256) public playerLosses;
    mapping(address => uint256) public playerTotalWinnings;
    
    event GameCreated(uint256 indexed gameId, address indexed player, uint256 amount, uint8 choice);
    event GameResolved(uint256 indexed gameId, address indexed player, bool won, uint256 payout, uint8 result);
    event MinBetUpdated(uint256 newMinBet);
    event MaxBetUpdated(uint256 newMaxBet);
    
    constructor() {
        owner = msg.sender;
        minBet = 0.001 ether;
        maxBet = 1 ether;
        houseEdge = 2;
    }
    
    modifier onlyOwner() {
        require(msg.sender == owner, "Pas le proprietaire");
        _;
    }
    
    /**
     * @dev Jouer une partie de pile ou face
     * @param _choice 0 pour pile, 1 pour face
     */
    function play(uint8 _choice) external payable {
        require(msg.value >= minBet, "Mise trop petite");
        require(msg.value <= maxBet, "Mise trop grande");
        require(_choice == 0 || _choice == 1, "Choix invalide (0=pile, 1=face)");
        require(address(this).balance >= msg.value * 2, "Fonds insuffisants dans le contrat");
        
        uint256 gameId = gameCounter++;
        
        // Génération pseudo-aléatoire (Note: pour production, utilisez Chainlink VRF)
        uint8 result = uint8(uint256(keccak256(abi.encodePacked(
            block.timestamp,
            block.prevrandao,
            msg.sender,
            gameId
        ))) % 2);
        
        bool won = (result == _choice);
        uint256 payout = 0;
        
        if (won) {
            // Calcul du gain avec house edge
            uint256 winAmount = msg.value * 2;
            uint256 fee = (winAmount * houseEdge) / 100;
            payout = winAmount - fee;
            
            playerWins[msg.sender]++;
            playerTotalWinnings[msg.sender] += payout;
            
            // Transfert des gains
            payable(msg.sender).transfer(payout);
        } else {
            playerLosses[msg.sender]++;
        }
        
        // Enregistrement de la partie
        games[gameId] = Game({
            player: msg.sender,
            amount: msg.value,
            choice: _choice,
            resolved: true,
            won: won,
            timestamp: block.timestamp
        });
        
        emit GameCreated(gameId, msg.sender, msg.value, _choice);
        emit GameResolved(gameId, msg.sender, won, payout, result);
    }
    
    /**
     * @dev Obtenir les statistiques d'un joueur
     */
    function getPlayerStats(address _player) external view returns (
        uint256 wins,
        uint256 losses,
        uint256 totalWinnings,
        uint256 winRate
    ) {
        wins = playerWins[_player];
        losses = playerLosses[_player];
        totalWinnings = playerTotalWinnings[_player];
        
        uint256 totalGames = wins + losses;
        winRate = totalGames > 0 ? (wins * 100) / totalGames : 0;
    }
    
    /**
     * @dev Obtenir les détails d'une partie
     */
    function getGame(uint256 _gameId) external view returns (
        address player,
        uint256 amount,
        uint8 choice,
        bool resolved,
        bool won,
        uint256 timestamp
    ) {
        Game memory game = games[_gameId];
        return (
            game.player,
            game.amount,
            game.choice,
            game.resolved,
            game.won,
            game.timestamp
        );
    }
    
    /**
     * @dev Mettre à jour la mise minimale
     */
    function setMinBet(uint256 _minBet) external onlyOwner {
        minBet = _minBet;
        emit MinBetUpdated(_minBet);
    }
    
    /**
     * @dev Mettre à jour la mise maximale
     */
    function setMaxBet(uint256 _maxBet) external onlyOwner {
        maxBet = _maxBet;
        emit MaxBetUpdated(_maxBet);
    }
    
    /**
     * @dev Alimenter le contrat en ETH
     */
    function fundContract() external payable onlyOwner {
        require(msg.value > 0, "Montant invalide");
    }
    
    /**
     * @dev Retirer les fonds du contrat
     */
    function withdraw(uint256 _amount) external onlyOwner {
        require(_amount <= address(this).balance, "Solde insuffisant");
        payable(owner).transfer(_amount);
    }
    
    /**
     * @dev Obtenir le solde du contrat
     */
    function getContractBalance() external view returns (uint256) {
        return address(this).balance;
    }
    
    /**
     * @dev Transférer la propriété
     */
    function transferOwnership(address _newOwner) external onlyOwner {
        require(_newOwner != address(0), "Adresse invalide");
        owner = _newOwner;
    }
    
    // Permettre au contrat de recevoir de l'ETH
    receive() external payable {}
}
