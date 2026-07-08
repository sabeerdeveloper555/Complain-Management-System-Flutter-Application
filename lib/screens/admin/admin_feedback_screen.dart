import 'package:flutter/material.dart';

import '../../db/database_helper.dart';
import '../../models/citizen.dart';
import '../../models/feedback_item.dart';

class AdminFeedbackScreen extends StatefulWidget {
  const AdminFeedbackScreen({super.key});

  @override
  State<AdminFeedbackScreen> createState() => _AdminFeedbackScreenState();
}

class _AdminFeedbackScreenState extends State<AdminFeedbackScreen> {
  final _db = DatabaseHelper.instance;
  late Future<List<FeedbackItem>> _future;
  Map<int, Citizen> _citizens = {};

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<FeedbackItem>> _load() async {
    final citizens = await _db.getAllCitizens();
    _citizens = {for (final c in citizens) c.id!: c};
    return _db.getAllFeedback();
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: FutureBuilder<List<FeedbackItem>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: constraints.maxHeight,
                  child: const Center(child: Text('No feedback submitted yet.')),
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final f = items[index];
              final citizen = _citizens[f.citizenId];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  leading: const Icon(Icons.chat_bubble_outline),
                  title: Text(f.message),
                  subtitle: Text('${citizen?.name ?? 'Unknown citizen'} • ${f.createdAt}'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
