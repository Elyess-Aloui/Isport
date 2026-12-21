import 'dart:async';
import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../core/errors/api_exception.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/chat_message.dart';
import '../../models/user.dart';
import '../../services/message_service.dart';
import '../common/alert_banner.dart';
import '../common/confirm_dialog.dart';

/// Discussion d'un événement (SCRUM1-17).
/// Miroir exact de `frontend/src/components/EventChat.jsx`.
class EventChat extends StatefulWidget {
  final int eventId;
  final UserModel user;
  final bool isOwner;
  final bool closed;

  const EventChat({
    super.key,
    required this.eventId,
    required this.user,
    required this.isOwner,
    required this.closed,
  });

  @override
  State<EventChat> createState() => _EventChatState();
}

class _EventChatState extends State<EventChat> {
  final MessageService _service = MessageService();
  final TextEditingController _ctrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  List<ChatMessage> _messages = [];
  bool _sending = false;
  String? _error;
  Timer? _timer;
  int _lastCount = 0;

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _load());
    _ctrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final data = await _service.getMessages(widget.eventId);
      if (!mounted) return;
      final shouldScroll = data.length > _lastCount;
      _lastCount = data.length;
      setState(() => _messages = data);
      if (shouldScroll) _scrollToBottom();
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send() async {
    final contenu = _ctrl.text.trim();
    if (contenu.isEmpty) return;

    setState(() {
      _sending = true;
      _error = null;
    });

    try {
      final created = await _service.sendMessage(widget.eventId, contenu);
      if (!mounted) return;
      setState(() {
        _messages = [..._messages, created];
        _lastCount = _messages.length;
        _ctrl.clear();
      });
      _scrollToBottom();
    } on ApiException catch (err) {
      if (mounted) {
        setState(() => _error = err.errors['contenu'] ?? err.message);
      }
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _delete(int messageId) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Supprimer le message',
      message: 'Supprimer ce message ?',
      confirmLabel: 'Supprimer',
    );
    if (!confirmed) return;

    try {
      await _service.deleteMessage(widget.eventId, messageId);
      if (!mounted) return;
      setState(() {
        _messages = _messages.where((m) => m.id != messageId).toList();
        _lastCount = _messages.length;
      });
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.boxBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            '💬 Discussion',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.dark,
            ),
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 340),
            child: _messages.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'Aucun message pour le moment. Lancez la discussion !',
                      style: TextStyle(color: AppColors.grey),
                    ),
                  )
                : ListView.separated(
                    controller: _scrollCtrl,
                    shrinkWrap: true,
                    itemCount: _messages.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, index) {
                      final m = _messages[index];
                      final mine = m.auteurId == widget.user.id;
                      return Align(
                        alignment: mine
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.72,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: mine
                                ? AppColors.softGreen
                                : AppColors.light,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 6,
                                runSpacing: 2,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    m.auteurLogin,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12.5,
                                      color: AppColors.dark,
                                    ),
                                  ),
                                  if (m.organisateur)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.green,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: const Text(
                                        'Organisateur',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  Text(
                                    DateFormatter.shortChatTime(m.createdAt),
                                    style: const TextStyle(
                                      color: AppColors.grey,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                m.contenu,
                                style: const TextStyle(
                                  color: AppColors.dark,
                                  fontSize: 14,
                                  height: 1.35,
                                ),
                              ),
                              if (mine || widget.isOwner) ...[
                                const SizedBox(height: 4),
                                GestureDetector(
                                  onTap: () => _delete(m.id),
                                  child: const Text(
                                    'Supprimer',
                                    style: TextStyle(
                                      color: AppColors.error,
                                      fontSize: 11.5,
                                      decoration: TextDecoration.underline,
                                      decorationColor: AppColors.error,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            AlertBanner.error(_error!),
          ],
          const SizedBox(height: 12),
          if (widget.closed)
            const Text(
              "La discussion est fermée : l'événement est annulé.",
              style: TextStyle(color: AppColors.grey),
            )
          else
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    maxLength: 500,
                    onSubmitted: (_) => _send(),
                    decoration: const InputDecoration(
                      hintText: 'Écrire un message...',
                      counterText: '',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed:
                      (_sending || _ctrl.text.trim().isEmpty) ? null : _send,
                  child: const Text('Envoyer'),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
