abstract class AppStrings {
  static const String appName    = 'TIXO';
  static const String tagline    = 'TAP · RACE · WIN';
  static const String version    = '1.0.0';

  // Modes
  static const String soloPlay    = 'SOLO PLAY';
  static const String duelMode    = 'DUEL MODE';
  static const String tournament  = 'TOURNAMENT';
  static const String howToPlay   = 'HOW TO PLAY';

  // Config labels
  static const String gridSize    = 'GRID SIZE';
  static const String difficulty  = 'DIFFICULTY';
  static const String timer       = 'MOVE TIMER';
  static const String rounds      = 'ROUNDS';
  static const String startGame   = 'START GAME';
  static const String startTournament = 'START TOURNAMENT';

  // Difficulty
  static const String easy   = 'EASY';
  static const String medium = 'MEDIUM';
  static const String hard   = 'HARD';

  // Timer
  static const String timerOff = 'NO LIMIT';
  static const String timer10  = '10 SEC';
  static const String timer15  = '15 SEC';
  static const String timer20  = '20 SEC';

  // Players
  static const String player1  = 'PLAYER 1';
  static const String player2  = 'PLAYER 2';
  static const String cpu      = 'CPU';
  static const String you      = 'YOU';

  // Game screen
  static const String yourTurn = 'YOUR TURN';
  static const String cpuTurn  = 'CPU\'S TURN';
  static const String p1Turn   = 'P1\'S TURN';
  static const String p2Turn   = 'P2\'S TURN';

  // Result
  static const String youWin   = 'YOU WIN!';
  static const String youLose  = 'YOU LOSE';
  static const String p1Wins   = 'P1 WINS!';
  static const String p2Wins   = 'P2 WINS!';
  static const String itsADraw = "IT'S A DRAW!";
  static const String timeOut  = 'TIME\'S UP!';
  static const String playAgain = 'PLAY AGAIN';
  static const String nextGame  = 'NEXT GAME';
  static const String backHome  = 'HOME';

  // Tournament
  static const String roundOf     = 'ROUND';
  static const String tieBreaker  = '⚡ TIEBREAKER ⚡';
  static const String tournamentOver = 'TOURNAMENT OVER';
  static const String tournamentWin  = 'TOURNAMENT CHAMPION!';

  // How to play
  static const List<String> howToPlaySteps = [
    'Tap any empty cell to place your mark',
    'Get {n} in a row (horizontal, vertical or diagonal) to win',
    'If a timer is set, move within the time limit or lose the game',
    'In tournament mode, most wins across all rounds determines the champion',
    'Tiebreaker round activates with reduced timer if scores are equal',
  ];
}
