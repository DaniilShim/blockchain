// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title RockPaperScissors
 * @dev Simple Rock-Paper-Scissors game against the house
 */
contract RockPaperScissors {
    enum Choice { None, Rock, Paper, Scissors }
    enum Result { None, Win, Lose, Draw }
    
    struct Game {
        address player;
        Choice playerChoice;
        Choice houseChoice;
        Result result;
        uint256 timestamp;
    }
    
    Game[] public gameHistory;
    mapping(address => uint256[]) public playerGames;
    
    event GamePlayed(
        uint256 indexed gameId,
        address indexed player,
        Choice playerChoice,
        Choice houseChoice,
        Result result
    );
    
    /**
     * @dev Play a game of Rock-Paper-Scissors
     */
    function play(Choice _playerChoice) external returns (Result) {
        require(_playerChoice != Choice.None, "Invalid choice");
        
        // Generate pseudo-random house choice
        Choice houseChoice = Choice(
            (uint256(keccak256(abi.encodePacked(block.timestamp, block.prevrandao, msg.sender))) % 3) + 1
        );
        
        // Determine result
        Result result = determineWinner(_playerChoice, houseChoice);
        
        // Record game
        uint256 gameId = gameHistory.length;
        gameHistory.push(Game({
            player: msg.sender,
            playerChoice: _playerChoice,
            houseChoice: houseChoice,
            result: result,
            timestamp: block.timestamp
        }));
        
        playerGames[msg.sender].push(gameId);
        
        emit GamePlayed(gameId, msg.sender, _playerChoice, houseChoice, result);
        
        return result;
    }
    
    /**
     * @dev Determine the winner
     */
    function determineWinner(Choice _player, Choice _house) internal pure returns (Result) {
        if (_player == _house) {
            return Result.Draw;
        }
        
        if (
            (_player == Choice.Rock && _house == Choice.Scissors) ||
            (_player == Choice.Paper && _house == Choice.Rock) ||
            (_player == Choice.Scissors && _house == Choice.Paper)
        ) {
            return Result.Win;
        }
        
        return Result.Lose;
    }
    
    /**
     * @dev Get game history for a player
     */
    function getPlayerHistory(address _player) external view returns (uint256[] memory) {
        return playerGames[_player];
    }
    
    /**
     * @dev Get game details
     */
    function getGame(uint256 _gameId) external view returns (
        address player,
        Choice playerChoice,
        Choice houseChoice,
        Result result,
        uint256 timestamp
    ) {
        require(_gameId < gameHistory.length, "Game does not exist");
        Game memory game = gameHistory[_gameId];
        return (
            game.player,
            game.playerChoice,
            game.houseChoice,
            game.result,
            game.timestamp
        );
    }
    
    /**
     * @dev Get total games count
     */
    function getTotalGames() external view returns (uint256) {
        return gameHistory.length;
    }
    
    /**
     * @dev Get player stats
     */
    function getPlayerStats(address _player) external view returns (
        uint256 totalGames,
        uint256 wins,
        uint256 losses,
        uint256 draws
    ) {
        uint256[] memory games = playerGames[_player];
        totalGames = games.length;
        
        for (uint256 i = 0; i < games.length; i++) {
            Result result = gameHistory[games[i]].result;
            if (result == Result.Win) wins++;
            else if (result == Result.Lose) losses++;
            else if (result == Result.Draw) draws++;
        }
        
        return (totalGames, wins, losses, draws);
    }
}
