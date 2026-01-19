import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/income_entry.dart';
import '../services/firestore_service.dart';
import '../services/hive_service.dart';
import '../utils/constants.dart';

class IncomeInputScreen extends StatefulWidget {
  final IncomeEntry? entry;

  const IncomeInputScreen({super.key, this.entry});

  @override
  State<IncomeInputScreen> createState() => _IncomeInputScreenState();
}

class _IncomeInputScreenState extends State<IncomeInputScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final FirestoreService _firestoreService = FirestoreService();
  final HiveService _hiveService = HiveService();

  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  final List<double> _quickAmounts = [1000, 2000, 5000, 10000];

  @override
  void initState() {
    super.initState();
    if (widget.entry != null) {
      _amountController.text = widget.entry!.amount.toStringAsFixed(0);
      _descriptionController.text = widget.entry!.description ?? '';
      _selectedDate = widget.entry!.date;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked!;
      });
    }
  }

  Future<void> _saveIncome() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    print('[DEBUG] _saveIncome: Starting save process...');
    setState(() {
      _isLoading = true;
    });

    try {
      final amount = double.parse(_amountController.text);
      final now = DateTime.now();
      print('[DEBUG] _saveIncome: Amount parsed: $amount');

      if (widget.entry != null) {
        // Update existing entry
        print(
            '[DEBUG] _saveIncome: Updating existing entry ${widget.entry!.id}');
        final updatedEntry = widget.entry!.copyWith(
          amount: amount,
          date: _selectedDate,
          description: _descriptionController.text.isEmpty
              ? null
              : _descriptionController.text,
          updatedAt: now,
        );

        // Save to local storage first (always succeeds)
        print('[DEBUG] _saveIncome: Saving to Hive first...');
        await _hiveService.updateIncomeEntry(widget.entry!.id, updatedEntry);
        print('[DEBUG] _saveIncome: Hive save completed');

        // Try to save to Firebase asynchronously with timeout
        print('[DEBUG] _saveIncome: Attempting Firestore update...');
        _firestoreService
            .updateIncomeEntry(
          widget.entry!.id,
          updatedEntry,
        )
            .timeout(
          const Duration(seconds: 10),
          onTimeout: () {
            print(
                '[WARN] _saveIncome: Firestore update timed out after 10 seconds');
            // Mark as not synced so it can be synced later
            _hiveService.updateIncomeEntry(
              widget.entry!.id,
              updatedEntry.copyWith(isSynced: false),
            );
          },
        ).catchError((error, stackTrace) {
          print('[ERROR] _saveIncome: Firestore update failed: $error');
          print('[ERROR] _saveIncome: Stack trace: $stackTrace');
          // Mark as not synced so it can be synced later
          _hiveService.updateIncomeEntry(
            widget.entry!.id,
            updatedEntry.copyWith(isSynced: false),
          );
        });
      } else {
        // Create new entry
        print('[DEBUG] _saveIncome: Creating new entry');
        final entry = IncomeEntry(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          amount: amount,
          date: _selectedDate,
          description: _descriptionController.text.isEmpty
              ? null
              : _descriptionController.text,
          createdAt: now,
          updatedAt: now,
          isArchived: false,
          isSynced: false, // Initially mark as not synced
          isDeleted: false,
        );
        print('[DEBUG] _saveIncome: Entry created with ID: ${entry.id}');

        // Save to local storage first (always succeeds)
        print('[DEBUG] _saveIncome: Saving to Hive first...');
        await _hiveService.saveIncomeEntry(entry);
        print('[DEBUG] _saveIncome: Hive save completed');

        // Try to save to Firebase asynchronously with timeout
        print('[DEBUG] _saveIncome: Attempting Firestore add...');
        _firestoreService.addIncomeEntry(entry).timeout(
          const Duration(seconds: 10),
          onTimeout: () {
            print(
                '[WARN] _saveIncome: Firestore add timed out after 10 seconds');
            // Entry is already marked as not synced, no action needed
          },
        ).then((_) {
          print('[DEBUG] _saveIncome: Firestore add completed successfully');
          // Update to mark as synced
          _hiveService.updateIncomeEntry(
            entry.id,
            entry.copyWith(isSynced: true),
          );
        }).catchError((error, stackTrace) {
          print('[ERROR] _saveIncome: Firestore add failed: $error');
          print('[ERROR] _saveIncome: Stack trace: $stackTrace');
          // Entry is already marked as not synced, no action needed
        });
      }

      print('[DEBUG] _saveIncome: Local save successful, navigating back...');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.entry != null
                  ? 'Pemasukan berhasil diperbarui!'
                  : 'Pemasukan berhasil ditambahkan!',
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e, stackTrace) {
      print('[ERROR] _saveIncome: Exception occurred: $e');
      print('[ERROR] _saveIncome: Stack trace: $stackTrace');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan pemasukan: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _setQuickAmount(double amount) {
    _amountController.text = amount.toStringAsFixed(0);
  }

  Future<void> _deleteIncome() async {
    if (widget.entry == null) return;

    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Pemasukan'),
        content: const Text('Apakah Anda yakin ingin menghapus pemasukan ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    print(
        '[DEBUG] _deleteIncome: Starting delete process for entry ${widget.entry!.id}');
    setState(() {
      _isLoading = true;
    });

    try {
      // Delete from local storage first (always succeeds)
      print('[DEBUG] _deleteIncome: Deleting from Hive...');
      await _hiveService.deleteIncomeEntry(widget.entry!.id);
      print('[DEBUG] _deleteIncome: Hive deletion completed');

      // Try to delete from Firebase asynchronously with timeout
      print('[DEBUG] _deleteIncome: Attempting Firestore deletion...');
      _firestoreService.deleteIncomeEntry(widget.entry!.id).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          print(
              '[WARN] _deleteIncome: Firestore deletion timed out after 10 seconds');
        },
      ).catchError((error, stackTrace) {
        print('[ERROR] _deleteIncome: Firestore deletion failed: $error');
        print('[ERROR] _deleteIncome: Stack trace: $stackTrace');
      });

      print(
          '[DEBUG] _deleteIncome: Local deletion successful, navigating back...');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pemasukan berhasil dihapus!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e, stackTrace) {
      print('[ERROR] _deleteIncome: Exception occurred: $e');
      print('[ERROR] _deleteIncome: Stack trace: $stackTrace');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghapus pemasukan: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.entry != null ? 'Edit Pemasukan' : 'Tambah Pemasukan',
        ),
        actions: [
          if (widget.entry != null)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deleteIncome,
              tooltip: 'Hapus',
            )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Amount Input
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Jumlah',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _amountController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: false,
                          signed: false,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: InputDecoration(
                          prefixText: '${AppConstants.currencySymbol} ',
                          hintText: 'Masukkan jumlah',
                          border: const OutlineInputBorder(),
                          filled: true,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Jumlah tidak boleh kosong';
                          }
                          final amount = double.tryParse(value);
                          if (amount == null || amount <= 0) {
                            return 'Jumlah harus lebih dari 0';
                          }
                          return null;
                        },
                        autofocus: true,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Quick Amount Buttons
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Jumlah Cepat',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _quickAmounts.map((amount) {
                          return ElevatedButton(
                            onPressed: () => _setQuickAmount(amount),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withOpacity(0.1),
                              foregroundColor:
                                  Theme.of(context).colorScheme.primary,
                            ),
                            child: Text(
                              AppConstants.currencySymbol +
                                  ' ' +
                                  amount.toStringAsFixed(0),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Date Picker
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tanggal',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: _selectDate,
                        borderRadius: BorderRadius.circular(4),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 12,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                DateFormat(AppConstants.dateFormat)
                                    .format(_selectedDate),
                                style: const TextStyle(fontSize: 16),
                              ),
                              const Icon(Icons.calendar_today),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Description Input
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Keterangan (Opsional)',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: 'Contoh: Rumah Pak Budi',
                          border: OutlineInputBorder(),
                          filled: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Save Button
              ElevatedButton(
                onPressed: _isLoading ? null : _saveIncome,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        widget.entry != null
                            ? 'Perbarui Pemasukan'
                            : 'Simpan Pemasukan',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
