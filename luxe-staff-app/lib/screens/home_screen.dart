import 'package:flutter/material.dart';
import 'send_tab.dart';
import 'receive_tab.dart';
import 'settings_tab.dart';

class HomeScreen extends StatefulWidget {
  final int initialTabIndex;

  const HomeScreen({super.key, this.initialTabIndex = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTabIndex,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ho Su Connect'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.send), text: 'Gửi'),
            Tab(icon: Icon(Icons.download), text: 'Nhận'),
            Tab(icon: Icon(Icons.settings), text: 'Cài đặt'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [SendTab(), ReceiveTab(), SettingsTab()],
      ),
    );
  }
}
