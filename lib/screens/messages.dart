import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n.dart';
import '../models.dart';
import '../state.dart';
import '../widgets/common.dart';

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final convs = [...st.conversations]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'messages'))),
      body: convs.isEmpty
          ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(tr(context, 'no_conv'), textAlign: TextAlign.center)))
          : ListView.separated(
              itemCount: convs.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (ctx, i) {
                final c = convs[i];
                final last = c.messages.isEmpty ? c.topic : c.messages.last.text;
                return ListTile(
                  leading: CircleAvatar(child: Text(c.otherName.isEmpty ? '?' : c.otherName.substring(0, 1))),
                  title: Text(c.otherName),
                  subtitle: Text(last, maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: c.contactShared ? const Icon(Icons.verified_user, color: Colors.green) : null,
                  onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ChatScreen(conversationId: c.id))),
                );
              },
            ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  final String conversationId;
  const ChatScreen({super.key, required this.conversationId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>();
    final matches = st.conversations.where((c) => c.id == widget.conversationId);
    if (matches.isEmpty) return const Scaffold(body: SizedBox.shrink());
    final Conversation c = matches.first;
    return Scaffold(
      appBar: AppBar(title: Text(c.otherName), actions: [
        IconButton(
          tooltip: tr(context, 'block'),
          icon: const Icon(Icons.block),
          onPressed: () async {
            final nav = Navigator.of(context);
            await blockDialog(context, c.otherId);
            if (!context.read<AppState>().conversations.any((x) => x.id == c.id)) nav.pop();
          },
        ),
      ]),
      body: Column(children: [
        Container(
          width: double.infinity,
          color: Theme.of(context).colorScheme.primaryContainer,
          padding: const EdgeInsets.all(10),
          child: c.contactShared
              ? Row(children: [
                  Expanded(child: Text('${c.otherPhone}\n${c.otherEmail}')),
                  FilledButton.icon(
                    icon: const Icon(Icons.call),
                    label: Text(tr(context, 'call')),
                    onPressed: () => launchUrl(Uri(scheme: 'tel', path: c.otherPhone.replaceAll(' ', ''))),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.email_outlined),
                    label: Text(tr(context, 'write_email')),
                    onPressed: () => launchUrl(Uri(scheme: 'mailto', path: c.otherEmail)),
                  ),
                ])
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(tr(context, 'contact_hidden'), style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: 6),
                  c.acceptedByMe
                      ? Text(tr(context, 'waiting_other'), style: const TextStyle(fontWeight: FontWeight.w600))
                      : FilledButton.icon(
                          icon: const Icon(Icons.handshake_outlined),
                          label: Text(tr(context, 'share_contact')),
                          onPressed: () => context.read<AppState>().shareContact(c),
                        ),
                ]),
        ),
        Expanded(
          child: ListView.builder(
            reverse: true,
            padding: const EdgeInsets.all(12),
            itemCount: c.messages.length,
            itemBuilder: (ctx, i) {
              final m = c.messages[c.messages.length - 1 - i];
              return Align(
                alignment: m.fromMe ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  constraints: const BoxConstraints(maxWidth: 300),
                  decoration: BoxDecoration(
                    color: m.fromMe ? Theme.of(context).colorScheme.primary : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(m.text, style: TextStyle(color: m.fromMe ? Colors.white : Colors.black87)),
                ),
              );
            },
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _text,
                  minLines: 1,
                  maxLines: 4,
                  decoration: InputDecoration(hintText: tr(context, 'type_message'), border: const OutlineInputBorder(), isDense: true),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.send),
                onPressed: () {
                  context.read<AppState>().sendMessage(c, _text.text);
                  _text.clear();
                },
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}
