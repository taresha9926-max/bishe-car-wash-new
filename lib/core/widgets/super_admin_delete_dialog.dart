import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/app_colors.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_provider.dart';

/// Confirmation for the Super Admin deleting a car wash, carpet, shower entry or retail
/// sale recorded by mistake. Shows what will be removed and undone, asks for a reason,
/// and runs [onDelete] (which returns null when done, or a message key).
class SuperAdminDeleteDialog extends StatefulWidget {
  final String title;
  final List<String> lines;
  final Future<String?> Function(String reason) onDelete;

  const SuperAdminDeleteDialog({super.key, required this.title, required this.lines, required this.onDelete});

  static Future<bool> show(
    BuildContext context, {
    required String title,
    required List<String> lines,
    required Future<String?> Function(String reason) onDelete,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => SuperAdminDeleteDialog(title: title, lines: lines, onDelete: onDelete),
    );
    return ok == true;
  }

  @override
  State<SuperAdminDeleteDialog> createState() => _SuperAdminDeleteDialogState();
}

class _SuperAdminDeleteDialogState extends State<SuperAdminDeleteDialog> {
  final _reason = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    return AlertDialog(
      backgroundColor: const Color(0xFF1E293B),
      title: Row(
        children: [
          const Icon(PhosphorIconsRegular.trash, color: Color(0xFFF87171)),
          const SizedBox(width: 8),
          Expanded(child: Text(widget.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white))),
        ],
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final l in widget.lines)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(l, style: const TextStyle(fontSize: 13, color: Colors.white)),
                ),
              const SizedBox(height: 8),
              Text(state.tr('deleteWhatHappens'), style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.35)),
              const SizedBox(height: 12),
              TextField(
                key: const Key('super_admin_delete_reason'),
                controller: _reason,
                maxLines: 2,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: state.tr('deleteReasonLabel'),
                  hintText: state.tr('deleteReasonHint'),
                  border: const OutlineInputBorder(),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: const TextStyle(color: Color(0xFFF87171), fontSize: 12.5, fontWeight: FontWeight.w700)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context, false),
          child: Text(state.tr('cancel')),
        ),
        ElevatedButton.icon(
          key: const Key('super_admin_delete_confirm'),
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626), foregroundColor: Colors.white),
          icon: _busy
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Icon(PhosphorIconsRegular.trash, size: 16),
          label: Text(state.tr('deletePermanently')),
          onPressed: _busy
              ? null
              : () async {
                  if (_reason.text.trim().isEmpty) {
                    setState(() => _error = state.tr('deleteReasonRequired'));
                    return;
                  }
                  setState(() {
                    _busy = true;
                    _error = null;
                  });
                  final err = await widget.onDelete(_reason.text.trim());
                  if (!context.mounted) return;
                  if (err == null) {
                    Navigator.pop(context, true);
                  } else {
                    setState(() {
                      _busy = false;
                      _error = state.tr(err);
                    });
                  }
                },
        ),
      ],
    );
  }
}
