import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:student/models/student_model.dart';
import 'package:student/providers/student_provider.dart';
import 'package:student/router/app_router.dart';

/// Screen width breakpoint separating mobile from tablet/desktop layouts.
const double _kWideLayoutBreakpoint = 600;

/// Displays and manages the student attendance roster via [StudentProvider].
class StudentListScreen extends StatelessWidget {
  const StudentListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudentProvider>();
    final students = provider.filteredStudents;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= _kWideLayoutBreakpoint;
          final horizontalPadding = isWide ? 24.0 : 16.0;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                children: <Widget>[
                  _StudentSearchField(horizontalPadding: horizontalPadding),
                  _AttendanceSummaryHeader(
                    totalCount: provider.totalCount,
                    presentCount: provider.presentCount,
                    absentCount: provider.absentCount,
                    activeFilter: provider.filter,
                    isSaving: provider.isSaving,
                    onFilterSelected: context.read<StudentProvider>().setFilter,
                    onSaveOffline: () => _handleSaveOffline(context),
                    horizontalPadding: horizontalPadding,
                  ),
                  Expanded(
                    child: students.isEmpty
                        ? _EmptyRosterView(
                            hasSearchQuery: provider.searchQuery.trim().isNotEmpty,
                          )
                        : _ResponsiveStudentCollection(
                            students: students,
                            isWide: isWide,
                            horizontalPadding: horizontalPadding,
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddStudentDialog(context),
        tooltip: 'Add student',
        icon: const Icon(Icons.add),
        label: const Text('Add Student'),
      ),
    );
  }

  Future<void> _showAddStudentDialog(BuildContext context) async {
    final student = await showDialog<StudentModel>(
      context: context,
      builder: (_) => const _AddStudentDialog(),
    );
    if (student != null && context.mounted) {
      context.read<StudentProvider>().addStudent(student);
    }
  }

  Future<void> _handleSaveOffline(BuildContext context) async {
    final provider = context.read<StudentProvider>();
    final saved = await provider.saveOffline();
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            saved
                ? 'Attendance saved offline (${provider.totalCount} students).'
                : 'Failed to save attendance offline.',
          ),
        ),
      );
  }
}

class _ResponsiveStudentCollection extends StatelessWidget {
  const _ResponsiveStudentCollection({
    required this.students,
    required this.isWide,
    required this.horizontalPadding,
  });

  final List<StudentModel> students;
  final bool isWide;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    if (isWide) {
      return GridView.builder(
        padding: EdgeInsets.fromLTRB(horizontalPadding, 8, horizontalPadding, 96),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          mainAxisExtent: 104,
        ),
        itemCount: students.length,
        itemBuilder: (context, index) {
          return _StudentTile(
            student: students[index],
            margin: EdgeInsets.zero,
          );
        },
      );
    }

    return ListView.builder(
      padding: EdgeInsets.fromLTRB(horizontalPadding, 4, horizontalPadding, 96),
      itemCount: students.length,
      itemBuilder: (context, index) {
        return _StudentTile(
          student: students[index],
          margin: const EdgeInsets.only(bottom: 10),
        );
      },
    );
  }
}

class _StudentSearchField extends StatefulWidget {
  const _StudentSearchField({required this.horizontalPadding});

  final double horizontalPadding;

  @override
  State<_StudentSearchField> createState() => _StudentSearchFieldState();
}

class _StudentSearchFieldState extends State<_StudentSearchField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: context.read<StudentProvider>().searchQuery,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasQuery = context.select<StudentProvider, bool>(
      (provider) => provider.searchQuery.isNotEmpty,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        widget.horizontalPadding,
        10,
        widget.horizontalPadding,
        0,
      ),
      child: TextField(
        controller: _controller,
        textInputAction: TextInputAction.search,
        onChanged: context.read<StudentProvider>().setSearchQuery,
        decoration: InputDecoration(
          hintText: 'Search by name or roll no...',
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: hasQuery
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  tooltip: 'Clear search',
                  onPressed: () {
                    _controller.clear();
                    context.read<StudentProvider>().setSearchQuery('');
                  },
                )
              : null,
          filled: true,
          fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
          isDense: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: colorScheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
          ),
        ),
      ),
    );
  }
}

class _EmptyRosterView extends StatelessWidget {
  const _EmptyRosterView({required this.hasSearchQuery});

