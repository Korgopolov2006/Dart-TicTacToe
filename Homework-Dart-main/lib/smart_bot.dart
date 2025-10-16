import 'dart:math';

class SmartBot {
  static const int _maxDepth = 6;
  
  static List<int> getBestMove(List<List<String>> board, String botSymbol, String playerSymbol) {
    int size = board.length;
    
    for (int i = 0; i < size; i++) {
      for (int j = 0; j < size; j++) {
        if (board[i][j] == ' ') {
          board[i][j] = botSymbol;
          if (_checkWin(board, botSymbol, size)) {
            board[i][j] = ' ';
            return [i, j];
          }
          board[i][j] = ' ';
        }
      }
    }
    
    for (int i = 0; i < size; i++) {
      for (int j = 0; j < size; j++) {
        if (board[i][j] == ' ') {
          board[i][j] = playerSymbol;
          if (_checkWin(board, playerSymbol, size)) {
            board[i][j] = ' ';
            return [i, j];
          }
          board[i][j] = ' ';
        }
      }
    }
    
    List<int> bestMove = _minimax(board, botSymbol, playerSymbol, 0, true);
    if (bestMove.length >= 2) {
      return [bestMove[0], bestMove[1]];
    }
    
    return _getRandomMove(board);
  }
  
  static List<int> _minimax(List<List<String>> board, String botSymbol, String playerSymbol, int depth, bool isMaximizing) {
    int size = board.length;
    
    if (_checkWin(board, botSymbol, size)) {
      return [0, 0, 10 - depth];
    }
    if (_checkWin(board, playerSymbol, size)) {
      return [0, 0, depth - 10];
    }
    if (_isBoardFull(board)) {
      return [0, 0, 0];
    }
    if (depth >= _maxDepth) {
      return [0, 0, 0];
    }
    
    List<int> bestMove = [0, 0, isMaximizing ? -1000 : 1000];
    String currentSymbol = isMaximizing ? botSymbol : playerSymbol;
    
    for (int i = 0; i < size; i++) {
      for (int j = 0; j < size; j++) {
        if (board[i][j] == ' ') {
          board[i][j] = currentSymbol;
          List<int> result = _minimax(board, botSymbol, playerSymbol, depth + 1, !isMaximizing);
          board[i][j] = ' ';
          
          if (isMaximizing) {
            if (result[2] > bestMove[2]) {
              bestMove = [i, j, result[2]];
            }
          } else {
            if (result[2] < bestMove[2]) {
              bestMove = [i, j, result[2]];
            }
          }
        }
      }
    }
    
    return bestMove;
  }
  
  static bool _checkWin(List<List<String>> board, String symbol, int size) {
    for (int i = 0; i < size; i++) {
      bool win = true;
      for (int j = 0; j < size; j++) {
        if (board[i][j] != symbol) {
          win = false;
          break;
        }
      }
      if (win) return true;
    }
    
    for (int j = 0; j < size; j++) {
      bool win = true;
      for (int i = 0; i < size; i++) {
        if (board[i][j] != symbol) {
          win = false;
          break;
        }
      }
      if (win) return true;
    }
    
    bool win = true;
    for (int i = 0; i < size; i++) {
      if (board[i][i] != symbol) {
        win = false;
        break;
      }
    }
    if (win) return true;
    
    win = true;
    for (int i = 0; i < size; i++) {
      if (board[i][size - 1 - i] != symbol) {
        win = false;
        break;
      }
    }
    if (win) return true;
    
    return false;
  }
  
  static bool _isBoardFull(List<List<String>> board) {
    for (int i = 0; i < board.length; i++) {
      for (int j = 0; j < board[i].length; j++) {
        if (board[i][j] == ' ') {
          return false;
        }
      }
    }
    return true;
  }
  
  static List<int> _getRandomMove(List<List<String>> board) {
    List<List<int>> availableMoves = [];
    for (int i = 0; i < board.length; i++) {
      for (int j = 0; j < board[i].length; j++) {
        if (board[i][j] == ' ') {
          availableMoves.add([i, j]);
        }
      }
    }
    
    if (availableMoves.isNotEmpty) {
      return availableMoves[Random().nextInt(availableMoves.length)];
    }
    
    return [0, 0];
  }
}
