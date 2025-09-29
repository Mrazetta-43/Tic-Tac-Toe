import 'dart:io';
import 'dart:math';

void main() {
  while (true) {
    print('\n=== КРЕСТИКИ-НОЛИКИ ===');
    print('Выберите режим игры:');
    print('1. Друг против друга');
    print('2. Против робота');
    stdout.write('Ваш выбор (1/2): ');
    final modeInput = stdin.readLineSync()?.trim();
    final mode = modeInput == '1'
        ? GameMode.playerVsPlayer
        : modeInput == '2'
            ? GameMode.playerVsBot
            : null;

    if (mode == null) {
      print('Неверный ввод. Попробуйте снова.');
      continue;
    }

    stdout.write('Введите размер поля (N >= 3): ');
    final sizeInput = stdin.readLineSync()?.trim();
    final size = int.tryParse(sizeInput ?? '');
    if (size == null || size < 3) {
      print('Размер должен быть целым числом не менее 3.');
      continue;
    }

    String firstPlayer;
    if (mode == GameMode.playerVsBot) {
      print('Вы играете за X.');
      firstPlayer = Random().nextBool() ? 'X' : 'O';
    } else {
      firstPlayer = Random().nextBool() ? 'X' : 'O';
    }
    print('Первым ходит: $firstPlayer');

    final game = TicTacToe(size, mode, firstPlayer);
    game.play();

    stdout.write('\nХотите сыграть ещё раз? (y/n): ');
    final again = stdin.readLineSync()?.trim().toLowerCase();
    if (again != 'y' && again != 'yes') break;
  }

  print('Спасибо за игру!');
}

enum GameMode {
  playerVsPlayer,
  playerVsBot,
}

class TicTacToe {
  final int size;
  final GameMode mode;
  String currentPlayer;
  final List<List<String>> board;

  TicTacToe(this.size, this.mode, String firstPlayer)
      : currentPlayer = firstPlayer,
        board = List.generate(size, (_) => List.filled(size, ' '));

  void play() {
    while (true) {
      printBoard();

      // Определяем, чей ход
      if (mode == GameMode.playerVsBot && currentPlayer == 'O') {
        print('Ходит робот (O)...');
        makeBotMove();
      } else {
        // В режиме с ботом человек всегда за X, в режиме 1v1 — просто игрок
        makePlayerMove();
      }

      if (checkWin(currentPlayer)) {
        printBoard();
        if (mode == GameMode.playerVsBot) {
          if (currentPlayer == 'O') {
            print('Робот победил!');
          } else {
            print('Вы победили!');
          }
        } else {
          print('Победил игрок $currentPlayer!');
        }
        break;
      }

      if (isBoardFull()) {
        printBoard();
        print('Ничья!');
        break;
      }

      currentPlayer = currentPlayer == 'X' ? 'O' : 'X';
    }
  }

  void printBoard() {
    print('\nТекущее поле:');
    for (int i = 0; i < size; i++) {
      print(' ${board[i].join(' | ')}');
      if (i < size - 1) {
        print(' ${List.filled(size, '-').join('-+-')}');
      }
    }
    print('');
  }

  void makePlayerMove() {
    while (true) {
      stdout.write(
          'Ваш ход ($currentPlayer), введите строку и столбец (1–$size), например: 2 3: ');
      final input = stdin.readLineSync()?.trim().split(' ');
      if (input == null || input.length != 2) {
        print('Неверный формат. Попробуйте снова.');
        continue;
      }

      final rowInput = int.tryParse(input[0]);
      final colInput = int.tryParse(input[1]);

      final row = rowInput != null ? rowInput - 1 : null;
      final col = colInput != null ? colInput - 1 : null;

      if (row == null ||
          col == null ||
          row < 0 ||
          row >= size ||
          col < 0 ||
          col >= size) {
        print('Координаты должны быть от 1 до $size. Попробуйте снова.');
        continue;
      }

      if (board[row][col] != ' ') {
        print('Эта клетка уже занята. Выберите другую.');
        continue;
      }

      board[row][col] = currentPlayer;
      break;
    }
  }

  void makeBotMove() {
    // 1. Попытка победить
    for (int i = 0; i < size; i++) {
      for (int j = 0; j < size; j++) {
        if (board[i][j] == ' ') {
          board[i][j] = 'O';
          if (checkWin('O')) return;
          board[i][j] = ' ';
        }
      }
    }

    // 2. Блокировка игрока
    for (int i = 0; i < size; i++) {
      for (int j = 0; j < size; j++) {
        if (board[i][j] == ' ') {
          board[i][j] = 'O';
          if (checkWin('X')) {
            return;
          }
          board[i][j] = ' ';
        }
      }
    }

    // 3. Случайный ход
    final emptyCells = <List<int>>[];
    for (int i = 0; i < size; i++) {
      for (int j = 0; j < size; j++) {
        if (board[i][j] == ' ') {
          emptyCells.add([i, j]);
        }
      }
    }
    if (emptyCells.isNotEmpty) {
      final choice = emptyCells[Random().nextInt(emptyCells.length)];
      board[choice[0]][choice[1]] = 'O';
    }
  }

  bool checkWin(String player) {
    // Проверка строк
    for (int i = 0; i < size; i++) {
      if (board[i].every((cell) => cell == player)) return true;
    }

    // Проверка столбцов
    for (int j = 0; j < size; j++) {
      bool win = true;
      for (int i = 0; i < size; i++) {
        if (board[i][j] != player) {
          win = false;
          break;
        }
      }
      if (win) return true;
    }

    // Главная диагональ
    bool diag1 = true;
    for (int i = 0; i < size; i++) {
      if (board[i][i] != player) {
        diag1 = false;
        break;
      }
    }
    if (diag1) return true;

    // Побочная диагональ
    bool diag2 = true;
    for (int i = 0; i < size; i++) {
      if (board[i][size - 1 - i] != player) {
        diag2 = false;
        break;
      }
    }
    return diag2;
  }

  bool isBoardFull() {
    for (var row in board) {
      if (row.contains(' ')) return false;
    }
    return true;
  }
}