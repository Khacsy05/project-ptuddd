import 'package:flutter_test/flutter_test.dart';
import 'package:src/features/tactical_board/models/tactical_board.dart';
import 'package:src/features/tactical_board/services/tactical_board_service.dart';

void main() {
  test('TacticalBoardService ném StateError khi chưa khởi tạo Supabase hoặc userId rỗng',
      () async {
    final service = TacticalBoardService();
    await expectLater(service.listMine(''), throwsA(isA<StateError>()));
    await expectLater(service.listMine('user-1'), throwsA(isA<StateError>()));
    await expectLater(
      service.save(const TacticalBoard(
        userId: 'u1',
        title: 'Test',
        matchFormat: '7v7',
        formation: '2-3-1',
        playerRole: 'Tiền đạo',
      )),
      throwsA(isA<StateError>()),
    );
    await expectLater(service.delete(1), throwsA(isA<StateError>()));
  });
}
