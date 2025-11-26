import 'package:flutter/material.dart';
import '../../models/user.dart';
import '../../models/role.dart';
import '../role_selection_screen.dart';
import '../profile_screen.dart';

class HousekeepingLayout extends StatefulWidget {
  final User currentUser;

  const HousekeepingLayout({super.key, required this.currentUser});

  @override
  State<HousekeepingLayout> createState() => _HousekeepingLayoutState();
}

class _HousekeepingLayoutState extends State<HousekeepingLayout> {
  int _currentMenuIndex = 0;

  List<Map<String, dynamic>> _getMenuItems() {
    return [
      {'icon': Icons.assignment, 'title': 'Task hôm nay', 'route': 'today'},
      {'icon': Icons.done_all, 'title': 'Đã hoàn thành', 'route': 'done'},
      {'icon': Icons.build, 'title': 'Báo cáo bảo trì', 'route': 'maintenance'},
      {'icon': Icons.person, 'title': 'Hồ sơ cá nhân', 'route': 'profile'},
    ];
  }

  @override
  Widget build(BuildContext context) {
    final menuItems = _getMenuItems();
    final isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: isDesktop
          ? null
          : AppBar(title: const Text('Housekeeping'), centerTitle: false),
      drawer: isDesktop
          ? null
          : Drawer(
              child: Column(
                children: [
                  DrawerHeader(
                    decoration: BoxDecoration(
                      color: Color(
                        Role.roleInfo[Role.housekeeping]?.color ?? 0xFF388E3C,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            Text(
                              Role.roleInfo[Role.housekeeping]?.icon ?? '🧹',
                              style: const TextStyle(fontSize: 24),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Housekeeping',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.currentUser.fullName,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: menuItems.length,
                      itemBuilder: (context, index) {
                        final item = menuItems[index];
                        final isSelected = _currentMenuIndex == index;
                        return ListTile(
                          leading: Icon(
                            item['icon'] as IconData,
                            color: isSelected
                                ? Theme.of(context).primaryColor
                                : null,
                          ),
                          title: Text(
                            item['title'] as String,
                            style: TextStyle(
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isSelected
                                  ? Theme.of(context).primaryColor
                                  : null,
                            ),
                          ),
                          selected: isSelected,
                          onTap: () {
                            setState(() => _currentMenuIndex = index);
                            Navigator.pop(context); // Close drawer
                          },
                        );
                      },
                    ),
                  ),
                  const Divider(height: 1),
                  _buildLogoutButton(),
                ],
              ),
            ),
      body: isDesktop
          ? Row(
              children: [
                Container(
                  width: 280,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    border: Border(
                      right: BorderSide(color: Theme.of(context).dividerColor),
                    ),
                  ),
                  child: Column(
                    children: [
                      _buildHeader(),
                      Expanded(
                        child: ListView.builder(
                          itemCount: menuItems.length,
                          itemBuilder: (context, index) =>
                              _buildMenuItem(menuItems[index], index),
                        ),
                      ),
                      const Divider(height: 1),
                      _buildLogoutButton(),
                    ],
                  ),
                ),
                Expanded(child: _buildBody()),
              ],
            )
          : _buildBody(),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 120,
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: Color(
        Role.roleInfo[Role.housekeeping]?.color ?? 0xFF388E3C,
      ).withOpacity(0.12),
      alignment: Alignment.bottomLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Row(
            children: [
              Text(
                Role.roleInfo[Role.housekeeping]?.icon ?? '🧹',
                style: const TextStyle(fontSize: 24),
              ),
              const SizedBox(width: 8),
              const Text(
                'Housekeeping',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            widget.currentUser.fullName,
            style: const TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(Map<String, dynamic> item, int index) {
    final isSelected = _currentMenuIndex == index;
    return ListTile(
      leading: Icon(
        item['icon'] as IconData,
        color: isSelected ? Theme.of(context).primaryColor : null,
      ),
      title: Text(
        item['title'] as String,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? Theme.of(context).primaryColor : null,
        ),
      ),
      selected: isSelected,
      onTap: () => setState(() => _currentMenuIndex = index),
    );
  }

  Widget _buildLogoutButton() {
    return ListTile(
      leading: const Icon(Icons.logout),
      title: const Text('Đăng xuất'),
      onTap: () {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) =>
                RoleSelectionScreen(currentUser: widget.currentUser),
          ),
        );
      },
    );
  }

  Widget _buildBody() {
    final menuItems = _getMenuItems();
    final screens = <Widget>[];
    for (int i = 0; i < menuItems.length; i++) {
      final route = menuItems[i]['route'] as String;
      if (route == 'profile') {
        screens.add(ProfileScreen(user: widget.currentUser));
      } else {
        screens.add(
          Center(
            child: Text(
              '${menuItems[i]['title']}\n(Coming soon)',
              textAlign: TextAlign.center,
            ),
          ),
        );
      }
    }

    return IndexedStack(index: _currentMenuIndex, children: screens);
  }
}
