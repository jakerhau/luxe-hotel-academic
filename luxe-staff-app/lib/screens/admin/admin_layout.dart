import 'package:flutter/material.dart';
import '../../models/user.dart';
import '../../models/role.dart';
import '../../utils/logout_helper.dart';
import '../../widgets/hotel_selector.dart';
import '../manager/revenue_calendar_screen.dart';
import '../it/employee_management_screen.dart';
import '../it/hotel_management_screen.dart';
import '../it/room_type_management_screen.dart';
import '../it/room_management_screen.dart';
import '../manager/rate_plan_management_screen.dart';
import '../manager/rate_management_screen.dart';
import '../manager/inventory_management_screen.dart';
import '../manager/hotel_services_management_screen.dart';
import '../manager/booking_management_screen.dart';
import '../profile_screen.dart';

class AdminLayout extends StatefulWidget {
  final User currentUser;
  final String selectedRole;

  const AdminLayout({
    super.key,
    required this.currentUser,
    required this.selectedRole,
  });

  @override
  State<AdminLayout> createState() => _AdminLayoutState();
}

class _AdminLayoutState extends State<AdminLayout> {
  int? _selectedHotelId;
  int _currentMenuIndex = 0;

  @override
  void initState() {
    super.initState();
    // Set default hotel
    _selectedHotelId = widget.currentUser.hotelId;
  }

  /// Convert role code to role key for roleInfo lookup
  String _getRoleKey(String roleCode) {
    switch (roleCode) {
      case Role.itRoleCode:
        return Role.it;
      case Role.managerRoleCode:
        return Role.manager;
      case Role.frontDeskRoleCode:
        return Role.frontDesk;
      case Role.serviceDeskRoleCode:
        return Role.serviceDesk;
      case Role.outletRoleCode:
        return Role.outlet;
      case Role.housekeepingRoleCode:
        return Role.housekeeping;
      default:
        return roleCode;
    }
  }

  List<Map<String, dynamic>> _getMenuItems() {
    final isIT = widget.selectedRole == Role.itRoleCode;
    final isManager = widget.selectedRole == Role.managerRoleCode;

    final items = <Map<String, dynamic>>[];

    if (isIT) {
      items.addAll([
        {'icon': Icons.business, 'title': 'Hotels', 'route': 'hotels'},
        {'icon': Icons.people, 'title': 'Employees', 'route': 'employees'},
        {
          'icon': Icons.meeting_room,
          'title': 'Room Types',
          'route': 'room-types',
        },
        {'icon': Icons.hotel, 'title': 'Rooms', 'route': 'rooms'},
        // {
        //   'icon': Icons.settings,
        //   'title': 'Settings',
        //   'route': 'settings',
        // },
      ]);
    } else if (isManager) {
      items.addAll([
        {
          'icon': Icons.calendar_today,
          'title': 'Revenue Calendar',
          'route': 'revenue',
        },
        {'icon': Icons.book, 'title': 'Bookings', 'route': 'bookings'},
        {'icon': Icons.inventory_2, 'title': 'Inventory', 'route': 'inventory'},
        {
          'icon': Icons.receipt_long,
          'title': 'Rate Plans',
          'route': 'rate-plans',
        },
        {'icon': Icons.attach_money, 'title': 'Rates', 'route': 'rates'},
        {
          'icon': Icons.room_service,
          'title': 'Hotel Services',
          'route': 'hotel-services',
        },
      ]);
    }

    // Add Profile for all admin roles
    items.add({'icon': Icons.person, 'title': 'Profile', 'route': 'profile'});

    return items;
  }

