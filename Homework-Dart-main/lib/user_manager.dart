import 'dart:io';
import 'dart:convert';
import 'dart:math';

class User {
  final String username;
  int wins;
  int losses;
  int draws;
  
  User(this.username, {this.wins = 0, this.losses = 0, this.draws = 0});
  
  double get winPercentage {
    int totalGames = wins + losses + draws;
    if (totalGames == 0) return 0.0;
    return (wins / totalGames) * 100;
  }
  
  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'wins': wins,
      'losses': losses,
      'draws': draws,
    };
  }
  
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      json['username'],
      wins: json['wins'] ?? 0,
      losses: json['losses'] ?? 0,
      draws: json['draws'] ?? 0,
    );
  }
}

class UserManager {
  static const String _dataDir = 'user_data';
  static const String _usersFile = 'users.json';
  User? _currentUser;
  
  User? get currentUser => _currentUser;
  
  UserManager() {
    _ensureDataDirectory();
  }
  
  void _ensureDataDirectory() {
    final dir = Directory(_dataDir);
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
  }
  
  String get _usersFilePath => '$_dataDir/$_usersFile';
  
  Map<String, User> _loadUsers() {
    final file = File(_usersFilePath);
    if (!file.existsSync()) {
      return {};
    }
    
    try {
      final content = file.readAsStringSync();
      final Map<String, dynamic> data = jsonDecode(content);
      return data.map((key, value) => MapEntry(key, User.fromJson(value)));
    } catch (e) {
      print('Ошибка загрузки данных пользователей: $e');
      return {};
    }
  }
  
  void _saveUsers(Map<String, User> users) {
    final file = File(_usersFilePath);
    final Map<String, dynamic> data = users.map((key, value) => MapEntry(key, value.toJson()));
    file.writeAsStringSync(jsonEncode(data));
  }
  
  bool login(String username) {
    final users = _loadUsers();
    if (users.containsKey(username)) {
      _currentUser = users[username];
      return true;
    }
    return false;
  }
  
  bool register(String username) {
    final users = _loadUsers();
    if (users.containsKey(username)) {
      return false; // Пользователь уже существует
    }
    
    final newUser = User(username);
    users[username] = newUser;
    _saveUsers(users);
    _currentUser = newUser;
    return true;
  }
  
  void updateStats(String result) {
    if (_currentUser == null) return;
    
    final users = _loadUsers();
    switch (result.toLowerCase()) {
      case 'win':
        _currentUser!.wins++;
        break;
      case 'loss':
        _currentUser!.losses++;
        break;
      case 'draw':
        _currentUser!.draws++;
        break;
    }
    
    users[_currentUser!.username] = _currentUser!;
    _saveUsers(users);
  }
  
  void displayStats() {
    if (_currentUser == null) {
      print('Пользователь не авторизован');
      return;
    }
    
    print('\n' + '='*50);
    print('СТАТИСТИКА ИГРОКА: ${_currentUser!.username}');
    print('='*50);
    print('Побед: ${_currentUser!.wins}');
    print('Поражений: ${_currentUser!.losses}');
    print('Ничьих: ${_currentUser!.draws}');
    print('Процент побед: ${_currentUser!.winPercentage.toStringAsFixed(1)}%');
    print('='*50);
  }
  
  void logout() {
    _currentUser = null;
  }
}
