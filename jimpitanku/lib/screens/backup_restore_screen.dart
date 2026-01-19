import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/backup_service.dart';
import '../models/backup_metadata.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class BackupRestoreScreen extends StatefulWidget {
  const BackupRestoreScreen({super.key});

  @override
  State<BackupRestoreScreen> createState() => _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends State<BackupRestoreScreen> {
  final BackupService _backupService = BackupService();
  bool _isBackingUp = false;
  bool _isRestoring = false;
  List<BackupMetadata> _backups = [];
  bool _isLoadingBackups = true;

  @override
  void initState() {
    super.initState();
    _loadBackups();
  }

  Future<void> _loadBackups() async {
    setState(() {
      _isLoadingBackups = true;
    });

    try {
      final backups = await _backupService.getBackupList();
      if (mounted) {
        setState(() {
          _backups = backups;
          _isLoadingBackups = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingBackups = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat daftar backup: $e'),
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
        title: const Text('Backup & Restore'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Backup Data',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Simpan semua data pemasukan Anda ke file backup.',
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _isBackingUp ? null : _performBackup,
                      icon: _isBackingUp
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.backup),
                      label:
                          Text(_isBackingUp ? 'Membackup...' : 'Backup Data'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Daftar Backup',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.refresh),
                          onPressed: _isLoadingBackups ? null : _loadBackups,
                          tooltip: 'Refresh',
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Pilih backup untuk dipulihkan.',
                    ),
                    const SizedBox(height: 16),
                    if (_isLoadingBackups)
                      const Center(child: CircularProgressIndicator())
                    else if (_backups.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: Text('Belum ada backup tersedia'),
                        ),
                      )
                    else
                      ..._backups.map((backup) => _buildBackupItem(backup)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackupItem(BackupMetadata backup) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text('Backup ${backup.id}'),
        subtitle: Text(
          '${dateFormat.format(backup.createdAt)}\n'
          '${backup.entryCount} transaksi - '
          'Rp${backup.totalAmount.toStringAsFixed(0)}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.restore, color: Colors.green),
              onPressed:
                  _isRestoring ? null : () => _showRestoreConfirmation(backup),
              tooltip: 'Restore',
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _showDeleteConfirmation(backup),
              tooltip: 'Hapus',
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _performBackup() async {
    print('[DEBUG UI] _performBackup: Starting backup...');
    setState(() {
      _isBackingUp = true;
    });

    try {
      print('[DEBUG UI] _performBackup: Calling createBackup...');
      await _backupService.createBackup();
      print('[DEBUG UI] _performBackup: Backup created successfully!');
      await _loadBackups();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Backup berhasil dibuat'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e, stackTrace) {
      print('[DEBUG UI] _performBackup: ERROR - $e');
      print('[DEBUG UI] _performBackup: Stack trace - $stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membuat backup: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      print(
          '[DEBUG UI] _performBackup: Finally block - setting _isBackingUp to false');
      if (mounted) {
        setState(() {
          _isBackingUp = false;
        });
      }
    }
  }

  Future<void> _showRestoreConfirmation(BackupMetadata backup) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Konfirmasi Restore'),
          content: Text(
            'Apakah Anda yakin ingin memulihkan data dari backup ${backup.id}?\n\n'
            'Data yang ada saat ini akan ditimpa.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
              child: const Text('Ya, Restore'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await _performRestore(backup);
    }
  }

  Future<void> _performRestore(BackupMetadata backup) async {
    setState(() {
      _isRestoring = true;
    });

    try {
      final directory = await getApplicationDocumentsDirectory();
      final backupPath = '${directory.path}/backup_${backup.id}.json';
      await _backupService.restoreBackup(backupPath);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data berhasil dipulihkan'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memulihkan data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isRestoring = false;
        });
      }
    }
  }

  Future<void> _showDeleteConfirmation(BackupMetadata backup) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content: Text(
            'Apakah Anda yakin ingin menghapus backup ${backup.id}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Ya, Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await _performDelete(backup);
    }
  }

  Future<void> _performDelete(BackupMetadata backup) async {
    print('[DEBUG BACKUP ICON] Deleting backup ${backup.id}...');
    try {
      await _backupService.deleteBackup(backup.id);
      print('[DEBUG BACKUP ICON] Backup ${backup.id} deleted successfully');
      await _loadBackups();

      // Log the current backup count after deletion
      final backups = await _backupService.getBackupList();
      print(
          '[DEBUG BACKUP ICON] Current backup count after deletion: ${backups.length}');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Backup berhasil dihapus'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('[DEBUG BACKUP ICON] Error deleting backup: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghapus backup: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
