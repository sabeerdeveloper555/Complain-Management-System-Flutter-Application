import 'package:flutter/material.dart';

import '../../db/database_helper.dart';
import '../../models/complaint.dart';
import '../../theme/app_colors.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  final _db = DatabaseHelper.instance;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Column(
        children: [
          const Material(
            color: Colors.transparent,
            child: TabBar(
              isScrollable: true,
              tabs: [
                Tab(text: 'Citizen Registration'),
                Tab(text: 'Complaints'),
                Tab(text: 'Complaint Status'),
                Tab(text: 'Feedback'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _CitizenRegistrationReport(db: _db),
                _ComplaintReport(db: _db),
                _ComplaintStatusReport(db: _db),
                _FeedbackReport(db: _db),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportScaffold extends StatelessWidget {
  final Future<Widget> Function() builder;

  const _ReportScaffold({required this.builder});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: builder(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        return snapshot.data!;
      },
    );
  }
}

class _CitizenRegistrationReport extends StatelessWidget {
  final DatabaseHelper db;

  const _CitizenRegistrationReport({required this.db});

  @override
  Widget build(BuildContext context) {
    return _ReportScaffold(
      builder: () async {
        final citizens = await db.getAllCitizens();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SummaryHeader(label: 'Total Registered Citizens', value: '${citizens.length}'),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: citizens.length,
                separatorBuilder: (context, _) => const Divider(),
                itemBuilder: (context, index) {
                  final c = citizens[index];
                  return ListTile(
                    dense: true,
                    title: Text(c.name),
                    subtitle: Text('@${c.username} • ${c.contact}'),
                    trailing: Text(c.createdAt, style: const TextStyle(fontSize: 11)),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ComplaintReport extends StatelessWidget {
  final DatabaseHelper db;

  const _ComplaintReport({required this.db});

  @override
  Widget build(BuildContext context) {
    return _ReportScaffold(
      builder: () async {
        final complaints = await db.getAllComplaints();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SummaryHeader(label: 'Total Complaints', value: '${complaints.length}'),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: complaints.length,
                separatorBuilder: (context, _) => const Divider(),
                itemBuilder: (context, index) {
                  final c = complaints[index];
                  return ListTile(
                    dense: true,
                    title: Text(c.title),
                    subtitle: Text('${c.category} • ${c.location}'),
                    trailing: Text(c.status, style: const TextStyle(fontSize: 11)),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ComplaintStatusReport extends StatelessWidget {
  final DatabaseHelper db;

  const _ComplaintStatusReport({required this.db});

  @override
  Widget build(BuildContext context) {
    return _ReportScaffold(
      builder: () async {
        final complaints = await db.getAllComplaints();
        final counts = <String, int>{
          Complaint.statusPending: 0,
          Complaint.statusInProgress: 0,
          Complaint.statusResolved: 0,
        };
        for (final c in complaints) {
          counts[c.status] = (counts[c.status] ?? 0) + 1;
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: counts.entries.map((e) {
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: ListTile(
                title: Text(e.key),
                trailing: Text('${e.value}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _FeedbackReport extends StatelessWidget {
  final DatabaseHelper db;

  const _FeedbackReport({required this.db});

  @override
  Widget build(BuildContext context) {
    return _ReportScaffold(
      builder: () async {
        final feedback = await db.getAllFeedback();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SummaryHeader(label: 'Total Feedback Entries', value: '${feedback.length}'),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: feedback.length,
                separatorBuilder: (context, _) => const Divider(),
                itemBuilder: (context, index) {
                  final f = feedback[index];
                  return ListTile(
                    dense: true,
                    title: Text(f.message),
                    subtitle: Text(f.createdAt),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SummaryHeader extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryHeader({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: AppColors.primary.withValues(alpha: 0.08),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
