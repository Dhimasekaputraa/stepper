import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../core/calculations.dart';
import '../core/formatters.dart';
import '../core/greeting.dart';
import '../data/models/chat_message.dart';
import '../data/models/step_target_proposal.dart';
import '../state/app_state.dart';
import '../state/chat_controller.dart';
import '../widgets/common.dart';
import '../widgets/floating_nav.dart';
import '../services/voice_input_service.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  static const _suggestions = [
    'Tips Target di musim hujan',
    'Penyesuaian Target harian',
    'Cara kejar sisa target hari ini',
    'Evaluasi langkah minggu ini',
    'Tips jaga konsistensi jalan kaki',
    'Kapan perlu hari pemulihan?',
    'Cara tambah langkah di sela kerja',
  ];

  final TextEditingController _input = TextEditingController();
  final FocusNode _inputFocus = FocusNode();
  final ScrollController _scroll = ScrollController();
  late final VoiceInputService _voice;
  int _lastItemCount = 0;

  @override
  void initState() {
    super.initState();
    _voice = VoiceInputService(
      onSessionCompleted: (recognized) {
        if (!mounted || recognized.isEmpty) return;
        _input.value = TextEditingValue(
          text: recognized,
          selection: TextSelection.collapsed(offset: recognized.length),
        );
      },
    );
  }

  @override
  void dispose() {
    _voice.dispose();
    _input.dispose();
    _inputFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    final colors = context.colors;
    final navInset = floatingNavInset(context);
    final bottomMargin = navInset > 0 ? navInset + 64.0 : 64.0;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.fromLTRB(16, 0, 16, bottomMargin),
          backgroundColor: isError ? colors.danger : colors.dark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Text(
            message,
            style: AppText.body(
              13,
              weight: FontWeight.w600,
              color: isError ? colors.onDanger : colors.surface,
            ),
          ),
        ),
      );
  }

  Future<void> _toggleMic() async {
    final chat = context.read<ChatController>();

    if (_voice.isListening) {
      final recognized = await _voice.stopListening();
      if (!mounted) return;
      if (recognized.isNotEmpty) {
        _input.value = TextEditingValue(
          text: recognized,
          selection: TextSelection.collapsed(offset: recognized.length),
        );
      } else if (_voice.errorMessage != null) {
        _showSnack(_voice.errorMessage!, isError: true);
      }
      return;
    }

    if (chat.isSending) return;
    await _voice.startListening();
    if (!mounted) return;
    if (_voice.errorMessage != null) {
      _showSnack(
        _voice.errorMessage!, isError: true);
    }
  }

  Future<void> _submit(String raw) async {
    final text = raw.trim();
    if (text.isEmpty) return;

    final app = context.read<AppState>();
    final chat = context.read<ChatController>();
    if (chat.isSending) return;

    if (!app.settings.aiConsentGiven) {
      final agreed = await showAiConsentDialog(context);
      if (agreed != true) return;
      await app.grantAiConsent();
    }
    if (!mounted) return;

    _input.clear();
    chat.send(text);
  }

  Future<void> _confirmClear() async {
    final chat = context.read<ChatController>();

    _inputFocus.unfocus();
    FocusManager.instance.primaryFocus?.unfocus();

    final confirmed = await showClearChatDialog(context);
    if (!mounted) return;
    _inputFocus.unfocus();
    if (confirmed != true) return;

    try {
      await chat.clearHistory();
      _showSnack('Riwayat chat dihapus.');
    } catch (_) {
      _showSnack('Gagal menghapus riwayat. Coba lagi.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final chat = context.watch<ChatController>();
    final profile = app.profile;
    if (profile == null) return const SizedBox.shrink();

    final messages = chat.messages;
    final itemCount = messages.length + (chat.isSending ? 1 : 0);
    if (itemCount != _lastItemCount) {
      _lastItemCount = itemCount;
      _scrollToBottom();
    }

    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final steps = app.todaySteps;
    final target = profile.dailyStepTarget;
    final kcal = estimateCalories(
      steps,
      profile.heightCm,
      profile.weightKg,
      profile.gender,
    );

    return Column(
      children: [
        const AppHeader(),
        Expanded(
          child: ListView.builder(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            itemCount: 2 + itemCount + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return _ChatIntro(
                  steps: steps,
                  target: target,
                  kcal: kcal,
                  canClear: !chat.isSending && messages.isNotEmpty,
                  onClear: _confirmClear,
                );
              }
              if (index == 1) {
                return _ChatBubble(
                  message: ChatMessage(
                    sessionId: 0,
                    role: ChatMessage.roleModel,
                    content: buildGreeting(profile, steps),
                    status: ChatMessage.statusSent,
                    createdAt: chat.greetingTime.millisecondsSinceEpoch,
                  ),
                );
              }
              final i = index - 2;
              if (i == messages.length && chat.isSending) {
                return const _TypingBubble();
              }
              if (i == itemCount) {
                if (keyboardOpen) return const SizedBox.shrink();
                return _RelatedQuestions(
                  suggestions: _suggestions,
                  disabled: chat.isSending,
                  onSelect: _submit,
                );
              }
              final message = messages[i];
              final bubble = _ChatBubble(
                message: message,
                onRetry: message.isFailed && message.id != null
                    ? () => chat.retry(message.id!)
                    : null,
              );
              final proposal = chat.proposal;
              if (proposal != null &&
                  message.id != null &&
                  message.id == chat.proposalMessageId) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    bubble,
                    _TargetProposalCard(
                      proposal: proposal,
                      busy: chat.isApplyingProposal,
                      onApply: chat.confirmProposal,
                      onDismiss: chat.dismissProposal,
                    ),
                  ],
                );
              }
              return bubble;
            },
          ),
        ),
        if (chat.errorText != null)
          Container(
            width: double.infinity,
            color: context.colors.dangerSoft,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Text(
              chat.errorText!,
              style: AppText.body(
                12,
                color: context.colors.danger,
                weight: FontWeight.w600,
              ),
            ),
          ),
        _InputBar(
          controller: _input,
          focusNode: _inputFocus,
          voice: _voice,
          sending: chat.isSending,
          keyboardOpen: keyboardOpen,
          onMicTap: _toggleMic,
          onSubmit: _submit,
        ),
      ],
    );
  }
}

