import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Sample fee defaulter record displayed on [FeeDefaulterReportScreen].
class _FeeDefaulterEntry {
  const _FeeDefaulterEntry({
    required this.rollNo,
    required this.studentName,
    required this.grade,
    required this.amountDue,
    required this.dueSince,
    required this.guardianPhone,
  });

  final int rollNo;
  final String studentName;
  final String grade;
  final int amountDue;
  final String dueSince;
  final String guardianPhone;
}

/// Admin-only report listing students with pending tuition fees.
class FeeDefaulterReportScreen extends StatelessWidget {
  const FeeDefaulterReportScreen({super.key});

  static const List<_FeeDefaulterEntry> _entries = <_FeeDefaulterEntry>[
    _FeeDefaulterEntry(
      rollNo: 2,
      studentName: 'Maya Patel',
      grade: 'Grade 8-A',
      amountDue: 4500,
      dueSince: '15 Nov 2026',
      guardianPhone: '+91 98111 22334',
    ),
    _FeeDefaulterEntry(
      rollNo: 7,
      studentName: 'Rohan Nair',
      grade: 'Grade 8-A',
      amountDue: 3200,
      dueSince: '01 Dec 2026',
      guardianPhone: '+91 97440 55667',
    ),
    _FeeDefaulterEntry(
      rollNo: 14,
      studentName: 'Ananya Iyer',
      grade: 'Grade 9-B',
      amountDue: 6000,
      dueSince: '05 Nov 2026',
      guardianPhone: '+91 99001 88776',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final totalDue = _entries.fold<int>(0, (sum, e) => sum + e.amountDue);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back to Home',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
        ),
        title: const Text('Fee Defaulter Report'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: LinearGradient(
                      colors: <Color>[
                        colorScheme.error,
                        colorScheme.tertiary,
                      ],
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.admin_panel_settings_rounded,
                        color: colorScheme.onError,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'School Admin Financial Report',
                              style: textTheme.titleMedium?.copyWith(
                                color: colorScheme.onError,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${_entries.length} overdue accounts • Total due: ₹$totalDue',
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onError.withValues(
                                  alpha: 0.9,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _entries.length,
                  itemBuilder: (context, index) {
                    final entry = _entries[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: colorScheme.errorContainer,
                          foregroundColor: colorScheme.onErrorContainer,
                          child: Text('${entry.rollNo}'),
                        ),
                        title: Text(
                          '${entry.studentName} (${entry.grade})',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          'Due since ${entry.dueSince} • ${entry.guardianPhone}',
                        ),
                        trailing: Text(
                          '₹${entry.amountDue}',
                          style: textTheme.titleSmall?.copyWith(
                            color: colorScheme.error,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