  final bool hasSearchQuery;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              hasSearchQuery ? Icons.search_off : Icons.people_outline,
              size: 48,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              hasSearchQuery
                  ? 'No students match your search.'
                  : 'No students match this filter.',
              style: textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              hasSearchQuery
                  ? 'Try another name, roll number, or clear search.'
                  : 'Try another filter or tap Add Student.',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _AttendanceSummaryHeader extends StatelessWidget {
  const _AttendanceSummaryHeader({
    required this.totalCount,
    required this.presentCount,
    required this.absentCount,
    required this.activeFilter,
    required this.isSaving,
    required this.onFilterSelected,
    required this.onSaveOffline,
    required this.horizontalPadding,
  });

  final int totalCount;
  final int presentCount;
  final int absentCount;
  final AttendanceFilter activeFilter;
  final bool isSaving;
  final ValueChanged<AttendanceFilter> onFilterSelected;
  final VoidCallback onSaveOffline;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final attendanceRate = totalCount == 0 ? 0.0 : presentCount / totalCount;
    final attendancePercent = (attendanceRate * 100).round();

    return Padding(
      padding: EdgeInsets.fromLTRB(horizontalPadding, 10, horizontalPadding, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  colorScheme.primary,
                  colorScheme.tertiary,
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.fact_check_rounded,
                      color: colorScheme.onPrimary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Today's Attendance",
                        style: textTheme.titleSmall?.copyWith(
                          color: colorScheme.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.onPrimary.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$attendancePercent% Present',
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: attendanceRate,
                    minHeight: 6,
                    backgroundColor: colorScheme.onPrimary.withValues(
                      alpha: 0.22,
                    ),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      colorScheme.onPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _SummaryStatCard(
                        label: 'Total',
                        count: totalCount,
                        icon: Icons.groups_rounded,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SummaryStatCard(
                        label: 'Present',
                        count: presentCount,
                        icon: Icons.check_circle_outline_rounded,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SummaryStatCard(
                        label: 'Absent',
                        count: absentCount,
                        icon: Icons.cancel_outlined,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    ChoiceChip(
                      label: const Text('All'),
                      selected: activeFilter == AttendanceFilter.all,
                      onSelected: (_) => onFilterSelected(AttendanceFilter.all),
                    ),
                    ChoiceChip(
                      label: const Text('Present'),
                      selected: activeFilter == AttendanceFilter.present,
                      onSelected: (_) =>
                          onFilterSelected(AttendanceFilter.present),
                    ),
                    ChoiceChip(
                      label: const Text('Absent'),
                      selected: activeFilter == AttendanceFilter.absent,
                      onSelected: (_) =>
                          onFilterSelected(AttendanceFilter.absent),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    FilledButton.tonalIcon(
                      onPressed: isSaving ? null : onSaveOffline,
                      icon: const Icon(Icons.save_outlined),
                      label: Text(isSaving ? 'Saving...' : 'Save Offline'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => context.go(AppRoutes.feeDefaulters),
                      icon: const Icon(Icons.receipt_long_outlined),
                      label: const Text('Fee Defaulter Report'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryStatCard extends StatelessWidget {
  const _SummaryStatCard({
    required this.label,
    required this.count,
    required this.icon,
  });

  final String label;
  final int count;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      decoration: BoxDecoration(
        color: colorScheme.onPrimary.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(icon, size: 16, color: colorScheme.onPrimary),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              '$count $label',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelMedium?.copyWith(
                color: colorScheme.onPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StudentTile extends StatelessWidget {
  const _StudentTile({required this.student, required this.margin});

  final StudentModel student;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<StudentProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final statusColor = student.isPresent
        ? Colors.green.shade600
        : colorScheme.error;
    final phoneLabel = student.guardianPhone ?? 'No guardian phone';

    return Card(
      margin: margin,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: statusColor.withValues(alpha: 0.25)),
      ),
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: statusColor, width: 4),
          ),
        ),
        child: Center(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            leading: Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${student.rollNo}',
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
            title: Text(
              student.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              '$phoneLabel • ${student.isPresent ? 'Present' : 'Absent'}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: colorScheme.onSurfaceVariant),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Switch(
                  value: student.isPresent,
                  activeThumbColor: Colors.green.shade700,
                  onChanged: (_) => provider.toggleAttendance(student.id),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Remove student',
                  onPressed: () => provider.removeStudent(student.id),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddStudentDialog extends StatefulWidget {
  const _AddStudentDialog();

  @override
  State<_AddStudentDialog> createState() => _AddStudentDialogState();
}

class _AddStudentDialogState extends State<_AddStudentDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _rollNoController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  @override
  void dispose() {
    _rollNoController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final trimmedPhone = _phoneController.text.trim();
    final student = StudentModel(
      id: 'stu-${DateTime.now().microsecondsSinceEpoch}',
      rollNo: int.parse(_rollNoController.text.trim()),
      name: _nameController.text.trim(),
      guardianPhone: trimmedPhone.isEmpty ? null : trimmedPhone,
    );
    Navigator.of(context).pop(student);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      icon: const Icon(Icons.person_add_alt_1_rounded),
      title: const Text('Add Student'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextFormField(
              controller: _rollNoController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Roll No',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final parsed = int.tryParse(value?.trim() ?? '');
                if (parsed == null || parsed <= 0) {
                  return 'Enter a valid roll number';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter student name';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Guardian Phone (optional)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Add'),
        ),
      ],
    );
  }
}
