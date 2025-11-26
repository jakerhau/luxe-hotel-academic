import 'package:flutter/material.dart';
import '../../models/user.dart';
import '../../models/role.dart';
import '../../utils/logout_helper.dart';
import '../profile_screen.dart';
import 'booking_list_screen.dart';
import 'device_debug_screen.dart';
import 'walk_in_booking_screen.dart';

class FrontDeskLayout extends StatefulWidget {
  final User currentUser;

  const FrontDeskLayout({super.key, required this.currentUser});

  @override
  State<FrontDeskLayout> createState() => _FrontDeskLayoutState();
}

class _FrontDeskLayoutState extends State<FrontDeskLayout> {
  int _currentMenuIndex = 0;

  List<Map<String, dynamic>> _getMenuItems() {
    return [
      {
        'icon': Icons.person_add,
        'title': 'Đặt phòng Walk-in',
        'route': 'walk-in',
      },
      {
        'icon': Icons.calendar_today,
        'title': 'Arrivals (Sắp đến)',
        'route': 'arrivals',
      },
      {'icon': Icons.hotel, 'title': 'In-House (Đang ở)', 'route': 'in-house'},
      {
        'icon': Icons.exit_to_app,
        'title': 'Departures (Sắp đi)',
        'route': 'departures',
      },
      {'icon': Icons.search, 'title': 'Tìm kiếm Booking', 'route': 'search'},
      // {'icon': Icons.credit_card, 'title': 'Quản lý Thẻ từ', 'route': 'cards'},
      // {
      //   'icon': Icons.developer_mode,
      //   'title': 'Device Debug',
      //   'route': 'device-debug',
      // },
      {'icon': Icons.person, 'title': 'Profile', 'route': 'profile'},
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
          : AppBar(title: const Text('Front Desk'), centerTitle: false),
      drawer: isDesktop
          ? null
          : Drawer(
              child: Column(
                children: [
                  DrawerHeader(
                    decoration: BoxDecoration(
                      color: Color(
                        Role.roleInfo[Role.frontDesk]?.color ?? 0xFF1976D2,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            Text(
                              Role.roleInfo[Role.frontDesk]?.icon ?? '🏨',
                              style: const TextStyle(fontSize: 24),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Front Desk',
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
                // Sidebar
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
        Role.roleInfo[Role.frontDesk]?.color ?? 0xFF1976D2,
      ).withOpacity(0.12),
      alignment: Alignment.bottomLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Row(
            children: [
              Text(
                Role.roleInfo[Role.frontDesk]?.icon ?? '🏨',
                style: const TextStyle(fontSize: 24),
              ),
              const SizedBox(width: 8),
              const Text(
                'Front Desk',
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
      onTap: () {
        setState(() => _currentMenuIndex = index);
      },
    );
  }

  Widget _buildLogoutButton() {
    return ListTile(
      leading: const Icon(Icons.logout),
      title: const Text('Đăng xuất'),
      onTap: () => performLogout(context),
    );
  }

  Widget _buildBody() {
    final menuItems = _getMenuItems();
    if (_currentMenuIndex >= menuItems.length) {
      return const Center(child: Text('Invalid menu'));
    }

    // Build all screens once and reuse them with IndexedStack
    final screens = <Widget>[];
    for (int i = 0; i < menuItems.length; i++) {
      final route = menuItems[i]['route'] as String;
      screens.add(_buildScreen(route));
    }

    return IndexedStack(index: _currentMenuIndex, children: screens);
  }

  Widget _buildScreen(String route) {
    switch (route) {
      case 'walk-in':
        return WalkInBookingScreen(hotelId: widget.currentUser.hotelId);
      case 'arrivals':
        return BookingListScreen(
          hotelId: widget.currentUser.hotelId,
          filterType: 'arrivals',
        );
      case 'in-house':
        return BookingListScreen(
          hotelId: widget.currentUser.hotelId,
          filterType: 'in-house',
        );
      case 'departures':
        return BookingListScreen(
          hotelId: widget.currentUser.hotelId,
          filterType: 'departures',
        );
      case 'search':
        return BookingListScreen(
          hotelId: widget.currentUser.hotelId,
          filterType: 'search',
        );
      case 'cards':
        return Center(child: Text('Quản lý Thẻ từ\n(Coming soon)'));
      case 'device-debug':
        return const DeviceDebugScreen();
      case 'profile':
        return ProfileScreen(user: widget.currentUser);
      default:
        return const Center(child: Text('Coming soon...'));
    }
  }
}
