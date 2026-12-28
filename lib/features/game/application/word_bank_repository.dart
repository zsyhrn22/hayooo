import 'package:hayooo/features/game/domain/types.dart';

abstract interface class WordBankRepository {
  Future<WordBankBundle> readBundle();
}
