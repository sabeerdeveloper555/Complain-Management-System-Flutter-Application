import 'dart:io';

import 'package:flutter/material.dart';

import '../../db/database_helper.dart';
import '../../models/complaint.dart';
import '../../theme/app_colors.dart';

class AdminComplaintsScreen extends StatefulWidget {
  const AdminComplaintsScreen({super.key});

  @override
  State<AdminComplaintsScreen> createState() => _AdminComplaintsScreenState();
}

class _AdminComplaintsScreenState extends State<AdminComplaintsScreen> {
  final _db = DatabaseHelper.instance;
  late Future<List<Complaint>> _future;

  static const _statuses = [
    Complaint.statusPending,
    Complaint.statusInProgress,
    Complaint.statusResolved,
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = _db.getAllComplaints();
  }

  Future<void> _refresh() async {
    setState(_load);
    await _future;
  }

  Future<void> _updateStatus(Complaint c, String status) async {
    await _db.updateComplaintStatus(c.id!, status);
    _refresh();
  }

  Future<void> _delete(Complaint c) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete complaint?'),
        content: Text('This will permanently remove "${c.title}".'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed == true) {
      await _db.deleteComplaint(c.id!);
      _refresh();
    }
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
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (c.imagePath != null)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.file(File(c.imagePath!), width: 48, height: 48, fit: BoxFit.cover),
                            )
                          else
                            const CircleAvatar(child: Icon(Icons.report_problem_outlined)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(c.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text('${c.category} • ${c.location}', style: const TextStyle(fontSize: 12)),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                            onPressed: () => _delete(c),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(c.description),
                      const SizedBox(height: 8),
                      Text('Citizen ID: ${c.citizenId} • Submitted: ${c.createdAt}',
                          style: const TextStyle(fontSize: 11, color: Colors.grey)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: _statuses.map((s) {
                          final selected = c.status == s;
                          return ChoiceChip(
                            label: Text(s),
                            selected: selected,
                            selectedColor: _statusColor(s),
                            labelStyle: TextStyle(color: selected ? Colors.white : null),
                            onSelected: (_) => _updateStatus(c, s),
                          );
                        }).toList(),
                      ),
                    ],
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
