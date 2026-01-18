import 'package:hive/hive.dart';
import '../models/debt.dart';

class DebtRepository {
  static const String _boxName = 'debts';

  Future<Box<Debt>> get _box async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box<Debt>(_boxName);
    }
    return await Hive.openBox<Debt>(_boxName);
  }

  Future<List<Debt>> getDebts() async {
    final box = await _box;
    return box.values.toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> addDebt(Debt debt) async {
    final box = await _box;
    await box.put(debt.id, debt);
  }

  Future<void> updateDebt(Debt debt) async {
    final box = await _box;
    await box.put(debt.id, debt);
  }

  Future<void> deleteDebt(String id) async {
    final box = await _box;
    await box.delete(id);
  }
}
