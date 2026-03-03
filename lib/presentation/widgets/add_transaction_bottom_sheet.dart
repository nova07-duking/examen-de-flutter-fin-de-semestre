import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants.dart';
import '../../domain/entities/transaction_entity.dart';
import '../providers/transaction_provider.dart';
import '../providers/category_provider.dart';

class AddTransactionBottomSheet extends ConsumerStatefulWidget {
  final TransactionEntity? editTransaction;

  const AddTransactionBottomSheet({super.key, this.editTransaction});

  @override
  ConsumerState<AddTransactionBottomSheet> createState() =>
      _AddTransactionBottomSheetState();
}

class _AddTransactionBottomSheetState
    extends ConsumerState<AddTransactionBottomSheet> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  String _selectedType = 'expense';
  String? _selectedCategoryId;

  bool get _isEditing => widget.editTransaction != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final tx = widget.editTransaction!;
      _amountController.text = tx.amount.toString();
      _noteController.text = tx.note;
      _selectedType = tx.type;
      _selectedCategoryId = tx.categoryId;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoryListProvider);

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        top: 20,
        left: 20,
        right: 20,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Barre de drag
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _isEditing ? "Modifier la transaction" : "Nouvelle Transaction",
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Sélecteur de Type
            Row(
              children: [
                _buildTypeButton("Dépense", 'expense', AppColors.expense),
                const SizedBox(width: 10),
                _buildTypeButton("Revenu", 'income', AppColors.income),
              ],
            ),
            const SizedBox(height: 20),

            // Sélecteur de Catégorie
            categoriesAsync.when(
              data: (categories) {
                // S'assurer qu'une catégorie est sélectionnée
                if (_selectedCategoryId == null && categories.isNotEmpty) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      setState(() => _selectedCategoryId = categories.first.id);
                    }
                  });
                }
                return DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: "Catégorie",
                    prefixIcon: const Icon(Icons.category_outlined),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15)),
                    filled: true,
                    fillColor: AppColors.background,
                  ),
                  value: _selectedCategoryId,
                  items: categories
                      .map((cat) => DropdownMenuItem(
                            value: cat.id,
                            child: Text(cat.name),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() => _selectedCategoryId = value);
                  },
                );
              },
              loading: () => const LinearProgressIndicator(),
              error: (e, s) => Text("Erreur: $e"),
            ),
            const SizedBox(height: 15),

            // Champ Montant
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              style:
                  const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                hintText: "0 FCFA",
                prefixIcon:
                    const Icon(Icons.account_balance_wallet_outlined),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15)),
                filled: true,
                fillColor: AppColors.background,
              ),
            ),
            const SizedBox(height: 15),

            // Champ Note
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                hintText: "Note (ex: Courses, Loyer...)",
                prefixIcon: const Icon(Icons.edit_note),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15)),
              ),
            ),
            const SizedBox(height: 25),

            // Bouton Valider
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _saveTransaction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                  elevation: 2,
                ),
                child: Text(
                  _isEditing ? "Modifier" : "Enregistrer",
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeButton(String label, String type, Color color) {
    bool isSelected = _selectedType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedType = type),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color : color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(label,
                style: TextStyle(
                    color: isSelected ? Colors.white : color,
                    fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }

  void _saveTransaction() {
    if (_amountController.text.isEmpty || _selectedCategoryId == null) return;

    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) return;

    if (_isEditing) {
      final updatedTx = TransactionEntity(
        id: widget.editTransaction!.id,
        amount: amount,
        date: widget.editTransaction!.date,
        note: _noteController.text,
        type: _selectedType,
        categoryId: _selectedCategoryId!,
      );
      ref.read(transactionListProvider.notifier).update(updatedTx);
    } else {
      final newTx = TransactionEntity(
        id: const Uuid().v4(),
        amount: amount,
        date: DateTime.now(),
        note: _noteController.text,
        type: _selectedType,
        categoryId: _selectedCategoryId!,
      );
      ref.read(transactionListProvider.notifier).add(newTx);
    }
    Navigator.pop(context);
  }
}