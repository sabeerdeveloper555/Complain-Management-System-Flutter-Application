import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../db/database_helper.dart';
import '../../models/citizen.dart';
import '../../models/feedback_item.dart';

class FeedbackScreen extends StatefulWidget {
  final Citizen citizen;

  const FeedbackScreen({super.key, required this.citizen});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _db = DatabaseHelper.instance;
  final _messageController = TextEditingController();
  late Future<List<FeedbackItem>> _future;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = _db.getFeedbackByCitizen(widget.citizen.id!);
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    setState(() => _isSubmitting = true);
    try {
      await _db.insertFeedback(FeedbackItem(
        citizenId: widget.citizen.id!,
        message: text,
        createdAt: DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now()),
      ));
      _messageController.clear();
      setState(_load);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _messageController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Share your suggestion or feedback',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _isSubmitting ? null : _submit,
                icon: const Icon(Icons.send),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: FutureBuilder<List<FeedbackItem>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              final items = snapshot.data ?? [];
              if (items.isEmpty) {
                return const Center(child: Text('No feedback submitted yet.'));
              }
              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final f = items[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      leading: const Icon(Icons.chat_bubble_outline),
                      title: Text(f.message),
                      subtitle: Text(f.createdAt),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
