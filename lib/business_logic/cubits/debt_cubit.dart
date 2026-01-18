import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/debt.dart';
import '../../data/repositories/debt_repository.dart';

// States
abstract class DebtState {}

class DebtInitial extends DebtState {}
class DebtLoading extends DebtState {}
class DebtLoaded extends DebtState {
  final List<Debt> debts;
  final double totalDebt;
  
  DebtLoaded(this.debts) : totalDebt = debts.fold(0, (sum, item) => sum + item.remainingAmount);
}
class DebtError extends DebtState {
  final String message;
  DebtError(this.message);
}

// Cubit
class DebtCubit extends Cubit<DebtState> {
  final DebtRepository _repository;

  DebtCubit(this._repository) : super(DebtInitial());

  Future<void> loadDebts() async {
    try {
      emit(DebtLoading());
      final debts = await _repository.getDebts();
      emit(DebtLoaded(debts));
    } catch (e) {
      emit(DebtError("فشل تحميل الديون: $e"));
    }
  }

  Future<void> addDebt(Debt debt) async {
    try {
      await _repository.addDebt(debt);
      await loadDebts();
    } catch (e) {
      emit(DebtError("فشل إضافة الدين: $e"));
    }
  }

  Future<void> payDebt(String id, double amount) async {
    try {
      final box = await _repository.getDebts(); // Inefficient but safe shorthand
      final debt = box.firstWhere((d) => d.id == id);
      
      final updatedDebt = debt.copyWith(
        paidAmount: debt.paidAmount + amount,
      );

      if (updatedDebt.remainingAmount <= 0) {
        // Fully paid? ask user preference? For now just keep it as paid or delete?
        // Let's keep it but maybe we can archive it later.
        // Actually, let's keep it for history.
      }

      await _repository.updateDebt(updatedDebt);
      await loadDebts();
    } catch (e) {
      emit(DebtError("فشل تسجيل الدفع: $e"));
    }
  }

  Future<void> deleteDebt(String id) async {
    try {
      await _repository.deleteDebt(id);
      await loadDebts();
    } catch (e) {
      emit(DebtError("فشل حذف الدين: $e"));
    }
  }
}
