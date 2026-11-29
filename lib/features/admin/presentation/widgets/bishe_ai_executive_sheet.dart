import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/services/bishe_ai_executive_service.dart';
import '../../../../core/utils/sound_helper.dart';
import '../../../../core/utils/url_launcher_helper.dart';
import '../../../auth_roles/domain/models/user_role.dart';
import '../../../booking_service/domain/models/car_type.dart';
import '../../../booking_service/domain/models/payment_info.dart';
import '../../../booking_service/domain/models/wash_status.dart';
import '../../../booking_service/domain/models/wash_booking.dart';
import '../../../booking_service/presentation/state/app_state_provider.dart';
import '../../../customer/presentation/screens/new_booking_screen.dart';
import '../../domain/models/staff_action_event.dart';

class BisheAiExecutiveSheet extends StatefulWidget {
  final int initialTab;
  const BisheAiExecutiveSheet({super.key, this.initialTab = 0});

  /// Static helper to display the AI Executive as a modal sheet
  static void show(BuildContext context, {int initialTab = 0}) {
    final notifier = AppStateProvider.read(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AppStateProvider(
        notifier: notifier,
        child: BisheAiExecutiveSheet(initialTab: initialTab),
      ),
    );
  }

  @override
  State<BisheAiExecutiveSheet> createState() => _BisheAiExecutiveSheetState();
}

class _ChatMessage {
  final bool isUser;
  final String text;
  final DateTime timestamp;

