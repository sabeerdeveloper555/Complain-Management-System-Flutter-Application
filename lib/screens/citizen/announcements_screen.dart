import 'package:flutter/material.dart';

import '../../db/database_helper.dart';
import '../../models/announcement.dart';
import '../../theme/app_colors.dart';

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  final _db = DatabaseHelper.instance;
  late Future<List<Announcement>> _future;

  @override
  void initState() {
    super.initState();
    _future = _db.getAllAnnouncements();
  }

  Future<void> _refresh() async {
    setState(() => _future = _db.getAllAnnouncements());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: FutureBuilder<List<Announcement>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final announcements = snapshot.data ?? [];
          if (announcements.isEmpty) {
            return LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: constraints.maxHeight,
                  child: const Center(child: Text('No announcements yet.')),
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: announcements.length,
            itemBuilder: (context, index) {
              final a = announcements[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  leading: const Icon(Icons.campaign, color: AppColors.primary),
                  title: Text(a.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${a.message}\n${a.createdAt}'),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
