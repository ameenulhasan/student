import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:student/providers/notice_provider.dart';
import 'package:student/providers/role_provider.dart';
import 'package:student/providers/student_provider.dart';
import 'package:student/router/app_router.dart';
import 'package:student/screens/notice_screen.dart';
import 'package:student/screens/student_list_screen.dart';

/// Top-level two-tab shell with role switcher, drawer, and route-guarded report navigation.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.accessDenied = false});

  /// Whether navigation to an admin-only route was blocked by the route guard.
  final bool accessDenied;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ValueNotifier<int> _selectedIndex = ValueNotifier<int>(0);
  bool _isDialogShowing = false;

  @override
  void initState() {
    super.initState();
    if (widget.accessDenied) {
      _scheduleAccessDeniedDialog();
    }
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.accessDenied && widget.accessDenied) {
      _scheduleAccessDeniedDialog();
    }
  }

  @override
  void dispose() {
    _selectedIndex.dispose();
    super.dispose();
  }

  void _scheduleAccessDeniedDialog() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _isDialogShowing) return;
      _isDialogShowing = true;
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          icon: Icon(
            Icons.lock_outline_rounded,
            color: Theme.of(dialogContext).colorScheme.error,
            size: 32,
          ),
          title: const Text('Access Denied: Admin privileges required'),
          content: const Text(
            'Switch the active role to School Admin to open the Fee Defaulter Report.',
          ),
          actions: <Widget>[
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      ).whenComplete(() {
        _isDialogShowing = false;
        if (mounted) {
          context.go(AppRoutes.home);
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final roleProvider = context.watch<RoleProvider>();
    final noticeIsLoading = context.select<NoticeProvider, bool>(
      (provider) => provider.isLoading,
    );

    return ValueListenableBuilder<int>(
      valueListenable: _selectedIndex,
      builder: (context, index, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(index == 0 ? 'Student Attendance' : 'School Notices'),
            actions: <Widget>[
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: ActionChip(
                  avatar: Icon(
                    roleProvider.isSchoolAdmin
                        ? Icons.admin_panel_settings_rounded
                        : Icons.school_outlined,
                    size: 18,
                  ),
                  label: Text(roleProvider.role.label),
                  tooltip: 'Switch role (Teacher / School Admin)',
                  onPressed: () => context.read<RoleProvider>().toggleRole(),
                ),
              ),
              if (index == 0)
                PopupMenuButton<String>(
                  onSelected: (value) {
                    final studentProvider = context.read<StudentProvider>();
                    if (value == 'all_present') {
                      studentProvider.markAllPresent();
                    } else if (value == 'all_absent') {
                      studentProvider.markAllAbsent();
                    }
                  },
                  itemBuilder: (context) => const <PopupMenuEntry<String>>[
                    PopupMenuItem<String>(
                      value: 'all_present',
                      child: Text('Mark all present'),
                    ),
                    PopupMenuItem<String>(
                      value: 'all_absent',
                      child: Text('Mark all absent'),
                    ),
                  ],
                )
              else
                IconButton(
                  icon: const Icon(Icons.refresh_rounded),
                  tooltip: 'Refresh notices',
                  onPressed: noticeIsLoading
                      ? null
                      : () => context.read<NoticeProvider>().refreshNotices(),
                ),
            ],
          ),
          drawer: _HomeRoleDrawer(
            onSelectTab: (tabIndex) {
              Navigator.of(context).pop();
              _selectedIndex.value = tabIndex;
            },
          ),
          body: index == 0 ? const StudentListScreen() : const NoticeScreen(),
          bottomNavigationBar: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (nextIndex) =>
                _selectedIndex.value = nextIndex,
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.people_outline),
                selectedIcon: Icon(Icons.people),
                label: 'Students',
              ),
              NavigationDestination(
                icon: Icon(Icons.campaign_outlined),
                selectedIcon: Icon(Icons.campaign),
                label: 'Notices',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HomeRoleDrawer extends StatelessWidget {
  const _HomeRoleDrawer({required this.onSelectTab});

  final ValueChanged<int> onSelectTab;

  @override
  Widget build(BuildContext context) {
    final roleProvider = context.watch<RoleProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[colorScheme.primary, colorScheme.tertiary],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    roleProvider.isSchoolAdmin
                        ? Icons.admin_panel_settings_rounded
                        : Icons.school_rounded,
                    color: colorScheme.onPrimary,
                    size: 36,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Active Role: ${roleProvider.role.label}',
                    style: textTheme.titleMedium?.copyWith(
                      color: colorScheme.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    roleProvider.isSchoolAdmin
                        ? 'Full administrative access enabled'
                        : 'Standard teacher permissions',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onPrimary.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Switch Role',
                    style: textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: <Widget>[
                      ChoiceChip(
                        label: const Text('Teacher'),
                        selected: !roleProvider.isSchoolAdmin,
                        onSelected: (_) =>
                            context.read<RoleProvider>().setRole(UserRole.teacher),
                      ),
                      ChoiceChip(
                        label: const Text('School Admin'),
                        selected: roleProvider.isSchoolAdmin,
                        onSelected: (_) => context
                            .read<RoleProvider>()
                            .setRole(UserRole.schoolAdmin),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.people_outline),
              title: const Text('Student Attendance'),
              onTap: () => onSelectTab(0),
            ),
            ListTile(
              leading: const Icon(Icons.campaign_outlined),
              title: const Text('School Notices'),
              onTap: () => onSelectTab(1),
            ),
            ListTile(
              leading: const Icon(Icons.receipt_long_outlined),
              title: const Text('Fee Defaulter Report'),
              subtitle: const Text('School Admin only'),
              trailing: Icon(
                roleProvider.isSchoolAdmin
                    ? Icons.lock_open_rounded
                    : Icons.lock_outline_rounded,
                size: 18,
              ),
              onTap: () {
                Navigator.of(context).pop();
                context.go(AppRoutes.feeDefaulters);
              },
            ),
          ],
        ),
      ),
    );
  }
}
