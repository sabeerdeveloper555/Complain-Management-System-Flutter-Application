import 'package:flutter/material.dart';

import '../../db/database_helper.dart';
import '../../models/citizen.dart';

class AdminCitizensScreen extends StatefulWidget {
  const AdminCitizensScreen({super.key});

  @override
  State<AdminCitizensScreen> createState() => _AdminCitizensScreenState();
}

class _AdminCitizensScreenState extends State<AdminCitizensScreen> {
  final _db = DatabaseHelper.instance;
  late Future<List<Citizen>> _future;

  @override
  void initState() {
    super.initState();
    _future = _db.getAllCitizens();
  }

  Future<void> _refresh() async {
    setState(() => _future = _db.getAllCitizens());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: FutureBuilder<List<Citizen>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final citizens = snapshot.data ?? [];
          if (citizens.isEmpty) {
            return LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: constraints.maxHeight,
                  child: const Center(child: Text('No citizens registered yet.')),
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: citizens.length,
            itemBuilder: (context, index) {
              final c = citizens[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  leading: CircleAvatar(child: Text(c.name.isNotEmpty ? c.name[0].toUpperCase() : '?')),
                  title: Text(c.name),
                  subtitle: Text('@${c.username} • ${c.contact}\n${c.address}'),
                  isThreeLine: true,
                  trailing: Text(c.createdAt, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
