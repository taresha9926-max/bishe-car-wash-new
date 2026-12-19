import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/app_colors.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:bishe_car_wash/core/utils/date_formatter.dart';
import 'package:bishe_car_wash/features/auth_roles/data/pending_write_queue.dart';

/// Red bar on every staff screen when the server refused one or more changes. Opens the list
/// with what it was, when, and what the server said; each can be sent again or removed.
class NotSavedBanner extends StatelessWidget {
  final dynamic state;
  const NotSavedBanner({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final n = state.refusedSaveCount as int;
    return Material(
      key: const ValueKey('not_saved_banner'),
      color: Colors.red.shade700,
      child: InkWell(
        onTap: () => showNotSavedDialog(context, state),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            children: [
              const Icon(PhosphorIconsRegular.warningCircle, size: 16, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$n ${state.tr('notSavedBanner')}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white),
                ),
              ),
              Text(state.tr('notSavedOpen') as String,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white, decoration: TextDecoration.underline)),
            ],
          ),
        ),
      ),
    );
  }
}

String _what(dynamic state, PendingWrite w) {
  final table = w.endpoint.split('?').first.replaceAll('rpc/', '');
  return '${w.method} • $table';
}

Future<void> showNotSavedDialog(BuildContext context, dynamic state) async {
  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setD) {
        final list = (state.refusedSaves as List).cast<PendingWrite>();
        return AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          title: Text(state.tr('notSavedTitle') as String, style: const TextStyle(color: Colors.white, fontSize: 15)),
          content: SizedBox(
            width: 460,
            child: list.isEmpty
                ? Text(state.tr('notSavedNone') as String, style: const TextStyle(color: AppColors.textSecondary))
                : ListView(
                    shrinkWrap: true,
                    children: [
                      Text(state.tr('notSavedHint') as String,
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5)),
                      const SizedBox(height: 8),
                      for (var i = 0; i < list.length; i++)
                        Container(
                          key: ValueKey('not_saved_$i'),
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF111827),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.redAccent.withValues(alpha: 0.5)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_what(state, list[i]),
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5)),
                              Text(DateFormatter.formatDateTime(list[i].queuedAt.toLocal()),
                                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                              Text('${list[i].body?['__error'] ?? ''}',
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.orangeAccent, fontSize: 11)),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton(
                                    key: ValueKey('not_saved_retry_$i'),
                                    onPressed: () async {
                                      final ok = await state.retryRefusedSave(i) as bool;
                                      setD(() {});
                                      if (ctx.mounted) {
                                        ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                                          content: Text(state.tr(ok ? 'notSavedRetryOk' : 'notSavedRetryFail') as String),
                                        ));
                                      }
                                    },
                                    child: Text(state.tr('notSavedRetry') as String),
                                  ),
                                  TextButton(
                                    key: ValueKey('not_saved_remove_$i'),
                                    onPressed: () {
                                      state.dismissRefusedSave(i);
                                      setD(() {});
                                    },
                                    child: Text(state.tr('notSavedRemove') as String,
                                        style: const TextStyle(color: Colors.redAccent)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(state.tr('close') as String))],
        );
      },
    ),
  );
}
