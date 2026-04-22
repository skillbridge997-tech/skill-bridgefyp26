import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:student_tutor_app/providers/auth_provider.dart';
import 'package:student_tutor_app/providers/chat_provider.dart';
import 'package:student_tutor_app/screens/dashboard/tabs/account_tab.dart';
import 'package:student_tutor_app/screens/dashboard/tabs/chat_tab.dart';
import 'package:student_tutor_app/screens/dashboard/tabs/home_tab.dart';
import 'package:student_tutor_app/screens/dashboard/tabs/parent_home_tab.dart';
import 'package:student_tutor_app/screens/dashboard/tabs/sessions_tab.dart';
import 'package:student_tutor_app/screens/faq_chat_screen.dart';
import 'package:student_tutor_app/utils/constants.dart';

class DashboardScreen extends StatefulWidget {
  static const routeName = '/dashboard';
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  List<Widget> _getWidgetOptions(String role) {
    if (role == 'parent') {
      return const <Widget>[
        ParentHomeTab(),
        SessionsTab(),
        ChatTab(),
        AccountTab(),
      ];
    }
    return const <Widget>[
      HomeTab(),
      SessionsTab(),
      ChatTab(),
      AccountTab(),
    ];
  }

  @override
  void initState() {
    super.initState();
    // Initialize chat provider for unread count
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final chatProvider = Provider.of<ChatProvider>(context, listen: false);
      chatProvider.initialize(authProvider.token);
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    // Refresh unread count when switching to chat tab
    if (index == 2) {
      final chatProvider = Provider.of<ChatProvider>(context, listen: false);
      chatProvider.fetchUnreadCount();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final String role = authProvider.user?.role ?? 'student';
    final List<Widget> widgetOptions = _getWidgetOptions(role);

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: widgetOptions,
      ),

      floatingActionButton: role != 'parent' ? FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, FaqChatScreen.routeName);
        },
        backgroundColor: kPrimaryColor,
        tooltip: 'AI FAQ Assistant',
        child: const Icon(Icons.smart_toy, color: Colors.white),
      ) : null,

      bottomNavigationBar: Consumer<ChatProvider>(
        builder: (context, chatProvider, child) {
          return BottomNavigationBar(
            items: <BottomNavigationBarItem>[
              BottomNavigationBarItem(
                icon: const Icon(Icons.home_outlined),
                activeIcon: const Icon(Icons.home),
                label: role == 'parent' ? 'Children' : 'Home',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.calendar_today_outlined),
                activeIcon: Icon(Icons.calendar_today),
                label: 'Sessions',
              ),
              BottomNavigationBarItem(
                icon: _buildChatIcon(chatProvider.unreadCount, false),
                activeIcon: _buildChatIcon(chatProvider.unreadCount, true),
                label: 'Chat',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'My Account',
              ),
            ],
            currentIndex: _selectedIndex,
            selectedItemColor: kPrimaryColor,
            unselectedItemColor: kTextLightColor,
            onTap: _onItemTapped,
            type: BottomNavigationBarType.fixed,
            showUnselectedLabels: true,
            backgroundColor: Colors.white,
            elevation: 8,
          );
        },
      ),
    );
  }

  Widget _buildChatIcon(int unreadCount, bool isActive) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(isActive ? Icons.chat_bubble : Icons.chat_bubble_outline),
        if (unreadCount > 0)
          Positioned(
            right: -8,
            top: -4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: kErrorColor,
                borderRadius: BorderRadius.circular(10),
              ),
              constraints: const BoxConstraints(
                minWidth: 16,
                minHeight: 16,
              ),
              child: Text(
                unreadCount > 99 ? '99+' : unreadCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }
}