class _RelatedQuestions extends StatelessWidget {
  const _RelatedQuestions({
    required this.suggestions,
    required this.disabled,
    required this.onSelect,
  });

  final List<String> suggestions;
  final bool disabled;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pertanyaan Terkait',
            style: AppText.body(16, weight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                for (var i = 0; i < suggestions.length; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: disabled ? null : () => onSelect(suggestions[i]),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: context.colors.mint,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        suggestions[i],
                        style: AppText.body(
                          11,
                          weight: FontWeight.w600,
                          color: context.colors.dark,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Future<bool?> showAiConsentDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: context.colors.background,
      title: Text('Izinkan Stevi memakai datamu?', style: AppText.display(22)),
      content: Text(
        'Agar Stevi bisa memberi saran yang sesuai, pesan obrolanmu beserta '
        'nama panggilan, usia, jenis kelamin, tinggi dan berat badan, target, '
        'serta riwayat langkah 7 hari terakhir dikirim ke layanan Gemini '
        '(Google) setiap kali kamu mengobrol. Data lainnya tetap di '
        'perangkatmu.',
        style: AppText.body(13, height: 1.5),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(
            'Batal',
            style: AppText.body(
              14,
              weight: FontWeight.w700,
              color: context.colors.muted,
            ),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: context.colors.primary),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(
            'Setuju',
            style: AppText.body(14, weight: FontWeight.w700, color: context.colors.onPrimary),
          ),
        ),
      ],
    ),
  );
}

Future<bool?> showClearChatDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: context.colors.background,
      title: Text('Hapus riwayat chat?', style: AppText.display(22)),
      content: Text(
        'Semua pesanmu dengan Stevi akan dihapus dari perangkat ini dan '
        'tidak bisa dikembalikan. Data langkah dan profilmu tidak ikut '
        'terhapus.',
        style: AppText.body(13, height: 1.5),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(
            'Batal',
            style: AppText.body(
              14,
              weight: FontWeight.w700,
              color: context.colors.muted,
            ),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: context.colors.danger),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(
            'Hapus',
            style: AppText.body(14, weight: FontWeight.w700, color: context.colors.onDanger),
          ),
        ),
      ],
    ),
  );
}

class _ChatIntro extends StatelessWidget {
  const _ChatIntro({
    required this.steps,
    required this.target,
    required this.kcal,
    required this.canClear,
    required this.onClear,
  });

