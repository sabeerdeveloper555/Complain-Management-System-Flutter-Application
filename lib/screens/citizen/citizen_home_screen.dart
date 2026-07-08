import 'package:flutter/material.dart';

import '../../models/citizen.dart';
import '../role_selection_screen.dart';
import 'announcements_screen.dart';
import 'feedback_screen.dart';
import 'my_complaints_screen.dart';
import 'submit_complaint_screen.dart';

class CitizenHomeScreen extends StatefulWidget {
  final Citizen citizen;

  const CitizenHomeScreen({super.key, required this.citizen});

  @override
  State<CitizenHomeScreen> createState() => _CitizenHomeScreenState();
}

class _CitizenHomeScreenState extends State<CitizenHomeScreen> {
  int _currentIndex = 0;

  late final List<Widget> _screens = [
    SubmitComplaintScreen(citizen: widget.citizen),
    MyComplaintsScreen(citizen: widget.citizen),
    const AnnouncementsScreen(),
    FeedbackScreen(citizen: widget.citizen),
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
        title: Text('Welcome, ${widget.citizen.name}'),
        actions: [
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout), tooltip: 'Logout'),
        ],
      ),
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.add_circle_outline), label: 'Submit'),
          NavigationDestination(icon: Icon(Icons.list_alt), label: 'My Complaints'),
          NavigationDestination(icon: Icon(Icons.campaign_outlined), label: 'Announcements'),
          NavigationDestination(icon: Icon(Icons.feedback_outlined), label: 'Feedback'),
        ],
      ),
    );
  }
}
