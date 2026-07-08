import 'dart:io';

import 'package:flutter/material.dart';

import '../../db/database_helper.dart';
import '../../models/citizen.dart';
import '../../models/complaint.dart';
import '../../theme/app_colors.dart';

class MyComplaintsScreen extends StatefulWidget {
  final Citizen citizen;

  const MyComplaintsScreen({super.key, required this.citizen});

  @override
  State<MyComplaintsScreen> createState() => _MyComplaintsScreenState();
}

class _MyComplaintsScreenState extends State<MyComplaintsScreen> {
  final _db = DatabaseHelper.instance;
  late Future<List<Complaint>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = _db.getComplaintsByCitizen(widget.citizen.id!);
  }

  Future<void> _refresh() async {
    setState(_load);
    await _future;
  }

  Color _statusColor(String status) {
    switch (status) {
      case Complaint.statusInProgress:
        return AppColors.statusInProgress;
      case Complaint.statusResolved:
        return AppColors.statusResolved;
      default:
        return AppColors.statusPending;
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: FutureBuilder<List<Complaint>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final complaints = snapshot.data ?? [];
          if (complaints.isEmpty) {
            return LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: constraints.maxHeight,
                  child: const Center(child: Text('No complaints submitted yet.')),
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: complaints.length,
            itemBuilder: (context, index) {
              final c = complaints[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  leading: c.imagePath != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.file(File(c.imagePath!), width: 48, height: 48, fit: BoxFit.cover),
                        )
                      : const CircleAvatar(child: Icon(Icons.report_problem_outlined)),
                  title: Text(c.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${c.category} • ${c.location}\n${c.createdAt}'),
                  isThreeLine: true,
                  trailing: Chip(
                    label: Text(c.status, style: const TextStyle(color: Colors.white, fontSize: 12)),
                    backgroundColor: _statusColor(c.status),
                  ),
                  onTap: () => showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: Text(c.title),
                      content: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(c.description),
                            const SizedBox(height: 8),
                            Text('Category: ${c.category}'),
                            Text('Location: ${c.location}'),
                            Text('Status: ${c.status}'),
                            Text('Submitted: ${c.createdAt}'),
                          ],
                        ),
                      ),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