  final int steps;
  final int target;
  final int kcal;
  final bool canClear;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final percent = (progressRatio(steps, target) * 100).round();
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Stevi', style: AppText.display(38))),
              PopupMenuButton<String>(
                tooltip: 'Menu chat',
                icon: Icon(Icons.more_vert, color: context.colors.ink),
                onSelected: (_) => onClear(),
                itemBuilder: (context) => [
                  PopupMenuItem<String>(
                    value: 'clear',
                    enabled: canClear,
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline,
                          size: 20,
                          color: canClear ? context.colors.danger : context.colors.border,
                        ),
                        const SizedBox(width: 10),
                        Text('Hapus riwayat', style: AppText.body(14)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Konsultasi progres aktivitas, rekomendasi langkah, & tips '
            'pemulihan harianmu.',
            style: AppText.body(13, height: 1.4),
          ),
          const SizedBox(height: 16),
          OutlineCard(
            borderColor: context.colors.outline,
            radius: 24,
            padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Progress Hari ini',
                  style: AppText.body(
                    16,
                    weight: FontWeight.w800,
                    color: context.colors.dark,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: formatInt(steps),
                                style: AppText.body(
                                  36,
                                  weight: FontWeight.w800,
                                  color: context.colors.dark,
                                ),
                              ),
                              TextSpan(
                                text: '/${formatInt(target)} ($percent%)',
                                style: AppText.body(
                                  17,
                                  weight: FontWeight.w700,
                                  color: context.colors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: context.colors.mintSoft,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$kcal kkal',
                        style: AppText.body(
                          15,
                          weight: FontWeight.w800,
                          color: context.colors.dark,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.isUser});

  final bool isUser;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: isUser ? context.colors.bubbleUser : context.colors.mint,
        shape: BoxShape.circle,
      ),
      child: Icon(
        isUser ? Icons.person_rounded : Icons.auto_awesome,
        size: 18,
        color: isUser ? context.colors.muted : context.colors.dark,
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message, this.onRetry});

  final ChatMessage message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final time = message.time;

    final bubble = Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isUser ? context.colors.primarySoft : context.colors.background,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(isUser ? 20 : 6),
          topRight: Radius.circular(isUser ? 6 : 20),
          bottomLeft: const Radius.circular(20),
          bottomRight: const Radius.circular(20),
        ),
      ),
      child: isUser
          ? Text(message.content, style: AppText.body(13, height: 1.45))
          : MarkdownBody(
              data: message.content,
              selectable: true,
              styleSheet: MarkdownStyleSheet(
                p: AppText.body(13, height: 1.45, color: context.colors.ink),
                strong: AppText.body(
                  13,
                  weight: FontWeight.w800,
                  height: 1.45,
                  color: context.colors.ink,
                ),
                listBullet: AppText.body(13, color: context.colors.dark),
                blockSpacing: 8,
              ),
            ),
    );

    final details = Column(
      crossAxisAlignment: isUser
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Align(
          alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
          child: bubble,
        ),
        const SizedBox(height: 6),
        if (message.isFailed)
          GestureDetector(
            onTap: onRetry,
            child: Text(
              'Gagal terkirim - ketuk untuk coba lagi',
              style: AppText.body(
                11,
                weight: FontWeight.w700,
                color: context.colors.danger,
              ),
            ),
          )
        else
          Text(
            '${formatClock(time)} ${timeZoneLabel(time)}',
            style: AppText.body(11, color: context.colors.ink),
          ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: isUser
            ? [
                Expanded(child: details),
                const SizedBox(width: 10),
                const _Avatar(isUser: true),
              ]
            : [
                const _Avatar(isUser: false),
                const SizedBox(width: 10),
                Expanded(child: details),
              ],
      ),
    );
  }
}

/// Kartu konfirmasi usulan target dari Stevi. Target baru HANYA berlaku
/// setelah pengguna menekan "Terapkan".
class _TargetProposalCard extends StatelessWidget {
  const _TargetProposalCard({
    required this.proposal,
    required this.busy,
    required this.onApply,
    required this.onDismiss,
  });

  final StepTargetProposal proposal;
  final bool busy;
  final VoidCallback onApply;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final from = formatInt(proposal.currentTarget);
    final to = formatInt(proposal.proposedTarget);

