import 'dart:async';

import 'package:flutter/material.dart';

import '../core/extensions/datetime_x.dart';
import '../theme/theme.dart';
import 'app_text_field.dart';
import 'avatar.dart';
import 'experience_image.dart';

/// One chat message bubble. Mine sit on the right in ink; theirs on the
/// left in white; system notes are centred captions.
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.body,
    required this.at,
    required this.mine,
    this.senderName,
    this.system = false,
    this.flagReason,
    this.attachmentUrl,
    this.read = false,
  });

  final String body;
  final DateTime at;
  final bool mine;
  final String? senderName;
  final bool system;
  final String? flagReason;
  final String? attachmentUrl;
  final bool read;

  @override
  Widget build(BuildContext context) {
    if (system) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: AppSpacing.xxl),
        child: Text(body, style: AppText.caption, textAlign: TextAlign.center),
      );
    }
    final maxW = MediaQuery.sizeOf(context).width * 0.78;
    final fg = mine ? AppColors.onInk : AppColors.ink;
    final bubble = Container(
      constraints: BoxConstraints(maxWidth: maxW.clamp(200, 520)),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.sm),
      decoration: BoxDecoration(
        color: mine ? AppColors.ink : AppColors.surface,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(AppRadii.md),
          topRight: const Radius.circular(AppRadii.md),
          bottomLeft: Radius.circular(mine ? AppRadii.md : AppRadii.xs / 2),
          bottomRight: Radius.circular(mine ? AppRadii.xs / 2 : AppRadii.md),
        ),
        border: mine ? null : Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (!mine && senderName != null)
            Text(
              senderName!,
              style: AppText.caption.copyWith(fontWeight: FontWeight.w700, color: AppColors.link),
            ),
          if (attachmentUrl != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs, top: AppSpacing.xs),
              child: ClipRRect(
                borderRadius: AppRadii.smR,
                child: ExperienceImage(url: attachmentUrl!, categoryId: '', alt: 'Attached photo', width: 200, height: 140, cacheWidth: 400),
              ),
            ),
          Text(body, style: AppText.body.copyWith(color: fg)),
          if (flagReason != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                '$flagReason · Keep chats and payments on Wanderture so you stay protected.',
                style: AppText.caption.copyWith(color: mine ? AppColors.mutedOnInk : AppColors.danger),
              ),
            ),
          const SizedBox(height: AppSpacing.xxs),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(at.time, style: AppText.caption.copyWith(fontSize: 11, color: mine ? AppColors.mutedOnInk : AppColors.muted)),
              if (mine) ...<Widget>[
                const SizedBox(width: AppSpacing.xs),
                Icon(read ? Icons.done_all_rounded : Icons.done_rounded, size: 14, color: AppColors.mutedOnInk, semanticLabel: read ? 'Read' : 'Sent'),
              ],
            ],
          ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: mine ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          if (!mine && senderName != null) ...<Widget>[Avatar(name: senderName!, size: AppSizes.avatarSm), const SizedBox(width: AppSpacing.sm)],
          Flexible(child: bubble),
        ],
      ),
    );
  }
}

/// Three bouncing dots, shown while the other side is typing.
class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key, this.name});

  final String? name;

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      unawaited(_c.repeat());
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: '${widget.name ?? 'Someone'} is typing',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadii.mdR,
                border: Border.all(color: AppColors.line),
              ),
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    for (var i = 0; i < 3; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Transform.translate(
                          offset: Offset(0, -3 * _bounce((_c.value - i * 0.18) % 1)),
                          child: Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(color: AppColors.muted, shape: BoxShape.circle),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (widget.name != null) ...<Widget>[
              const SizedBox(width: AppSpacing.sm),
              Flexible(child: Text('${widget.name} is typing…', style: AppText.caption)),
            ],
          ],
        ),
      ),
    );
  }

  static double _bounce(double t) => t < 0.5 ? (t < 0.25 ? t * 4 : (0.5 - t) * 4) : 0;
}

/// Message input with a send button. Clears itself after [onSend].
class ChatComposer extends StatefulWidget {
  const ChatComposer({super.key, required this.onSend, this.hint = 'Write a message', this.enabled = true, this.leading});

  final Future<bool> Function(String text) onSend;
  final String hint;
  final bool enabled;
  final Widget? leading;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final _c = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final t = _c.text.trim();
    if (t.isEmpty || _sending) return;
    setState(() => _sending = true);
    final ok = await widget.onSend(t);
    if (!mounted) return;
    setState(() => _sending = false);
    if (ok) _c.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.sm),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            ?widget.leading,
            Expanded(
              child: AppTextField(
                label: '',
                controller: _c,
                hint: widget.hint,
                enabled: widget.enabled,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _c,
              builder: (context, v, _) {
                final can = widget.enabled && v.text.trim().isNotEmpty && !_sending;
                return Semantics(
                  button: true,
                  label: 'Send',
                  child: InkWell(
                    onTap: can ? _send : null,
                    customBorder: const CircleBorder(),
                    child: AnimatedContainer(
                      duration: AppDurations.tap,
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(color: can ? AppColors.ink : AppColors.line, shape: BoxShape.circle),
                      child: _sending
                          ? const Padding(
                              padding: EdgeInsets.all(14),
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.onInk),
                            )
                          : Icon(Icons.send_rounded, size: 20, color: can ? AppColors.onInk : AppColors.muted),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Day separators for a chat list: returns a label when [m] starts a new IST day.
String? chatDayLabel(DateTime? previous, DateTime current, DateTime now) {
  if (previous != null && previous.istDate == current.istDate) return null;
  if (current.istDate == now.istDate) return 'Today';
  if (current.istDate == now.subtract(const Duration(days: 1)).istDate) return 'Yesterday';
  return current.longDate;
}
