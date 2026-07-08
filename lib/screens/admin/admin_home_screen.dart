import 'package:flutter/material.dart';

import '../../services/admin_api_service.dart';
import '../../theme/app_colors.dart';
import '../role_selection_screen.dart';
import 'admin_announcements_screen.dart';
import 'admin_citizens_screen.dart';
import 'admin_complaints_screen.dart';
import 'admin_feedback_screen.dart';
import 'admin_reports_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  final AdminUser admin;

  const AdminHomeScreen({super.key, required this.admin});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _currentIndex = 0;

  static const _titles = [
    'Citizens',
    'Complaints',
    'Announcements',
    'Feedback',
    'Reports',
  ];

  late final List<Widget> _screens = [
    const AdminCitizensScreen(),
    const AdminComplaintsScreen(),
    const AdminAnnouncementsScreen(),
    const AdminFeedbackScreen(),
    const AdminReportsScreen(),
  ];

  void _logout() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Admin • ${_titles[_currentIndex]}'),
        actions: [
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout), tooltip: 'Logout'),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: AppColors.primary),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const CircleAvatar(child: Icon(Icons.admin_panel_settings)),
                  const SizedBox(height: 8),
                  Text(widget.admin.fullName, style: const TextStyle(color: Colors.white, fontSize: 18)),
                  Text(widget.admin.email, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
            for (var i = 0; i < _titles.length; i++)
              ListTile(
                leading: Icon(_iconFor(i)),
                title: Text(_titles[i]),
                selected: _currentIndex == i,
                onTap: () {
                  setState(() => _currentIndex = i);
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
      body: IndexedStack(index: _currentIndex, children: _screens),
    );
  }

  IconData _iconFor(int index) {
    switch (index) {
      case 0:
        return Icons.people_outline;
      case 1:
        return Icons.report_gmailerrorred_outlined;
      case 2:
        return Icons.campaign_outlined;
      case 3:
        return Icons.feedback_outlined;
      default:
        return Icons.bar_chart_outlined;
    }
  }
}