  _ChatMessage({
    required this.isUser,
    required this.text,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

abstract class _AiBlock {}

class _HeaderBlock extends _AiBlock {
  final int level;
  final String text;
  _HeaderBlock(this.level, this.text);
}

class _KpiStripBlock extends _AiBlock {
  final List<Map<String, String>> items;
  _KpiStripBlock(this.items);
}

class _TableBlock extends _AiBlock {
  final List<String> headers;
  final List<List<String>> rows;
  _TableBlock(this.headers, this.rows);

  String toCsv() {
    final buf = StringBuffer();
    buf.writeln(headers.map((h) => '"${h.replaceAll('**', '').replaceAll('"', '""').trim()}"').join(','));
    for (final row in rows) {
      buf.writeln(row.map((c) => '"${c.replaceAll('**', '').replaceAll('`', '').replaceAll('"', '""').trim()}"').join(','));
    }
    return buf.toString();
  }

  String toPlainText() {
    final buf = StringBuffer();
    buf.writeln(headers.map((h) => h.replaceAll('**', '').trim()).join(' | '));
    for (final row in rows) {
      buf.writeln(row.map((c) => c.replaceAll('**', '').replaceAll('`', '').trim()).join(' | '));
    }
    return buf.toString();
  }
}

class _BulletBlock extends _AiBlock {
  final String text;
  _BulletBlock(this.text);
}

class _CalloutBlock extends _AiBlock {
  final String text;
  _CalloutBlock(this.text);
}

class _ParagraphBlock extends _AiBlock {
  final String text;
  _ParagraphBlock(this.text);
}

class _ActionBlock extends _AiBlock {
  final String label;
  final String action;
  _ActionBlock(this.label, this.action);
}

class _BisheAiExecutiveSheetState extends State<BisheAiExecutiveSheet> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];
  bool _isLoading = false;
  bool _initialized = false;
  bool _autoVoiceEnabled = false;
  String? _speakingText;
  bool _isListening = false;
  String? _lastLang;
  int _activeSuperAiTab = 0; // 0 = AI Operations Assistant / Chat, 1 = Live Staff Telemetry & Events
  String _telemetryFilter = 'all'; // all, carWash, carpet, retail, shower, adminGov, mistakes

  @override
  void initState() {
    super.initState();
    _activeSuperAiTab = widget.initialTab;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = AppStateProvider.read(context);
    final currentLang = state.currentLang;
    if (!_initialized) {
      final welcomeText = state.currentRole == UserRole.customer
          ? state.tr('aiCustomerWelcomeMessage')
          : state.tr('aiWelcomeMessage');
      _messages.add(
        _ChatMessage(
          isUser: false,
          text: welcomeText,
        ),
      );
      _initialized = true;
      _lastLang = currentLang;
    } else if (_lastLang != currentLang) {
      _lastLang = currentLang;
      if (_messages.length == 1 && !_messages.first.isUser) {
        _messages[0] = _ChatMessage(
          isUser: false,
          text: state.currentRole == UserRole.customer
              ? state.tr('aiCustomerWelcomeMessage')
              : state.tr('aiWelcomeMessage'),
        );
      }
    }
  }

  @override
  void dispose() {
    SoundHelper.stopSpeaking();
    SoundHelper.stopListening();
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _speakMessage(String text) {
    setState(() {
      _speakingText = text;
    });
    SoundHelper.speak(
      text,
      onDone: () {
        if (mounted) {
          setState(() {
            if (_speakingText == text) _speakingText = null;
          });
        }
      },
      onError: () {
        if (mounted) {
          setState(() {
            if (_speakingText == text) _speakingText = null;
          });
        }
      },
    );
  }

  void _stopSpeaking() {
    SoundHelper.stopSpeaking();
    setState(() {
      _speakingText = null;
    });
  }

  void _toggleListening() {
    if (_isListening) {
      SoundHelper.stopListening();
      setState(() {
        _isListening = false;
      });
    } else {
      setState(() {
        _isListening = true;
      });
      SoundHelper.startListening(
        onResult: (text) {
          if (mounted) {
            setState(() {
              _inputController.text = text;
            });
          }
        },
        onDone: () {
          if (mounted) {
            setState(() {
              _isListening = false;
            });
          }
        },
        onError: () {
          if (mounted) {
            setState(() {
              _isListening = false;
            });
          }
        },
      );
    }
  }

  Future<void> _handleSend([String? presetQuery]) async {
    final query = presetQuery ?? _inputController.text.trim();
    if (query.isEmpty || _isLoading) return;

    if (presetQuery == null) {
      _inputController.clear();
    }

    setState(() {
      _messages.add(_ChatMessage(isUser: true, text: query));
      _isLoading = true;
    });
    _scrollToBottom();

    final state = AppStateProvider.read(context);

    // Conversational Fix / Correction Detection via voice or chat
    final lower = query.toLowerCase();
    if (lower.startsWith('fix ') || lower.startsWith('correct ') || lower.startsWith('change ') || lower.contains('አስተካክል') || lower.contains('ቀይር')) {
      for (final b in state.bookings) {
        final plate = b.licensePlate.toLowerCase();
        final bId = b.id.toLowerCase();
        if ((plate.isNotEmpty && lower.contains(plate)) || lower.contains(bId)) {
          String? newPlate;
          PaymentMethod? newMethod;
          double? newPrice;

          final plateMatch = RegExp(r'(?:to|ወደ)\s+([0-9A-Za-z\-]+)').firstMatch(query);
          if (lower.contains('plate') || lower.contains('ሰሌዳ')) {
            if (plateMatch != null) {
              newPlate = plateMatch.group(1)?.toUpperCase();
            }
          }
          if (lower.contains('telebirr') || lower.contains('ቴሌብር')) {
            newMethod = PaymentMethod.telebirr;
          } else if (lower.contains('cbe') || lower.contains('ንግድ ባንክ')) {
            newMethod = PaymentMethod.cbeBirr;
          } else if (lower.contains('cash') || lower.contains('ጥሬ')) {
            newMethod = PaymentMethod.cash;
          }

          final priceMatch = RegExp(r'(\d+)\s*(?:etb|ብር)').firstMatch(lower);
          if (priceMatch != null) {
            newPrice = double.tryParse(priceMatch.group(1)!);
          }

          if (newPlate != null || newMethod != null || newPrice != null) {
            await state.correctBookingRecord(
              bookingId: b.id,
              newPlate: newPlate,
              newPaymentMethod: newMethod,
              newPrice: newPrice,
              adminName: state.activeStaffFullName ?? 'Super Admin',
              reason: 'AI conversational voice/chat correction: "$query"',
            );

            final changes = [
              if (newPlate != null) 'Plate -> $newPlate',
              if (newMethod != null) 'Payment -> ${newMethod.name.toUpperCase()}',
              if (newPrice != null) 'Price -> $newPrice ETB',
            ].join(', ');

            final confirmation = '✅ **Admin Correction Applied**: Successfully updated Booking `${b.id}` ($changes). All station balances, queues, and audits have been updated live.';
            if (mounted) {
              setState(() {
                _isLoading = false;
                _messages.add(_ChatMessage(isUser: false, text: confirmation));
              });
              _scrollToBottom();
              SoundHelper.playChime();
              if (_autoVoiceEnabled) {
                _speakMessage(confirmation);
              }
            }
            return;
          }
        }
      }
    }

    final history = _messages
        .take(_messages.length - 1)
        .map((m) => {
              'role': m.isUser ? 'user' : 'model',
              'text': m.text,
            })
        .toList();

    final response = await BisheAiExecutiveService.askExecutive(
      userQuestion: query,
      state: state,
      currentLang: AppLanguage.fromCode(state.currentLang),
      callerRole: state.currentRole,
      conversationHistory: history,
    );

    if (mounted) {
      setState(() {
        _isLoading = false;
        _messages.add(_ChatMessage(isUser: false, text: response));
      });
      _scrollToBottom();
      SoundHelper.playChime();
      if (_autoVoiceEnabled) {
        _speakMessage(response);
      }
    }
  }

  void _copyToClipboard(String text, String confirmation) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(confirmation),
        backgroundColor: AppColors.primary,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _exportCsv(String csvContent, String filename, dynamic state) {
    Clipboard.setData(ClipboardData(text: csvContent));
    SoundHelper.exportCsvFile(filename, csvContent);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(state.tr('aiExportSuccess')),
        backgroundColor: AppColors.statusCompleted,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showApiKeyDialog() {
    final state = AppStateProvider.read(context);
    final keyCtrl = TextEditingController(text: state.geminiApiKey ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AppStateProvider(
        notifier: state,
        child: AlertDialog(
        backgroundColor: const Color(0xFF111827),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0x3300E5FF), width: 1.2),
        ),
        title: Row(
          children: [
            const Icon(Icons.key_rounded, color: AppColors.liquidCyanNeon, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                state.tr('configureApiKey'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              state.tr('apiKeyNotice'),
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: keyCtrl,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: InputDecoration(
                hintText: 'AIzaSy...',
                hintStyle: const TextStyle(color: AppColors.textMuted),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear, size: 16),
                  onPressed: () => keyCtrl.clear(),
                ),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.liquidCyanNeon,
                side: const BorderSide(color: Color(0x5500E5FF)),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              icon: const Icon(Icons.open_in_new_rounded, size: 15),
              label: Text(state.tr('getFreeKeyBtn'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              onPressed: () => UrlLauncherHelper.openUrl('https://aistudio.google.com'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(state.tr('cancel'), style: const TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              state.setGeminiApiKey(keyCtrl.text);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(keyCtrl.text.trim().isNotEmpty ? 'Gemini API Key saved.' : 'Key cleared. Using Local Station Analytics.'),
                  backgroundColor: AppColors.statusCompleted,
                ),
              );
            },
            child: Text(state.tr('save')),
          ),
        ],
      ),
    ),
  );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    final media = MediaQuery.of(context);
    final isDesktop = media.size.width >= 900;
    final hasKey = state.geminiApiKey != null && state.geminiApiKey!.isNotEmpty;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: isDesktop ? 620 : double.infinity,
          maxHeight: media.size.height * 0.90,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.vertical(
              top: const Radius.circular(24),
              bottom: isDesktop ? const Radius.circular(24) : Radius.zero,
            ),
            border: Border.all(color: AppColors.cardBorder, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.6),
                blurRadius: 25,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            children: [
              // 1. Header Bar
              _buildHeader(context, state, hasKey),

              // Super AI Mode Selector (Live Telemetry vs Chat) for Staff/Admin
              if (state.currentRole != UserRole.customer)
                _buildSuperAiTabBar(state),

              if (state.currentRole != UserRole.customer && _activeSuperAiTab == 1) ...[
                // Tab 1: Live Staff Telemetry & Event Stream with Quick Inline Edits
                Expanded(
                  child: _buildLiveTelemetryStreamView(context, state),
                ),
              ] else ...[
                // Tab 0: AI Operations Chat & Analytics
                if (state.currentRole != UserRole.customer)
                  _buildWatchdogBanner(context, state),

                // 2. Horizontally scrollable quick-prompt chips
                _buildQuickPromptChips(state),

                const Divider(height: 1, color: Color(0xFF1E293B)),

                // 3. Chat Messages List
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    itemCount: _messages.length,
                    itemBuilder: (ctx, idx) => _buildMessageBubble(_messages[idx], state),
                  ),
                ),

                // 4. Thinking Loading Indicator
                if (_isLoading)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.liquidCyanNeon),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          state.tr('aiThinking'),
                          style: const TextStyle(fontSize: 11, color: AppColors.liquidCyanNeon, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),

                // 5. Input Bar
                _buildInputBar(state),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, dynamic state, bool hasKey) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      decoration: const BoxDecoration(
        color: Color(0xFF111827),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(bottom: BorderSide(color: Color(0xFF1E293B))),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF007791), Color(0xFF00E5FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: AppColors.liquidCyanNeon.withOpacity(0.3),
                  blurRadius: 8,
                ),
              ],
            ),
            child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  state.currentRole == UserRole.customer
                      ? state.tr('aiConciergeTitle')
                      : state.tr('aiExecutiveTitle'),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Colors.white),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: (hasKey ? const Color(0xFF10B981) : AppColors.liquidCyanNeon).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                            color: (hasKey ? const Color(0xFF10B981) : AppColors.liquidCyanNeon).withOpacity(0.4),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.circle,
                              size: 5,
                              color: hasKey ? const Color(0xFF10B981) : AppColors.liquidCyanNeon,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                hasKey ? state.tr('aiCloudEngineBadge') : state.tr('aiLocalEngineBadge'),
                                style: TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w800,
                                  color: hasKey ? const Color(0xFF10B981) : AppColors.liquidCyanNeon,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  state.currentRole == UserRole.customer
                      ? state.tr('aiConciergeSub')
                      : state.tr('aiExecutiveSub'),
                  style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 30, height: 30),
            icon: Icon(
              _autoVoiceEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
              size: 18,
              color: _autoVoiceEnabled ? AppColors.liquidCyanNeon : AppColors.textMuted,
            ),
            tooltip: state.tr('aiVoiceMode'),
            onPressed: () {
              setState(() {
                _autoVoiceEnabled = !_autoVoiceEnabled;
                if (!_autoVoiceEnabled) {
                  _stopSpeaking();
                }
              });
            },
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 30, height: 30),
            icon: const Icon(Icons.refresh_rounded, size: 18, color: AppColors.liquidCyanNeon),
            tooltip: state.tr('refresh'),
            onPressed: () async {
              await state.loadData();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.tr('refresh')),
                    backgroundColor: AppColors.statusCompleted,
                    duration: const Duration(seconds: 1),
                  ),
                );
              }
            },
          ),
          if (state.currentRole != UserRole.customer)
            IconButton(
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 30, height: 30),
              icon: const Icon(Icons.key_rounded, size: 18, color: AppColors.liquidCyanNeon),
              tooltip: state.tr('configureApiKey'),
              onPressed: _showApiKeyDialog,
            ),
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 30, height: 30),
            icon: const Icon(Icons.cleaning_services_rounded, size: 16, color: AppColors.textMuted),
            tooltip: state.tr('clearChat'),
            onPressed: () {
              _stopSpeaking();
              final resetText = state.currentRole == UserRole.customer
                  ? state.tr('aiCustomerWelcomeMessage')
                  : state.tr('aiWelcomeMessage');
              setState(() {
                _messages.clear();
                _messages.add(_ChatMessage(isUser: false, text: resetText));
              });
            },
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 30, height: 30),
            icon: const Icon(Icons.close_rounded, size: 18, color: Colors.white70),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildWatchdogBanner(BuildContext context, dynamic state) {
    final alerts = BisheAiExecutiveService.generateWatchdogAlerts(state);
    if (alerts.isEmpty) return const SizedBox.shrink();

    final hasDanger = alerts.any((a) => a.severity == WatchdogSeverity.danger);
    final color = hasDanger ? const Color(0xFFEF4444) : const Color(0xFFF59E0B);
    final count = alerts.length;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          Icon(hasDanger ? Icons.warning_rounded : Icons.info_outline_rounded, color: color, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              state.tr('aiWatchdogAlertsActive').replaceAll('{count}', count.toString()),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          InkWell(
            onTap: () => _handleSend(state.tr('aiQueryWatchdog')),
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: color.withOpacity(0.5)),
              ),
              child: Text(
                state.tr('aiWatchdogBannerAction'),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickPromptChips(dynamic state) {
    final List<Map<String, String>> chips;
    final currentRole = state.currentRole as UserRole;

    switch (currentRole) {
      case UserRole.customer:
        chips = [
          {'label': state.tr('aiPromptCustomerPackages'), 'query': state.tr('aiQueryCustomerPackages')},
          {'label': state.tr('aiPromptCustomerWaitTime'), 'query': state.tr('aiQueryCustomerWaitTime')},
          {'label': state.tr('aiPromptCustomerLoyalty'), 'query': state.tr('aiQueryCustomerLoyalty')},
          {'label': state.tr('aiPromptCustomerScratch'), 'query': state.tr('aiQueryCustomerScratch')},
          {'label': state.tr('aiPromptCustomerEvSafety'), 'query': state.tr('aiQueryCustomerEvSafety')},
          {'label': state.tr('aiPromptCustomerCarpet'), 'query': state.tr('aiQueryCustomerCarpet')},
          {'label': state.tr('aiPromptCustomerShower'), 'query': state.tr('aiQueryCustomerShower')},
        ];
        break;
      case UserRole.manager:
        chips = [
          {'label': state.tr('aiPromptWatchdog'), 'query': state.tr('aiQueryWatchdog')},
          {'label': state.tr('aiPromptBaySpeed'), 'query': state.tr('aiQueryBaySpeed')},
          {'label': state.tr('aiPromptOtpStatus'), 'query': state.tr('aiQueryOtpStatus')},
          {'label': state.tr('aiPromptWasherPairs'), 'query': state.tr('aiQueryWasherPairs')},
          {'label': state.tr('aiPromptShowersCount'), 'query': state.tr('aiQueryShowersCount')},
          {'label': state.tr('aiPromptPnL'), 'query': state.tr('aiQueryPnL')},
        ];
        break;
      case UserRole.cashier:
        chips = [
          {'label': state.tr('aiPromptWatchdog'), 'query': state.tr('aiQueryWatchdog')},
          {'label': state.tr('aiPromptUnsettled'), 'query': state.tr('aiQueryUnsettled')},
          {'label': state.tr('aiPromptShowersCount'), 'query': state.tr('aiQueryShowersCount')},
          {'label': state.tr('aiPromptCashDrawer'), 'query': state.tr('aiQueryCashDrawer')},
          {'label': state.tr('aiPromptCars'), 'query': state.tr('aiQueryCars')},
        ];
        break;
      case UserRole.storekeeper:
        chips = [
          {'label': state.tr('aiPromptEmptyExchange'), 'query': state.tr('aiQueryEmptyExchange')},
          {'label': state.tr('aiPromptAssetHealth'), 'query': state.tr('aiQueryAssetHealth')},
          {'label': state.tr('aiPromptConsumableReorder'), 'query': state.tr('aiQueryConsumableReorder')},
          {'label': state.tr('aiPromptYield'), 'query': state.tr('aiQueryYield')},
        ];
        break;
      case UserRole.accountant:
        chips = [
          {'label': state.tr('aiPromptPnL'), 'query': state.tr('aiQueryPnL')},
          {'label': state.tr('aiPromptBankReconciliation'), 'query': state.tr('aiQueryBankReconciliation')},
          {'label': state.tr('aiPromptVatSummary'), 'query': state.tr('aiQueryVatSummary')},
          {'label': state.tr('aiPromptWashers'), 'query': state.tr('aiQueryWashers')},
        ];
        break;
      case UserRole.admin:
        chips = [
          {'label': state.tr('aiPromptPnL'), 'query': state.tr('aiQueryPnL')},
          {'label': state.tr('aiPromptWatchdog'), 'query': state.tr('aiQueryWatchdog')},
          {'label': state.tr('aiPromptCars'), 'query': state.tr('aiQueryCars')},
          {'label': state.tr('aiPromptWashers'), 'query': state.tr('aiQueryWashers')},
          {'label': state.tr('aiPromptYield'), 'query': state.tr('aiQueryYield')},
          {'label': state.tr('aiPromptAssetHealth'), 'query': state.tr('aiQueryAssetHealth')},
          {'label': state.tr('aiPromptAlerts'), 'query': state.tr('aiQueryAlerts')},
        ];
        break;
    }

    return Container(
      color: const Color(0xFF0F172A),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: chips.map((chip) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ActionChip(
                backgroundColor: const Color(0xFF1E293B),
                side: const BorderSide(color: Color(0x4400E5FF)),
                label: Text(
                  chip['label']!,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
                ),
                onPressed: () => _handleSend(chip['query']),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(_ChatMessage message, dynamic state) {
    final isUser = message.isUser;
    final hasTable = !isUser && message.text.contains('|') && message.text.contains('\n|');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.liquidCyanNeon.withOpacity(0.5)),
              ),
              child: const Icon(Icons.auto_awesome_rounded, color: AppColors.liquidCyanNeon, size: 14),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isUser ? AppColors.primaryDark : const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(14).copyWith(
                  bottomLeft: !isUser ? Radius.zero : const Radius.circular(14),
                  bottomRight: isUser ? Radius.zero : const Radius.circular(14),
                ),
                border: Border.all(
                  color: isUser ? AppColors.primaryLight.withOpacity(0.4) : const Color(0xFF334155),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isUser)
                    SelectableText(
                      message.text,
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.4,
                        color: Colors.white,
                        fontFamily: 'NotoSansEthiopic',
                      ),
                    )
                  else
                    _buildStructuredAiMessage(message.text, state, context),
                  if (!isUser) ...[
                    const SizedBox(height: 10),
                    const Divider(height: 1, color: Color(0xFF334155)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        // Listen / Stop Audio
                        InkWell(
                          borderRadius: BorderRadius.circular(6),
                          onTap: () {
                            if (_speakingText == message.text) {
                              _stopSpeaking();
                            } else {
                              _speakMessage(message.text);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: (_speakingText == message.text
                                      ? Colors.redAccent
                                      : AppColors.liquidCyanNeon)
                                  .withOpacity(0.12),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: (_speakingText == message.text
                                        ? Colors.redAccent
                                        : AppColors.liquidCyanNeon)
                                    .withOpacity(0.35),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _speakingText == message.text
                                      ? Icons.stop_rounded
                                      : Icons.volume_up_rounded,
                                  size: 13,
                                  color: _speakingText == message.text
                                      ? Colors.redAccent
                                      : AppColors.liquidCyanNeon,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _speakingText == message.text
                                      ? state.tr('aiStopAudio')
                                      : state.tr('aiListen'),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: _speakingText == message.text
                                        ? Colors.redAccent
                                        : AppColors.liquidCyanNeon,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Copy Text
                        InkWell(
                          borderRadius: BorderRadius.circular(6),
                          onTap: () => _copyToClipboard(message.text, state.tr('aiCopiedToast')),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F172A),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFF334155)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.copy_rounded, size: 11, color: AppColors.textSecondary),
                                const SizedBox(width: 4),
                                Text(
                                  state.tr('aiCopyAll'),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Export CSV if table exists in message
                        if (hasTable)
                          InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () {
                              final blocks = _parseMarkdownBlocks(message.text);
                              final tables = blocks.whereType<_TableBlock>().toList();
                              if (tables.isNotEmpty) {
                                final csv = tables.map((t) => t.toCsv()).join('\n\n');
                                _exportCsv(csv, 'bishe_export_${DateTime.now().millisecondsSinceEpoch}.csv', state);
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.statusCompleted.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: AppColors.statusCompleted.withOpacity(0.4)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.download_rounded, size: 12, color: AppColors.statusCompleted),
                                  const SizedBox(width: 4),
                                  Text(
                                    state.tr('aiExportCsv'),
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.statusCompleted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        // Copy Table if table exists in message
                        if (hasTable)
                          InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () {
                              final blocks = _parseMarkdownBlocks(message.text);
                              final tables = blocks.whereType<_TableBlock>().toList();
                              if (tables.isNotEmpty) {
                                final txt = tables.map((t) => t.toPlainText()).join('\n\n');
                                _copyToClipboard(txt, state.tr('aiCopiedToast'));
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F172A),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: const Color(0xFF334155)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.table_chart_rounded, size: 12, color: AppColors.liquidCyanNeon),
                                  const SizedBox(width: 4),
                                  Text(
                                    state.tr('aiCopyTable'),
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.liquidCyanNeon,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.person, color: Colors.white, size: 14),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStructuredAiMessage(String rawText, dynamic state, BuildContext context) {
    final blocks = _parseMarkdownBlocks(rawText);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: blocks.map((block) {
        if (block is _HeaderBlock) {
          return _buildHeaderBlock(block);
        } else if (block is _KpiStripBlock) {
          return _buildKpiStripBlock(block);
        } else if (block is _TableBlock) {
          return _buildTableBlock(block, state);
        } else if (block is _BulletBlock) {
          return _buildBulletBlock(block);
        } else if (block is _CalloutBlock) {
          return _buildCalloutBlock(block);
        } else if (block is _ParagraphBlock) {
          return _buildParagraphBlock(block);
        } else if (block is _ActionBlock) {
          return _buildActionBlock(block, context);
        }
        return const SizedBox.shrink();
      }).toList(),
    );
  }

  Widget _buildActionBlock(_ActionBlock block, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            if (block.action == 'open_booking') {
              final nav = Navigator.of(context, rootNavigator: true);
              Navigator.of(context).pop();
              nav.push(
                MaterialPageRoute(
                  builder: (_) => const NewBookingScreen(),
                ),
              );
            }
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF007791), AppColors.liquidCyanNeon],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColors.liquidCyanNeon.withOpacity(0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.touch_app_rounded, color: Color(0xFF021B2B), size: 18),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    block.label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF021B2B),
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.arrow_forward_rounded, color: Color(0xFF021B2B), size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<_AiBlock> _parseMarkdownBlocks(String rawText) {
    final List<_AiBlock> blocks = [];
    final lines = rawText.split('\n');
    int i = 0;

    while (i < lines.length) {
      final line = lines[i].trim();

      if (line.isEmpty) {
        i++;
        continue;
      }

      // Action button block: [label](action:target)
      final actionMatch = RegExp(r'\[([^\]]+)\]\(action:([a-zA-Z0-9_]+)\)').firstMatch(line);
      if (actionMatch != null) {
        blocks.add(_ActionBlock(actionMatch.group(1)!, actionMatch.group(2)!));
        i++;
        continue;
      }

      // 1. Header 3 or 4
      if (line.startsWith('### ')) {
        blocks.add(_HeaderBlock(3, line.substring(4).trim()));
        i++;
        continue;
      }
      if (line.startsWith('#### ')) {
        blocks.add(_HeaderBlock(4, line.substring(5).trim()));
        i++;
        continue;
      }

      // 2. Callout / Quote (starts with '>' or '⚠️ *[')
      if (line.startsWith('>') || line.startsWith('⚠️ *[')) {
        final calloutText = line.startsWith('>') ? line.substring(1).trim() : line;
        blocks.add(_CalloutBlock(calloutText));
        i++;
        continue;
      }

      // 3. KPI summary line (e.g. *Total Registered: **10** | Completed: **8** ...*)
      if (line.startsWith('*') && line.endsWith('*') && line.contains('|') && !line.contains(':---')) {
        final inner = line.substring(1, line.length - 1).trim();
        final parts = inner.split('|');
        if (parts.length >= 2 && parts.any((p) => p.contains(':'))) {
          final items = <Map<String, String>>[];
          for (final part in parts) {
            final colIdx = part.indexOf(':');
            if (colIdx != -1) {
              final label = part.substring(0, colIdx).replaceAll('**', '').trim();
              final val = part.substring(colIdx + 1).replaceAll('**', '').trim();
              items.add({'label': label, 'value': val});
            } else {
              items.add({'label': '', 'value': part.replaceAll('**', '').trim()});
            }
          }
          blocks.add(_KpiStripBlock(items));
          i++;
          continue;
        }
      }

      // 4. Markdown Table
      if (line.startsWith('|') && line.endsWith('|')) {
        final tableLines = <String>[];
        while (i < lines.length && lines[i].trim().startsWith('|') && lines[i].trim().endsWith('|')) {
          tableLines.add(lines[i].trim());
          i++;
        }

        if (tableLines.length >= 2) {
          final headerLine = tableLines[0];
          final headers = headerLine
              .substring(1, headerLine.length - 1)
              .split('|')
              .map((c) => c.trim())
              .toList();

          final rows = <List<String>>[];
          for (int t = 1; t < tableLines.length; t++) {
            final rLine = tableLines[t];
            // Skip separator line | :--- | :--- |
            if (RegExp(r'^\|[\s\-:]+\|\s*$').hasMatch(rLine)) {
              continue;
            }
            final cells = rLine
                .substring(1, rLine.length - 1)
                .split('|')
                .map((c) => c.trim())
                .toList();

            while (cells.length < headers.length) {
              cells.add('');
            }
            rows.add(cells.take(headers.length).toList());
          }

          blocks.add(_TableBlock(headers, rows));
          continue;
        }
      }

      // 5. Bullet item
      if (line.startsWith('- ') || line.startsWith('* ') || line.startsWith('• ')) {
        final bulletText = line.substring(2).trim();
        blocks.add(_BulletBlock(bulletText));
        i++;
        continue;
      }

      // 6. Default: Paragraph
      blocks.add(_ParagraphBlock(line));
      i++;
    }

    return blocks;
  }

  Widget _buildHeaderBlock(_HeaderBlock block) {
    return Padding(
      padding: EdgeInsets.only(top: block.level == 3 ? 12 : 8, bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 3.5,
            height: block.level == 3 ? 16 : 13,
            decoration: BoxDecoration(
              color: block.level == 3 ? AppColors.liquidCyanNeon : AppColors.primaryLight,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              block.text,
              style: TextStyle(
                fontSize: block.level == 3 ? 13.5 : 12,
                fontWeight: FontWeight.w800,
                color: block.level == 3 ? Colors.white : AppColors.liquidCyanNeon,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiStripBlock(_KpiStripBlock block) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: block.items.map((item) {
            final label = item['label'] ?? '';
            final val = item['value'] ?? '';
            return Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF141E33), Color(0xFF0F172A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0x4400E5FF)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (label.isNotEmpty)
                    Text(
                      label,
                      style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: AppColors.textMuted),
                    ),
                  const SizedBox(height: 2),
                  Text(
                    val,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: AppColors.liquidCyanNeon),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTableBlock(_TableBlock block, dynamic state) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF0B132B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Action Header above the table
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: const BoxDecoration(
              color: Color(0xFF162038),
              borderRadius: BorderRadius.vertical(top: Radius.circular(11)),
              border: Border(bottom: BorderSide(color: Color(0xFF1E293B))),
            ),
            child: Row(
              children: [
                const Icon(Icons.table_chart_rounded, size: 13, color: AppColors.liquidCyanNeon),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    state.tr('aiTableHint'),
                    style: const TextStyle(fontSize: 9.5, color: AppColors.textMuted, fontStyle: FontStyle.italic),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                InkWell(
                  onTap: () {
                    final csv = block.toCsv();
                    _exportCsv(csv, 'bishe_report_${DateTime.now().millisecondsSinceEpoch}.csv', state);
                  },
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.statusCompleted.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppColors.statusCompleted.withOpacity(0.4)),
                    ),
                    child: const Icon(Icons.download_rounded, size: 13, color: AppColors.statusCompleted),
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: () {
                    final txt = block.toPlainText();
                    _copyToClipboard(txt, state.tr('aiCopiedToast'));
                  },
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: const Color(0xFF334155)),
                    ),
                    child: const Icon(Icons.copy_rounded, size: 12, color: AppColors.liquidCyanNeon),
                  ),
                ),
              ],
            ),
          ),
          // Horizontally Scrollable Table
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Table(
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                columnWidths: {
                  for (int i = 0; i < block.headers.length; i++)
                    i: const IntrinsicColumnWidth(),
                },
                children: [
                  // Header row
                  TableRow(
                    decoration: const BoxDecoration(
                      color: Color(0xFF1E293B),
                      borderRadius: BorderRadius.all(Radius.circular(6)),
                    ),
                    children: block.headers.map((h) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      child: Text(
                        h.replaceAll('**', '').trim(),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.liquidCyanNeon,
                          letterSpacing: 0.3,
                        ),
                      ),
                    )).toList(),
                  ),
                  // Data rows
                  for (int rIdx = 0; rIdx < block.rows.length; rIdx++)
                    TableRow(
                      decoration: BoxDecoration(
                        color: rIdx % 2 == 1 ? const Color(0xFF131D31) : Colors.transparent,
                        border: const Border(bottom: BorderSide(color: Color(0xFF1E293B), width: 0.8)),
                      ),
                      children: block.rows[rIdx].map((cell) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        child: _buildCellWidget(cell.trim()),
                      )).toList(),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCellWidget(String rawCell) {
    final cell = rawCell.trim();
    final upper = cell.toUpperCase();

    // Monospace code / license plate: `3-B12345` or WALK-IN
    if (cell.startsWith('`') && cell.endsWith('`')) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.black45,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: const Color(0x5500E5FF)),
        ),
        child: Text(
          cell.replaceAll('`', ''),
          style: const TextStyle(fontSize: 10.5, fontFamily: 'monospace', fontWeight: FontWeight.bold, color: Colors.white),
        ),
      );
    }

    // Completed / Healthy / Paid / On Duty Tag
    if (upper.contains('COMPLETED') || upper.contains('HEALTHY') || upper.contains('ON DUTY') || upper.contains('PAID')) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0x2210B981),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: const Color(0x6610B981)),
        ),
        child: Text(
          cell.replaceAll('**', ''),
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF34D399)),
        ),
      );
    }

    // Pending / In Queue / Re-order Tag
    if (upper.contains('PENDING') || upper.contains('IN QUEUE') || upper.contains('RE-ORDER') || upper.contains('OFF DUTY')) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0x22F59E0B),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: const Color(0x66F59E0B)),
        ),
        child: Text(
          cell.replaceAll('**', ''),
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFFBBF24)),
        ),
      );
    }

    // Type A Tag
    if (upper.contains('TYPE A') || upper.contains('AUTOMOBILE') || upper.contains('SEDAN')) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0x226366F1),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: const Color(0x666366F1)),
        ),
        child: Text(
          cell.replaceAll('**', ''),
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF818CF8)),
        ),
      );
    }

    // Type B Tag
    if (upper.contains('TYPE B') || upper.contains('SUV') || upper.contains('MINIBUS')) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0x220EA5E9),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: const Color(0x660EA5E9)),
        ),
        child: Text(
          cell.replaceAll('**', ''),
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF38BDF8)),
        ),
      );
    }

    // Type C Tag
    if (upper.contains('TYPE C') || upper.contains('TRUCK')) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0x22EC4899),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: const Color(0x66EC4899)),
        ),
        child: Text(
          cell.replaceAll('**', ''),
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFF472B6)),
        ),
      );
    }

    // Default cell text with RichText (supports bold ** and ETB)
    return SelectableText.rich(
      _buildRichSpan(
        cell,
        defaultColor: cell.contains('ETB') ? Colors.white : AppColors.textPrimary,
        fontSize: 11,
      ),
    );
  }

  Widget _buildBulletBlock(_BulletBlock block) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '•',
            style: TextStyle(color: AppColors.liquidCyanNeon, fontSize: 13, height: 1.3),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SelectableText.rich(
              _buildRichSpan(block.text, fontSize: 11.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalloutBlock(_CalloutBlock block) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0x1800E5FF),
        borderRadius: BorderRadius.circular(8),
        border: const Border(left: BorderSide(color: AppColors.liquidCyanNeon, width: 3)),
      ),
      child: SelectableText.rich(
        _buildRichSpan(
          block.text,
          defaultColor: const Color(0xFFE2E8F0),
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _buildParagraphBlock(_ParagraphBlock block) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: SelectableText.rich(
        _buildRichSpan(block.text, fontSize: 12),
      ),
    );
  }

  TextSpan _buildRichSpan(
    String text, {
    Color? defaultColor,
    double fontSize = 12.0,
  }) {
    final spans = <InlineSpan>[];
    final regex = RegExp(r'(\*\*.*?\*\*|`.*?`)');
    int lastEnd = 0;

    for (final match in regex.allMatches(text)) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(
          text: text.substring(lastEnd, match.start),
          style: TextStyle(
            color: defaultColor ?? AppColors.textPrimary,
            fontSize: fontSize,
            fontFamily: 'NotoSansEthiopic',
            height: 1.4,
          ),
        ));
      }
      final matchedText = match.group(0)!;
      if (matchedText.startsWith('**') && matchedText.endsWith('**')) {
        spans.add(TextSpan(
          text: matchedText.substring(2, matchedText.length - 2),
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: fontSize,
            fontFamily: 'NotoSansEthiopic',
            height: 1.4,
          ),
        ));
      } else if (matchedText.startsWith('`') && matchedText.endsWith('`')) {
        spans.add(TextSpan(
          text: matchedText.substring(1, matchedText.length - 1),
          style: TextStyle(
            color: AppColors.liquidCyanNeon,
            fontFamily: 'monospace',
            fontWeight: FontWeight.bold,
            fontSize: fontSize - 0.5,
          ),
        ));
      }
      lastEnd = match.end;
    }

    if (lastEnd < text.length) {
      spans.add(TextSpan(
        text: text.substring(lastEnd),
        style: TextStyle(
          color: defaultColor ?? AppColors.textPrimary,
          fontSize: fontSize,
          fontFamily: 'NotoSansEthiopic',
          height: 1.4,
        ),
      ));
    }

    return TextSpan(children: spans);
  }

  Widget _buildInputBar(dynamic state) {
    return Container(
      padding: EdgeInsets.fromLTRB(12, 8, 12, MediaQuery.of(context).viewInsets.bottom + 10),
      decoration: const BoxDecoration(
        color: Color(0xFF111827),
        border: Border(top: BorderSide(color: Color(0xFF1E293B))),
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              _isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
              size: 20,
              color: _isListening ? Colors.redAccent : AppColors.liquidCyanNeon,
            ),
            tooltip: _isListening ? state.tr('aiMicListening') : state.tr('aiMicTooltip'),
            onPressed: _toggleListening,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: TextField(
              controller: _inputController,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: InputDecoration(
                hintText: _isListening
                    ? state.tr('aiMicListening')
                    : (state.currentRole == UserRole.customer
                        ? state.tr('askAiCustomerHint')
                        : state.tr('askAiHint')),
                hintStyle: TextStyle(
                  fontSize: 12,
                  color: _isListening ? Colors.redAccent : AppColors.textMuted,
                  fontStyle: _isListening ? FontStyle.italic : FontStyle.normal,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                filled: true,
                fillColor: const Color(0xFF1E293B),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    color: _isListening ? Colors.redAccent : const Color(0xFF334155),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    color: _isListening ? Colors.redAccent : const Color(0xFF334155),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    color: _isListening ? Colors.redAccent : AppColors.liquidCyanNeon,
                    width: 1.5,
                  ),
                ),
              ),
              onSubmitted: (_) => _handleSend(),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            style: IconButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.send_rounded, size: 18),
            onPressed: () => _handleSend(),
          ),
        ],
      ),
    );
  }

  Widget _buildSuperAiTabBar(dynamic state) {
    final actionsCount = (state.recentStaffActions as List).length;
    final mistakeCount = (state.recentStaffActions as List).where((a) => (a as StaffActionEvent).isPotentialMistake).length;

    return Container(
      color: const Color(0xFF1E293B),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: ChoiceChip(
              showCheckmark: false,
              avatar: const Icon(Icons.auto_awesome_rounded, size: 16, color: AppColors.liquidCyanNeon),
              label: Center(
                child: Text(
                  state.tr('aiExecutiveChat'),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: _activeSuperAiTab == 0 ? FontWeight.w800 : FontWeight.w600,
                    color: _activeSuperAiTab == 0 ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ),
              selected: _activeSuperAiTab == 0,
              selectedColor: const Color(0xFF0F172A),
              backgroundColor: const Color(0xFF111827),
              onSelected: (val) {
                if (val) setState(() => _activeSuperAiTab = 0);
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ChoiceChip(
              showCheckmark: false,
              avatar: const Icon(Icons.stream_rounded, size: 16, color: Colors.redAccent),
              label: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      state.tr('liveStaffTelemetry'),
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: _activeSuperAiTab == 1 ? FontWeight.w800 : FontWeight.w600,
                        color: _activeSuperAiTab == 1 ? Colors.white : AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: mistakeCount > 0 ? Colors.redAccent : AppColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      mistakeCount > 0 ? '$actionsCount ($mistakeCount ⚠️)' : '$actionsCount',
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                ],
              ),
              selected: _activeSuperAiTab == 1,
              selectedColor: const Color(0xFF0F172A),
              backgroundColor: const Color(0xFF111827),
              onSelected: (val) {
                if (val) setState(() => _activeSuperAiTab = 1);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStationVitalsPulseBar(BuildContext context, dynamic state) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildVitalItem(
              icon: Icons.payments_rounded,
              color: AppColors.cashGreen,
              label: state.tr('stationVitalsRevenue'),
              value: '${state.todayGrossRevenue.toStringAsFixed(0)} ETB',
            ),
          ),
          Container(height: 26, width: 1, color: const Color(0xFF1E293B)),
          Expanded(
            child: _buildVitalItem(
              icon: Icons.timer_outlined,
              color: AppColors.liquidCyanNeon,
              label: state.tr('stationVitalsTurnaround'),
              value: '${state.averageTurnaroundMinutes.toStringAsFixed(0)}m',
            ),
          ),
          Container(height: 26, width: 1, color: const Color(0xFF1E293B)),
          Expanded(
            child: _buildVitalItem(
              icon: Icons.verified_user_rounded,
              color: const Color(0xFF10B981),
              label: state.tr('stationVitalsCompliance'),
              value: '${state.todayComplianceScore.toStringAsFixed(0)}%',
            ),
          ),
          Container(height: 26, width: 1, color: const Color(0xFF1E293B)),
          Expanded(
            child: _buildVitalItem(
              icon: Icons.local_car_wash_rounded,
              color: const Color(0xFFF59E0B),
              label: state.tr('stationVitalsActiveBays'),
              value: state.activeBaysSummary.toString(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVitalItem({
    required IconData icon,
    required Color color,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 12, color: color),
              const SizedBox(width: 3),
              Flexible(
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 9, color: AppColors.textMuted),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildAiMentorBanner(BuildContext context, dynamic state) {
    final String? insight = state.autonomousOperationalInsight;
    if (insight == null || insight.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF0C243B),
            Color(0xFF111827),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.liquidCyanNeon.withOpacity(0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: AppColors.liquidCyanNeon.withOpacity(0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.psychology_rounded, color: AppColors.liquidCyanNeon, size: 16),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      state.tr('aiMentorTitle'),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: AppColors.liquidCyanNeon,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'LIVE',
                        style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Color(0xFF10B981)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  insight,
                  style: const TextStyle(fontSize: 10.5, color: Colors.white, height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveTelemetryStreamView(BuildContext context, dynamic state) {
    final List<StaffActionEvent> allActions = (state.recentStaffActions as List).cast<StaffActionEvent>();
    final filtered = allActions.where((a) {
      if (_telemetryFilter == 'carWash') {
        return a.category == StaffActionCategory.vehicleBooking;
      } else if (_telemetryFilter == 'carpet') {
        return a.category == StaffActionCategory.carpetBooking;
      } else if (_telemetryFilter == 'retail') {
        return a.category == StaffActionCategory.retailSale;
      } else if (_telemetryFilter == 'shower') {
        return a.category == StaffActionCategory.showerService;
      } else if (_telemetryFilter == 'adminGov') {
        return a.category == StaffActionCategory.adminGovernance;
      } else if (_telemetryFilter == 'mistakes') {
        return a.isPotentialMistake;
      } else if (_telemetryFilter == 'bookings') {
        return a.category == StaffActionCategory.vehicleBooking || a.category == StaffActionCategory.carpetBooking;
      } else if (_telemetryFilter == 'payments') {
        return a.category == StaffActionCategory.paymentProcessing;
      } else if (_telemetryFilter == 'retail_shower') {
        return a.category == StaffActionCategory.retailSale || a.category == StaffActionCategory.showerService;
      }
      return true;
    }).toList();

    return Column(
      children: [
        // 1. Station Vitals Pulse Bar
        _buildStationVitalsPulseBar(context, state),

        // 2. Autonomous AI Operational Mentor Banner
        _buildAiMentorBanner(context, state),

        // 3. Filter Chips Toolbar
        Container(
          color: const Color(0xFF111827),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildTelemetryFilterChip('all', '${state.tr("filterAllEvents")} (${allActions.length})'),
                const SizedBox(width: 6),
                _buildTelemetryFilterChip(
                  'carWash',
                  '${state.tr("filterCarWash")} (${allActions.where((a) => a.category == StaffActionCategory.vehicleBooking).length})',
                ),
                const SizedBox(width: 6),
                _buildTelemetryFilterChip(
                  'carpet',
                  '${state.tr("filterCarpet")} (${allActions.where((a) => a.category == StaffActionCategory.carpetBooking).length})',
                ),
                const SizedBox(width: 6),
                _buildTelemetryFilterChip(
                  'retail',
                  '${state.tr("filterRetail")} (${allActions.where((a) => a.category == StaffActionCategory.retailSale).length})',
                ),
                const SizedBox(width: 6),
                _buildTelemetryFilterChip(
                  'shower',
                  '${state.tr("filterShower")} (${allActions.where((a) => a.category == StaffActionCategory.showerService).length})',
                ),
                const SizedBox(width: 6),
                _buildTelemetryFilterChip(
                  'adminGov',
                  '${state.tr("filterAdminGov")} (${allActions.where((a) => a.category == StaffActionCategory.adminGovernance).length})',
                ),
                const SizedBox(width: 6),
                _buildTelemetryFilterChip(
                  'mistakes',
                  '${state.tr("filterMistakesOnly")} (${allActions.where((a) => a.isPotentialMistake).length})',
                  isWarning: true,
                ),
              ],
            ),
          ),
        ),

        // 4. Quick AI Audit Action
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.liquidCyanNeon.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.psychology_rounded, color: AppColors.liquidCyanNeon, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  state.tr('auditStaffOperations'),
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Colors.white),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  elevation: 0,
                ),
                onPressed: () {
                  setState(() => _activeSuperAiTab = 0);
                  _handleSend(
                    'Audit all staff clicks, bookings, payments, and actions today in detail. Identify any staff mistakes, missing receipts or slips, and provide exact coaching guidance.',
                  );
                },
                child: Text(state.tr('askAiAuditAction'), style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),

        // 5. Events List or Empty State
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.radar_rounded, size: 48, color: AppColors.textMuted),
                        const SizedBox(height: 12),
                        Text(
                          state.tr('noStaffActionsRecorded'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  itemCount: filtered.length,
                  itemBuilder: (ctx, idx) => _buildStaffActionCard(context, state, filtered[idx]),
                ),
        ),
      ],
    );
  }

  Widget _buildTelemetryFilterChip(String key, String label, {bool isWarning = false}) {
    final isSelected = _telemetryFilter == key;
    return ChoiceChip(
      showCheckmark: false,
      label: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
          color: isSelected
              ? Colors.white
              : (isWarning ? Colors.redAccent.shade100 : AppColors.textSecondary),
        ),
      ),
      selected: isSelected,
      selectedColor: isWarning ? Colors.red.shade900 : AppColors.primary,
      backgroundColor: const Color(0xFF1E293B),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      onSelected: (val) {
        if (val) setState(() => _telemetryFilter = key);
      },
    );
  }

  Widget _buildStaffActionCard(BuildContext context, dynamic state, StaffActionEvent event) {
    Color roleColor;
    switch (event.role) {
      case UserRole.admin:
        roleColor = const Color(0xFFF59E0B);
        break;
      case UserRole.cashier:
        roleColor = const Color(0xFF10B981);
        break;
      case UserRole.manager:
        roleColor = const Color(0xFF6366F1);
        break;
      case UserRole.storekeeper:
        roleColor = const Color(0xFF2DD4BF);
        break;
      case UserRole.accountant:
        roleColor = const Color(0xFF38BDF8);
        break;
      default:
        roleColor = AppColors.primary;
    }

    final timeStr =
        '${event.timestamp.hour.toString().padLeft(2, '0')}:${event.timestamp.minute.toString().padLeft(2, '0')}:${event.timestamp.second.toString().padLeft(2, '0')}';

    final canEdit = event.category == StaffActionCategory.vehicleBooking ||
        event.category == StaffActionCategory.carpetBooking ||
        event.category == StaffActionCategory.paymentProcessing ||
        event.category == StaffActionCategory.retailSale ||
        event.category == StaffActionCategory.showerService;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: event.isPotentialMistake ? Colors.redAccent.withOpacity(0.6) : AppColors.cardBorder,
          width: event.isPotentialMistake ? 1.4 : 1.0,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _showDeepAuditInspector(context, state, event),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: roleColor.withOpacity(0.18),
                      child: Text(
                        event.staffName.isNotEmpty ? event.staffName[0].toUpperCase() : 'S',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: roleColor),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  event.staffName,
                                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Colors.white),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                decoration: BoxDecoration(
                                  color: roleColor.withOpacity(0.14),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  event.role.displayName,
                                  style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: roleColor),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            timeStr,
                            style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    if (canEdit)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0284C7),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                          ),
                          icon: const Icon(Icons.edit_note_rounded, size: 13),
                          label: Text(state.tr('fixStaffError'), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
                          onPressed: () {
                            if (event.category == StaffActionCategory.retailSale) {
                              _showQuickEditRetailDialog(context, state, event);
                            } else if (event.category == StaffActionCategory.showerService) {
                              _showQuickEditShowerDialog(context, state, event);
                            } else {
                              _showQuickEditBookingDialog(context, state, event);
                            }
                          },
                        ),
                      ),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 18),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  event.title,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
              ),

              // Price Intelligence Tag
              if (event.isNegotiatedPrice) ...[
                const SizedBox(height: 6),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.35)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.local_offer_rounded, size: 13, color: Color(0xFFF59E0B)),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          'Negotiated: ${event.actualCollectedPrice?.toStringAsFixed(0) ?? '0'} ETB (Catalog ${event.catalogStandardPrice?.toStringAsFixed(0) ?? '0'}, -${event.effectiveDiscount.toStringAsFixed(0)} ETB)',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFFF59E0B)),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ] else if (event.actualCollectedPrice != null) ...[
                const SizedBox(height: 6),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFF10B981).withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle_outline_rounded, size: 13, color: Color(0xFF10B981)),
                      const SizedBox(width: 4),
                      Text(
                        'Collected: ${event.actualCollectedPrice!.toStringAsFixed(0)} ETB',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF10B981)),
                      ),
                    ],
                  ),
                ),
              ],

              // Mentor Insight Tag
              if (event.mentorInsight != null && event.mentorInsight!.isNotEmpty) ...[
                const SizedBox(height: 5),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.liquidCyanNeon.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.liquidCyanNeon.withOpacity(0.25)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.lightbulb_rounded, size: 13, color: AppColors.liquidCyanNeon),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          event.mentorInsight!,
                          style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: AppColors.liquidCyanNeon),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Mistake Warning
              if (event.isPotentialMistake && event.anomalyWarning != null) ...[
                const SizedBox(height: 6),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.red.withOpacity(0.35)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 15),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Mistake Alert: ${event.anomalyWarning}',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.redAccent),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const Divider(height: 14, color: Color(0xFF1E293B)),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: event.stepTrail.map((step) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('• ', style: TextStyle(color: AppColors.liquidCyanNeon, fontWeight: FontWeight.bold)),
                          Expanded(
                            child: Text(
                              step,
                              style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary, height: 1.3),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),

              // Tap To Inspect Footnote
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: Row(
                  children: [
                    const Icon(Icons.visibility_outlined, size: 12, color: AppColors.liquidCyanNeon),
                    const SizedBox(width: 4),
                    Text(
                      state.tr('tapToInspectAudit'),
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.liquidCyanNeon),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeepAuditInspector(BuildContext context, dynamic state, StaffActionEvent event) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => _DeepAuditInspectorSheet(
        state: state,
        event: event,
        onAskAi: (prompt) {
          Navigator.pop(sheetCtx);
          setState(() => _activeSuperAiTab = 0);
          _handleSend(prompt);
        },
        onQuickEdit: () {
          Navigator.pop(sheetCtx);
          if (event.category == StaffActionCategory.retailSale) {
            _showQuickEditRetailDialog(context, state, event);
          } else if (event.category == StaffActionCategory.showerService) {
            _showQuickEditShowerDialog(context, state, event);
          } else {
            _showQuickEditBookingDialog(context, state, event);
          }
        },
      ),
    );
  }

  void _showQuickEditBookingDialog(BuildContext context, dynamic state, StaffActionEvent event) {
    final bookingId = event.relatedEntityId ?? event.metadata['bookingId']?.toString();
    final List<WashBooking> allBookings = (state.bookings as List).cast<WashBooking>();
    final booking = allBookings.where((b) => b.id == bookingId).firstOrNull;

    if (booking == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Target booking record not found or already archived.')),
      );
      return;
    }

    final plateCtrl = TextEditingController(text: booking.licensePlate);
    final phoneCtrl = TextEditingController(text: booking.customerPhone);
    final nameCtrl = TextEditingController(text: booking.customerName);
    final priceCtrl = TextEditingController(text: booking.totalPrice.toStringAsFixed(0));
    final refCtrl = TextEditingController(text: booking.payment.transactionRef ?? '');
    final reasonCtrl = TextEditingController();
    PaymentMethod selectedMethod = booking.payment.method;
    CarType selectedCarType = booking.carType;
    WashStatus selectedStatus = booking.status;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0x3300E5FF)),
          ),
          title: Row(
            children: [
              const Icon(Icons.edit_note_rounded, color: AppColors.liquidCyanNeon, size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quick Fix Booking #${booking.id}',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const Text(
                      'Super AI In-Dialog Correction',
                      style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: plateCtrl,
                          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                          decoration: InputDecoration(
                            labelText: state.tr('plateNumber'),
                            labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            filled: true,
                            fillColor: const Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: phoneCtrl,
                          style: const TextStyle(color: Colors.white, fontSize: 13),
                          decoration: InputDecoration(
                            labelText: state.tr('customerPhone'),
                            labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            filled: true,
                            fillColor: const Color(0xFF0F172A),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: priceCtrl,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: AppColors.cashGreen, fontSize: 13, fontWeight: FontWeight.bold),
                          decoration: InputDecoration(
                            labelText: 'Price (ETB)',
                            labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            filled: true,
                            fillColor: const Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<PaymentMethod>(
                          value: selectedMethod,
                          dropdownColor: const Color(0xFF0F172A),
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                          decoration: InputDecoration(
                            labelText: state.tr('paymentMethod'),
                            labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            filled: true,
                            fillColor: const Color(0xFF0F172A),
                          ),
                          items: const [
                            DropdownMenuItem(value: PaymentMethod.cash, child: Text('Cash')),
                            DropdownMenuItem(value: PaymentMethod.telebirr, child: Text('Telebirr')),
                            DropdownMenuItem(value: PaymentMethod.cbeBirr, child: Text('CBE Birr')),
                          ],
                          onChanged: (val) {
                            if (val != null) setDlgState(() => selectedMethod = val);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: refCtrl,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                    decoration: InputDecoration(
                      labelText: 'Digital Transfer Reference / CBE Ref',
                      labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      filled: true,
                      fillColor: const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<CarType>(
                          value: selectedCarType,
                          dropdownColor: const Color(0xFF0F172A),
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                          decoration: InputDecoration(
                            labelText: state.tr('carType'),
                            labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            filled: true,
                            fillColor: const Color(0xFF0F172A),
                          ),
                          items: CarType.values.map((c) => DropdownMenuItem(value: c, child: Text(c.displayName))).toList(),
                          onChanged: (val) {
                            if (val != null) setDlgState(() => selectedCarType = val);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<WashStatus>(
                          value: selectedStatus,
                          dropdownColor: const Color(0xFF0F172A),
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                          decoration: InputDecoration(
                            labelText: state.tr('status'),
                            labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            filled: true,
                            fillColor: const Color(0xFF0F172A),
                          ),
                          items: WashStatus.values.map((s) => DropdownMenuItem(value: s, child: Text(s.name.toUpperCase()))).toList(),
                          onChanged: (val) {
                            if (val != null) setDlgState(() => selectedStatus = val);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: reasonCtrl,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                    decoration: InputDecoration(
                      labelText: 'Staff Coaching Note / Reason',
                      hintText: 'e.g. Corrected plate typo from cashier',
                      labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                      hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      filled: true,
                      fillColor: const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: Text(state.tr('cancel'), style: const TextStyle(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () async {
                final price = double.tryParse(priceCtrl.text) ?? booking.totalPrice;
                Navigator.pop(dialogCtx);
                await state.correctBookingRecord(
                  bookingId: booking.id,
                  newPlate: plateCtrl.text.trim(),
                  newCustomerPhone: phoneCtrl.text.trim(),
                  newCustomerName: nameCtrl.text.trim(),
                  newPrice: price,
                  newPaymentMethod: selectedMethod,
                  newTransactionReference: refCtrl.text.trim(),
                  newCarType: selectedCarType,
                  newStatus: selectedStatus,
                  adminName: state.activeStaffFullName ?? 'Admin',
                  reason: reasonCtrl.text.trim().isNotEmpty ? reasonCtrl.text.trim() : 'Admin quick fix in Super AI',
                );

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✅ Booking record corrected successfully! Station totals updated live.'),
                    backgroundColor: AppColors.statusCompleted,
                  ),
                );
              },
              child: const Text('Save & Apply Fix', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _showQuickEditRetailDialog(BuildContext context, dynamic state, StaffActionEvent event) {
    final saleId = event.relatedEntityId ?? event.metadata['saleId']?.toString();
    final sale = state.retailSales.where((s) => s.id == saleId).firstOrNull;
    if (sale == null) return;

    final qtyCtrl = TextEditingController(text: '${sale.quantity}');
    final totalCtrl = TextEditingController(text: sale.totalAmount.toStringAsFixed(0));
    PaymentMethod method = sale.paymentMethod;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Fix Retail Sale #${sale.id}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: qtyCtrl,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'Quantity', labelStyle: TextStyle(color: Colors.white70)),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: totalCtrl,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: AppColors.cashGreen, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(labelText: 'Total Price (ETB)', labelStyle: TextStyle(color: Colors.white70)),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<PaymentMethod>(
                value: method,
                dropdownColor: const Color(0xFF0F172A),
                style: const TextStyle(color: Colors.white),
                items: const [
                  DropdownMenuItem(value: PaymentMethod.cash, child: Text('Cash')),
                  DropdownMenuItem(value: PaymentMethod.telebirr, child: Text('Telebirr')),
                  DropdownMenuItem(value: PaymentMethod.cbeBirr, child: Text('CBE Birr')),
                ],
                onChanged: (v) {
                  if (v != null) setDlgState(() => method = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogCtx), child: Text(state.tr('cancel'))),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(dialogCtx);
                await state.correctRetailSaleRecord(
                  saleId: sale.id,
                  newQuantity: int.tryParse(qtyCtrl.text),
                  newTotalAmount: double.tryParse(totalCtrl.text),
                  newPaymentMethod: method,
                  adminName: state.activeStaffFullName ?? 'Admin',
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('✅ Retail sale corrected!'), backgroundColor: AppColors.statusCompleted),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showQuickEditShowerDialog(BuildContext context, dynamic state, StaffActionEvent event) {
    final showerId = event.relatedEntityId ?? event.metadata['showerId']?.toString();
    final shower = state.showerRecords.where((s) => s.id == showerId).firstOrNull;
    if (shower == null) return;

    final usersCtrl = TextEditingController(text: '${shower.userCount}');
    final totalCtrl = TextEditingController(text: shower.totalAmount.toStringAsFixed(0));
    PaymentMethod method = shower.paymentMethod;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Fix Shower Record #${shower.id}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: usersCtrl,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'User Count', labelStyle: TextStyle(color: Colors.white70)),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: totalCtrl,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: AppColors.cashGreen, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(labelText: 'Total Amount (ETB)', labelStyle: TextStyle(color: Colors.white70)),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<PaymentMethod>(
                value: method,
                dropdownColor: const Color(0xFF0F172A),
                style: const TextStyle(color: Colors.white),
                items: const [
                  DropdownMenuItem(value: PaymentMethod.cash, child: Text('Cash')),
                  DropdownMenuItem(value: PaymentMethod.telebirr, child: Text('Telebirr')),
                  DropdownMenuItem(value: PaymentMethod.cbeBirr, child: Text('CBE Birr')),
                ],
                onChanged: (v) {
                  if (v != null) setDlgState(() => method = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogCtx), child: Text(state.tr('cancel'))),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(dialogCtx);
                await state.correctShowerRecord(
                  recordId: shower.id,
                  newUserCount: int.tryParse(usersCtrl.text),
                  newTotalAmount: double.tryParse(totalCtrl.text),
                  newPaymentMethod: method,
                  adminName: state.activeStaffFullName ?? 'Admin',
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('✅ Shower record corrected!'), backgroundColor: AppColors.statusCompleted),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeepAuditInspectorSheet extends StatefulWidget {
  final dynamic state;
  final StaffActionEvent event;
  final void Function(String prompt) onAskAi;
  final VoidCallback onQuickEdit;

  const _DeepAuditInspectorSheet({
    required this.state,
    required this.event,
    required this.onAskAi,
    required this.onQuickEdit,
  });

  @override
  State<_DeepAuditInspectorSheet> createState() => _DeepAuditInspectorSheetState();
}

class _DeepAuditInspectorSheetState extends State<_DeepAuditInspectorSheet> {
  int _currentTab = 0; // 0 = Audit Overview, 1 = AI Mentor, 2 = Dev State Diff

  String _formatJsonPayload(dynamic payload) {
    if (payload == null) return '{}';
    try {
      return const JsonEncoder.withIndent('  ').convert(payload);
    } catch (_) {
      return payload.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final event = widget.event;
    final timeStr =
        '${event.timestamp.hour.toString().padLeft(2, '0')}:${event.timestamp.minute.toString().padLeft(2, '0')}:${event.timestamp.second.toString().padLeft(2, '0')}';

    final canEdit = event.category == StaffActionCategory.vehicleBooking ||
        event.category == StaffActionCategory.carpetBooking ||
        event.category == StaffActionCategory.paymentProcessing ||
        event.category == StaffActionCategory.retailSale ||
        event.category == StaffActionCategory.showerService;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        border: Border(top: BorderSide(color: Color(0xFF00E5FF), width: 1.5)),
      ),
      child: Column(
        children: [
          // Drag Handle
          Container(
            margin: const EdgeInsets.only(top: 10, bottom: 6),
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFF334155),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: AppColors.liquidCyanNeon.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.liquidCyanNeon.withOpacity(0.4)),
                  ),
                  child: const Icon(Icons.manage_search_rounded, color: AppColors.liquidCyanNeon, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.tr('deepAuditInspector'),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Colors.white),
                      ),
                      Text(
                        '${event.staffName} (${event.role.displayName}) • $timeStr',
                        style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white70, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // 3-Tab Bar
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 14),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _buildTabButton(0, '📋 ${state.tr("auditOverviewTab")}'),
                _buildTabButton(1, '🧠 ${state.tr("aiMentorTab")}'),
                _buildTabButton(2, '⚡ ${state.tr("devStateDiffTab")}'),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Tab Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: _buildCurrentTabContent(context, state, event),
            ),
          ),

          // Sticky Footer Actions
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Color(0xFF111827),
              border: Border(top: BorderSide(color: Color(0xFF1E293B))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E293B),
                      foregroundColor: AppColors.liquidCyanNeon,
                      side: const BorderSide(color: Color(0x5500E5FF)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.psychology_rounded, size: 18),
                    label: Text(
                      state.tr('askAiAuditAction'),
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () {
                      final prompt = 'Audit event #${event.id}: "${event.title}" performed by ${event.staffName} (${event.role.displayName}). Steps trail: ${event.stepTrail.join("; ")}. Price: ${event.actualCollectedPrice ?? 0} ETB. Is there any financial, operational, or customer service risk?';
                      widget.onAskAi(prompt);
                    },
                  ),
                ),
                if (canEdit) ...[
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0284C7),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.edit_note_rounded, size: 18),
                    label: Text(
                      state.tr('fixStaffError'),
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                    ),
                    onPressed: widget.onQuickEdit,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(int index, String label) {
    final isSelected = _currentTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _currentTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
              color: isSelected ? Colors.white : AppColors.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentTabContent(BuildContext context, dynamic state, StaffActionEvent event) {
    switch (_currentTab) {
      case 1:
        return _buildAiMentorTab(context, state, event);
      case 2:
        return _buildDevStateDiffTab(context, state, event);
      case 0:
      default:
        return _buildComprehensiveAuditTab(context, state, event);
    }
  }

  Widget _buildComprehensiveAuditTab(BuildContext context, dynamic state, StaffActionEvent event) {
    final hasPricing = event.actualCollectedPrice != null || event.catalogStandardPrice != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Event Title & Anomaly Banner if any
        Text(
          event.title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white),
        ),
        const SizedBox(height: 10),

        if (event.isPotentialMistake && event.anomalyWarning != null) ...[
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.red.withOpacity(0.4)),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    event.anomalyWarning!,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.redAccent),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Price Intelligence Comparison Box
        if (hasPricing) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: event.isNegotiatedPrice
                    ? const Color(0xFFF59E0B).withOpacity(0.5)
                    : const Color(0xFF334155),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      event.isNegotiatedPrice ? Icons.local_offer_rounded : Icons.price_check_rounded,
                      color: event.isNegotiatedPrice ? const Color(0xFFF59E0B) : const Color(0xFF10B981),
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      event.isNegotiatedPrice ? 'Price Intelligence: Negotiated Rate' : 'Price Intelligence: Catalog Tariff',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: event.isNegotiatedPrice ? const Color(0xFFF59E0B) : const Color(0xFF10B981),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricTile(
                        label: state.tr('catalogStandardPrice'),
                        value: '${event.catalogStandardPrice?.toStringAsFixed(0) ?? '--'} ETB',
                        valueColor: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildMetricTile(
                        label: state.tr('actualCollectedPrice'),
                        value: '${event.actualCollectedPrice?.toStringAsFixed(0) ?? '--'} ETB',
                        valueColor: AppColors.cashGreen,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildMetricTile(
                        label: state.tr('discountVariance'),
                        value: event.effectiveDiscount > 0
                            ? '-${event.effectiveDiscount.toStringAsFixed(0)} ETB'
                            : '0 ETB',
                        valueColor: event.effectiveDiscount > 0 ? const Color(0xFFF59E0B) : const Color(0xFF10B981),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Operational Actors & Attributes
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF334155)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Operational Actors & Entity Reconciliation',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.liquidCyanNeon),
              ),
              const SizedBox(height: 8),
              _buildAuditRow('Staff Actor', '${event.staffName} (${event.role.displayName})'),
              if (event.metadata.containsKey('paymentMethod'))
                _buildAuditRow('Payment Method', event.metadata['paymentMethod'].toString().toUpperCase()),
              if (event.metadata.containsKey('transactionRef') && event.metadata['transactionRef'] != null)
                _buildAuditRow('Digital Reference', event.metadata['transactionRef'].toString()),
              if (event.metadata.containsKey('plate') && event.metadata['plate'] != null)
                _buildAuditRow('Vehicle Plate', event.metadata['plate'].toString()),
              if (event.metadata.containsKey('bay') && event.metadata['bay'] != null)
                _buildAuditRow('Assigned Bay', event.metadata['bay'].toString()),
              if (event.relatedEntityId != null)
                _buildAuditRow('Record ID', event.relatedEntityId!),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Chronological Step Trail
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF334155)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Chronological Staff Action Timeline',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white),
              ),
              const SizedBox(height: 8),
              ...event.stepTrail.asMap().entries.map((entry) {
                final idx = entry.key + 1;
                final text = entry.value;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.liquidCyanNeon.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$idx',
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: AppColors.liquidCyanNeon),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          text,
                          style: const TextStyle(fontSize: 12, color: Colors.white, height: 1.35),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAiMentorTab(BuildContext context, dynamic state, StaffActionEvent event) {
    final mentorInsight = event.mentorInsight ?? 'Action processed according to standard station procedure.';
    final coachingScript = event.coachingScript ?? 'Please ensure adherence to Bishoftu Car Wash standard operational protocols.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Autonomous Evaluation Card
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.liquidCyanNeon.withOpacity(0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.psychology_rounded, color: AppColors.liquidCyanNeon, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    state.tr('aiMentorTitle'),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.liquidCyanNeon),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                mentorInsight,
                style: const TextStyle(fontSize: 12.5, color: Colors.white, height: 1.4),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Coaching Directives for Staff
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF334155)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.school_rounded, color: Color(0xFFF59E0B), size: 16),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Text(
                      'Ready-to-Send Staff Coaching Script',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: coachingScript));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(state.tr('coachingScriptCopied')),
                          backgroundColor: AppColors.statusCompleted,
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.liquidCyanNeon.withOpacity(0.4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.copy_rounded, size: 12, color: AppColors.liquidCyanNeon),
                          const SizedBox(width: 4),
                          Text(
                            state.tr('copyCoachingScript'),
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.liquidCyanNeon),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF334155)),
                ),
                child: Text(
                  coachingScript,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                    height: 1.45,
                    fontFamily: 'NotoSansEthiopic',
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDevStateDiffTab(BuildContext context, dynamic state, StaffActionEvent event) {
    final payloadMap = <String, dynamic>{
      'eventId': event.id,
      'timestamp': event.timestamp.toIso8601String(),
      'staffName': event.staffName,
      'role': event.role.displayName,
      'category': event.category.name,
      'title': event.title,
      'isPotentialMistake': event.isPotentialMistake,
      'anomalyWarning': event.anomalyWarning,
      'catalogStandardPrice': event.catalogStandardPrice,
      'actualCollectedPrice': event.actualCollectedPrice,
      'discountAmount': event.discountAmount,
      'isNegotiatedPrice': event.isNegotiatedPrice,
      'relatedEntityId': event.relatedEntityId,
      'metadata': event.metadata,
      'devStatePayload': event.devStatePayload ?? {},
      'stepTrail': event.stepTrail,
    };
    final jsonStr = _formatJsonPayload(payloadMap);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.code_rounded, color: AppColors.liquidCyanNeon, size: 18),
            const SizedBox(width: 6),
            const Expanded(
              child: Text(
                'Developer Raw State Payload (Diff)',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: () {
                Clipboard.setData(ClipboardData(text: jsonStr));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('State payload copied to clipboard!'),
                    backgroundColor: AppColors.statusCompleted,
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFF334155)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.copy_rounded, size: 12, color: AppColors.textSecondary),
                    SizedBox(width: 4),
                    Text(
                      'Copy JSON',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF0A0F1D),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF1E293B)),
          ),
          child: SelectableText(
            jsonStr,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              color: Color(0xFF38BDF8),
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricTile({
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 9.5, color: AppColors.textMuted)),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: valueColor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildAuditRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
