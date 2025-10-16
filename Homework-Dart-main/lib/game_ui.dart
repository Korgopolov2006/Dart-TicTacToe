import 'dart:io';

class GameUI {
  static void printHeader() {
    print('\n' + '='*60);
    print('           ДОБРО ПОЖАЛОВАТЬ В КРЕСТИКИ-НОЛИКИ!');
    print('='*60);
  }
  
  static void printMenu() {
    print('\n                    ГЛАВНОЕ МЕНЮ:');
    print('1. Авторизация');
    print('2. Регистрация');
    print('3. Показать статистику');
    print('4. Начать игру');
    print('5. Выход');
    print('-'*40);
  }
  
  static void printGameModeMenu() {
    print('\n                ВЫБЕРИТЕ РЕЖИМ ИГРЫ:');
    print('1. Игрок против игрока');
    print('2. Игрок против бота');
    print('3. Назад в главное меню');
    print('-'*40);
  }
  
  static void printSizeMenu() {
    print('\n                ВЫБЕРИТЕ РАЗМЕР ПОЛЯ:');
    print('3. 3x3 (классический)');
    print('4. 4x4 (средний)');
    print('5. 5x5 (большой)');
    print('6. 6x6 (очень большой)');
    print('7. Назад');
    print('-'*40);
  }
  
  static void printPlayerInfo(String player, String symbol) {
    print('\nИГРОК: $player');
    print('СИМВОЛ: $symbol');
    print('-'*30);
  }
  
  static void printGameResult(String result, String? winner) {
    print('\n' + '='*50);
    if (result == 'win') {
      print('ПОБЕДА! $winner выиграл!');
    } else if (result == 'draw') {
      print('НИЧЬЯ! Все клетки заполнены.');
    }
    print('='*50);
  }
  
  static void printBoard(List<List<String>> board, int size) {
    print('\n              ТЕКУЩЕЕ СОСТОЯНИЕ ПОЛЯ:');
    
    String header = '   ${List.generate(size, (j) => '  $j ').join()}';
    print(header);
    
    String separatorLine() => '   ${List.filled(size, '+---').join()}+';
    
    for (int i = 0; i < size; i++) {
      print(separatorLine());
      String row = '$i  ${List.generate(size, (j) => '| ${board[i][j]} ').join()}|';
      print(row);
    }
    print(separatorLine());
  }
  
  static void printBotThinking() {
    print('Бот обдумывает ход...');
    sleep(Duration(milliseconds: 1000));
  }
  
  static void printMove(String player, int row, int col) {
    print('$player выбрал клетку: $row $col');
  }
  
  static void printError(String message) {
    print('ОШИБКА: $message');
  }
  
  static void printSuccess(String message) {
    print('УСПЕХ: $message');
  }
  
  static void printInfo(String message) {
    print('ИНФО: $message');
  }
  
  static void clearScreen() {
    print('\x1B[2J\x1B[0;0H');
  }
  
  static void printSeparator() {
    print('\n' + '-'*50);
  }
  
  static void printGoodbye() {
    print('\nСпасибо за игру! До свидания!');
    print('Возвращайтесь снова!');
  }
  
  static String? getInput(String prompt) {
    stdout.write('$prompt ');
    return stdin.readLineSync();
  }
  
  static int? getIntInput(String prompt, {int? min, int? max}) {
    while (true) {
      String? input = getInput(prompt);
      if (input == null) return null;
      
      try {
        int value = int.parse(input);
        if (min != null && value < min) {
          printError('Значение должно быть не менее $min');
          continue;
        }
        if (max != null && value > max) {
          printError('Значение должно быть не более $max');
          continue;
        }
        return value;
      } catch (e) {
        printError('Пожалуйста, введите корректное число');
      }
    }
  }
}
