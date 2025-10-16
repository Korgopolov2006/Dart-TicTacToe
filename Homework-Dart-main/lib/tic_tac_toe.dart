import 'dart:io';
import 'dart:math';
import 'user_manager.dart';
import 'game_ui.dart';
import 'smart_bot.dart';

late List<List<String>> board;
late int size;
String currentPlayer = 'X';
bool gameOver = false;
String botPlayer = 'O';
UserManager userManager = UserManager();

void startGame() {
  GameUI.printHeader();
  
  while (true) {
    GameUI.printMenu();
    String? choice = GameUI.getInput('Выберите действие (1-5):');
    
    switch (choice) {
      case '1':
        _handleLogin();
        break;
      case '2':
        _handleRegister();
        break;
      case '3':
        _showStats();
        break;
      case '4':
        if (userManager.currentUser != null) {
          _startGameSession();
        } else {
          GameUI.printError('Сначала авторизуйтесь!');
        }
        break;
      case '5':
        GameUI.printGoodbye();
        return;
      default:
        GameUI.printError('Неверный выбор. Попробуйте снова.');
    }
  }
}

void _handleLogin() {
  String? username = GameUI.getInput('Введите имя пользователя:');
  if (username != null && username.isNotEmpty) {
    if (userManager.login(username)) {
      GameUI.printSuccess('Добро пожаловать обратно, $username!');
      userManager.displayStats();
    } else {
      GameUI.printError('Пользователь не найден. Зарегистрируйтесь сначала.');
    }
  }
}

void _handleRegister() {
  String? username = GameUI.getInput('Введите имя пользователя:');
  if (username != null && username.isNotEmpty) {
    if (userManager.register(username)) {
      GameUI.printSuccess('Регистрация успешна! Добро пожаловать, $username!');
    } else {
      GameUI.printError('Пользователь уже существует. Попробуйте другое имя.');
    }
  }
}

void _showStats() {
  if (userManager.currentUser != null) {
    userManager.displayStats();
  } else {
    GameUI.printError('Сначала авторизуйтесь!');
  }
}

void _startGameSession() {
  while (true) {
    GameUI.printGameModeMenu();
    String? modeChoice = GameUI.getInput('Выберите режим (1-3):');
    
    switch (modeChoice) {
      case '1':
        _playGame('PVP');
        break;
      case '2':
        _playGame('PVB');
        break;
      case '3':
        return;
      default:
        GameUI.printError('Неверный выбор. Попробуйте снова.');
    }
  }
}

void _playGame(String mode) {
  GameUI.printSizeMenu();
  int? sizeChoice = GameUI.getIntInput('Выберите размер поля (3-7):', min: 3, max: 7);
  
  if (sizeChoice == null || sizeChoice == 7) {
    return;
  }
  
  size = sizeChoice;
  board = List.generate(size, (i) => List.generate(size, (j) => ' '));
  
  String player1Symbol = 'X';
  String player2Symbol = 'O';
  
  if (mode == 'PVP') {
    _randomizeFirstPlayer();
    GameUI.printPlayerInfo('Игрок 1', currentPlayer);
    GameUI.printPlayerInfo('Игрок 2', currentPlayer == 'X' ? 'O' : 'X');
  } else {
    _randomizeFirstPlayer();
    if (currentPlayer == 'X') {
      botPlayer = 'O';
      GameUI.printPlayerInfo('Игрок', 'X');
      GameUI.printPlayerInfo('Бот', 'O');
    } else {
      botPlayer = 'X';
      GameUI.printPlayerInfo('Игрок', 'O');
      GameUI.printPlayerInfo('Бот', 'X');
    }
  }
  
  GameUI.printSeparator();
  _playGameLoop(mode);
}

void _randomizeFirstPlayer() {
  currentPlayer = Random().nextBool() ? 'X' : 'O';
  GameUI.printInfo('Первым ходит: $currentPlayer');
}

void _playGameLoop(String mode) {
  gameOver = false;
  
  while (!gameOver) {
    GameUI.printBoard(board, size);
    
    if (mode == 'PVB' && currentPlayer == botPlayer) {
      _makeBotMove();
    } else {
      _makePlayerMove();
    }
    
    if (_checkWin()) {
      GameUI.printBoard(board, size);
      _handleGameEnd(mode);
      gameOver = true;
    } else if (_checkDraw()) {
      GameUI.printBoard(board, size);
      GameUI.printGameResult('draw', null);
      userManager.updateStats('draw');
      gameOver = true;
    }
    
    if (!gameOver) {
      currentPlayer = currentPlayer == 'X' ? 'O' : 'X';
    }
  }
  
  if (_playAgain()) {
    _playGame(mode);
  }
}

void _handleGameEnd(String mode) {
  String winner = currentPlayer;
  String result;
  
  if (mode == 'PVB' && currentPlayer == botPlayer) {
    GameUI.printGameResult('win', 'Бот');
    result = 'loss';
  } else {
    GameUI.printGameResult('win', 'Игрок $currentPlayer');
    result = 'win';
  }
  
  userManager.updateStats(result);
}

void _makePlayerMove() {
  while (true) {
    String? input = GameUI.getInput('Игрок $currentPlayer, введите координаты хода (строка столбец):');
    
    if (input == null) continue;
    
    try {
      List<String> coords = input.split(' ');
      if (coords.length != 2) {
        GameUI.printError('Пожалуйста, введите две координаты через пробел.');
        continue;
      }

      int row = int.parse(coords[0]);
      int col = int.parse(coords[1]);

      if (row < 0 || row >= size || col < 0 || col >= size) {
        GameUI.printError('Координаты должны быть в диапазоне от 0 до ${size - 1}.');
        continue;
      }

      if (board[row][col] != ' ') {
        GameUI.printError('Эта клетка уже занята. Выберите другую.');
        continue;
      }

      board[row][col] = currentPlayer;
      GameUI.printMove('Игрок $currentPlayer', row, col);
      break;
    } catch (e) {
      GameUI.printError('Пожалуйста, введите корректные координаты.');
    }
  }
}

void _makeBotMove() {
  GameUI.printBotThinking();
  
  String playerSymbol = currentPlayer == 'X' ? 'O' : 'X';
  List<int> move = SmartBot.getBestMove(board, currentPlayer, playerSymbol);
  
  board[move[0]][move[1]] = currentPlayer;
  GameUI.printMove('Бот', move[0], move[1]);
}

bool _checkLine(List<List<int>> line) {
  for (var coord in line) {
    if (board[coord[0]][coord[1]] != currentPlayer) return false;
  }
  return true;
}

bool _checkWin() {
  for (int i = 0; i < size; i++) {
    if (_checkLine(List.generate(size, (j) => [i, j]))) return true;
    if (_checkLine(List.generate(size, (j) => [j, i]))) return true;
  }
  if (_checkLine(List.generate(size, (i) => [i, i])))
    return true;
  if (_checkLine(List.generate(size, (i) => [i, size - 1 - i])))
    return true;
  return false;
}

bool _checkDraw() {
  for (int i = 0; i < size; i++) {
    for (int j = 0; j < size; j++) {
      if (board[i][j] == ' ') {
        return false;
      }
    }
  }
  return true;
}

bool _playAgain() {
  while (true) {
    String? input = GameUI.getInput('Хотите сыграть еще раз? (y/n):');
    if (input == null) continue;
    
    String choice = input.toLowerCase();
    if (choice == 'y' || choice == 'да') {
      return true;
    } else if (choice == 'n' || choice == 'нет') {
      return false;
    } else {
      GameUI.printError('Пожалуйста, введите y (да) или n (нет).');
    }
  }
}