  @override
  Widget build(BuildContext context) {
    final menuItems = _getMenuItems();
    final isWide = MediaQuery.of(context).size.width >= 1024;

    // Get panel title based on role
    final roleKey = _getRoleKey(widget.selectedRole);
    final roleInfo = Role.roleInfo[roleKey];
    final panelTitle = roleInfo?.name ?? 'Admin Panel';

    return Scaffold(
      appBar: isWide
          ? null
          : AppBar(title: Text(panelTitle), centerTitle: false),
      drawer: isWide
          ? null
          : Drawer(
              child: Column(
                children: [
                  DrawerHeader(
                    decoration: BoxDecoration(
                      color: Color(roleInfo?.color ?? 0xFF0D47A1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          panelTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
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
                            setState(() {
                              _currentMenuIndex = index;
                            });
                            Navigator.pop(context); // Close drawer
                          },
                        );
                      },
                    ),
                  ),
                  const Divider(),
                  // Hotel Selector at bottom of sidebar
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: HotelSelector(
                      selectedHotelId: _selectedHotelId,
                      onChanged: (hotelId) {
                        setState(() {
                          _selectedHotelId = hotelId;
                        });
                      },
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.logout),
                    title: const Text('Logout'),
                    onTap: () => performLogout(context),
                  ),
                ],
              ),
            ),
      body: isWide
          ? Row(
              children: [
                // Persistent sidebar on desktop widths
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
                      Container(
                        height: 120,
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        color: Color(
                          roleInfo?.color ?? 0xFF0D47A1,
                        ).withOpacity(0.12),
                        alignment: Alignment.bottomLeft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              panelTitle,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.currentUser.fullName,
                              style: const TextStyle(color: Colors.black54),
                            ),
                          ],
                        ),
                      ),
                      // subtitle moved into header above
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
                              },
                            );
                          },
                        ),
                      ),
                      const Divider(height: 1),
                      // Hotel Selector at bottom of sidebar
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: HotelSelector(
                          selectedHotelId: _selectedHotelId,
                          onChanged: (hotelId) {
                            setState(() {
                              _selectedHotelId = hotelId;
                            });
                          },
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.logout),
                        title: const Text('Logout'),
                        onTap: () => performLogout(context),
                      ),
                    ],
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: _buildBody()),
              ],
            )
          : _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_selectedHotelId == null) {
      return const Center(child: Text('Vui lòng chọn khách sạn'));
    }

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
    // Route to different screens based on selection
    switch (route) {
      case 'revenue':
        return RevenueCalendarScreen(
          key: ValueKey('revenue-$_selectedHotelId'),
          hotelId: _selectedHotelId!,
        );
      case 'hotels':
        return const HotelManagementScreen();
      case 'employees':
        return EmployeeManagementScreen(
          key: ValueKey('employees-$_selectedHotelId'),
          hotelId: _selectedHotelId ?? 0,
        );
      case 'room-types':
        return RoomTypeManagementScreen(
          key: ValueKey('room-types-$_selectedHotelId'),
          hotelId: _selectedHotelId!,
        );
      case 'rooms':
        return RoomManagementScreen(
          key: ValueKey('rooms-$_selectedHotelId'),
          hotelId: _selectedHotelId!,
        );
      case 'bookings':
        return const BookingManagementScreen();
      case 'inventory':
        return InventoryManagementScreen(
          key: ValueKey('inventory-$_selectedHotelId'),
          hotelId: _selectedHotelId!,
        );
      case 'rate-plans':
        return RatePlanManagementScreen(
          key: ValueKey('rate-plans-$_selectedHotelId'),
          hotelId: _selectedHotelId!,
        );
      case 'rates':
        return RateManagementScreen(
          key: ValueKey('rates-$_selectedHotelId'),
          hotelId: _selectedHotelId!,
        );
      case 'hotel-services':
        return HotelServicesManagementScreen(
          key: ValueKey('hotel-services-$_selectedHotelId'),
          hotelId: _selectedHotelId,
        );
      case 'profile':
        return ProfileScreen(user: widget.currentUser);
      case 'reports':
        return Center(
          child: Text('Reports Screen\nHotel ID: $_selectedHotelId'),
        );
      case 'settings':
        return Center(child: Text('Settings Screen'));
      default:
        return const Center(child: Text('Coming soon...'));
    }
  }
}
