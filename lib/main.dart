import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:student/providers/notice_provider.dart';
import 'package:student/providers/role_provider.dart';
import 'package:student/providers/student_provider.dart';
import 'package:student/router/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final studentProvider = StudentProvider();
  await studentProvider.loadSavedAttendance();
  runApp(MainApp(studentProvider: studentProvider));
}

class MainApp extends StatefulWidget {
  const MainApp({
    super.key,
    this.studentProvider,
    this.noticeProvider,
    this.roleProvider,
  });

  /// Optional [StudentProvider] instance injected for testing.
  final StudentProvider? studentProvider;

  /// Optional [NoticeProvider] instance injected for testing.
  final NoticeProvider? noticeProvider;

  /// Optional [RoleProvider] instance injected for testing.
  final RoleProvider? roleProvider;

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  late final RoleProvider _roleProvider;
  late final bool _ownsRoleProvider;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _ownsRoleProvider = widget.roleProvider == null;
    _roleProvider = widget.roleProvider ?? RoleProvider();
    _router = createAppRouter(_roleProvider);
  }

  @override
  void dispose() {
    _router.dispose();
    if (_ownsRoleProvider) {
      _roleProvider.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        if (widget.studentProvider != null)
          ChangeNotifierProvider<StudentProvider>.value(
            value: widget.studentProvider!,
          )
        else
          ChangeNotifierProvider<StudentProvider>(
            create: (_) => StudentProvider()..loadSavedAttendance(),
          ),
        if (widget.noticeProvider != null)
          ChangeNotifierProvider<NoticeProvider>.value(
            value: widget.noticeProvider!,
          )
        else
          ChangeNotifierProvider<NoticeProvider>(
            create: (_) => NoticeProvider(),
          ),
        ChangeNotifierProvider<RoleProvider>.value(value: _roleProvider),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'Student Attendance',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          cardTheme: CardThemeData(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: Colors.grey.shade300),
            ),
          ),
        ),
        routerConfig: _router,
      ),
    );
  }
}