    final Widget footer;
    switch (proposal.status) {
      case ProposalStatus.pending:
        footer = Row(
          children: [
            Expanded(
              child: PillButton(
                label: 'Tolak',
                secondary: true,
                height: 44,
                onPressed: busy ? null : onDismiss,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: PillButton(
                label: busy ? 'Menyimpan...' : 'Terapkan',
                height: 44,
                onPressed: busy ? null : onApply,
              ),
            ),
          ],
        );
      case ProposalStatus.applied:
        footer = Row(
          children: [
            Icon(
              Icons.check_circle_rounded,
              size: 18,
              color: context.colors.accent,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Target harianmu sekarang $to langkah.',
                style: AppText.body(
                  12,
                  weight: FontWeight.w700,
                  color: context.colors.dark,
                ),
              ),
            ),
          ],
        );
      case ProposalStatus.dismissed:
        footer = Text(
          'Usulan tidak diterapkan. Targetmu tetap $from langkah.',
          style: AppText.body(12, weight: FontWeight.w600, color: context.colors.muted),
        );
    }

    final card = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.surfaceTint,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.primarySoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.flag_rounded, size: 18, color: context.colors.accent),
              const SizedBox(width: 8),
              Text(
                'Usulan target baru',
                style: AppText.body(
                  13,
                  weight: FontWeight.w800,
                  color: context.colors.dark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                from,
                style: AppText.body(
                  15,
                  weight: FontWeight.w600,
                  color: context.colors.muted,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_rounded,
                size: 16,
                color: context.colors.muted,
              ),
              const SizedBox(width: 8),
              Text(
                to,
                style: AppText.body(
                  22,
                  weight: FontWeight.w800,
                  color: context.colors.dark,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'langkah/hari',
                style: AppText.body(12, color: context.colors.muted),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            proposal.reason,
            style: AppText.body(12, height: 1.45),
          ),
          const SizedBox(height: 14),
          footer,
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Avatar(isUser: false),
          const SizedBox(width: 10),
          Expanded(child: card),
        ],
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          const _Avatar(isUser: false),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: context.colors.mint,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: context.colors.dark,
                  ),
                ),
                const SizedBox(width: 10),
                Text('Stevi sedang mengetik...', style: AppText.body(12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.controller,
    required this.focusNode,
    required this.voice,
    required this.sending,
    required this.keyboardOpen,
    required this.onMicTap,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoiceInputService voice;
  final bool sending;
  final bool keyboardOpen;
  final VoidCallback onMicTap;
  final ValueChanged<String> onSubmit;

  @override
  Widget build(BuildContext context) {
    final navInset = floatingNavInset(context);
    final bottomPadding = keyboardOpen
        ? 4.0
        : (navInset > 0 ? navInset : 12.0);

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 4, 16, bottomPadding),
      child: AnimatedBuilder(
        animation: voice,
        builder: (context, _) {
          final listening = voice.isListening;
          final liveTranscript = voice.transcript.trim();

          return Container(
            padding: const EdgeInsets.fromLTRB(20, 6, 8, 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: listening ? context.colors.accent : context.colors.outline,
              ),
              color: context.colors.surface,
            ),
            child: Row(
              children: [
                Expanded(
                  child: listening
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Text(
                            liveTranscript.isNotEmpty
                                ? liveTranscript
                                : 'Mendengarkan... tekan stop bila selesai',
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(
                              14,
                              color: liveTranscript.isNotEmpty
                                  ? context.colors.ink
                                  : context.colors.muted,
                            ),
                          ),
                        )
                      : TextField(
                          controller: controller,
                          focusNode: focusNode,
                          minLines: 1,
                          maxLines: 4,
                          keyboardType: TextInputType.text,
                          textInputAction: TextInputAction.send,
                          onSubmitted: sending ? null : onSubmit,
                          style: AppText.body(14),
                          decoration: InputDecoration(
                            hintText: 'Tanyakan ke Stevi...',
                            hintStyle: AppText.body(14, color: context.colors.muted),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 10,
                            ),
                          ),
                        ),
                ),
                IconButton(
                  tooltip: listening
                      ? 'Hentikan rekam suara'
                      : 'Input suara',
                  icon: Icon(
                    listening ? Icons.stop_rounded : Icons.mic_none_rounded,
                    color: listening ? context.colors.danger : context.colors.muted,
                  ),
                  onPressed: sending ? null : onMicTap,
                ),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller,
                  builder: (context, value, _) {
                    final canSend =
                        !sending && !listening && value.text.trim().isNotEmpty;
                    return Material(
                      color: canSend ? context.colors.primary : context.colors.border,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: canSend
                            ? () => onSubmit(controller.text)
                            : null,
                        child: Padding(
                          padding: EdgeInsets.all(9),
                          child: Icon(
                            Icons.arrow_upward_rounded,
                            color: context.colors.onPrimary,
                            size: 22,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}