import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:student/models/notice_model.dart';
import 'package:student/providers/notice_provider.dart';

const double _kWideNoticeBreakpoint = 600;

/// Displays school notices / circulars fetched from the remote endpoint.
class NoticeScreen extends StatefulWidget {
  const NoticeScreen({super.key});

  @override
  State<NoticeScreen> createState() => _NoticeScreenState();
}

class _NoticeScreenState extends State<NoticeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<NoticeProvider>().loadNotices();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NoticeProvider>();
    final notices = provider.notices;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= _kWideNoticeBreakpoint;
          final horizontalPadding = isWide ? 24.0 : 16.0;

          if (provider.isLoading && notices.isEmpty) {
            return const _NoticeLoadingView();
          }

          if (provider.errorMessage != null && notices.isEmpty) {
            return _NoticeErrorView(
              message: provider.errorMessage!,
              onRetry: () => context.read<NoticeProvider>().refreshNotices(),
            );
          }

          if (notices.isEmpty) {
            return const Center(child: Text('No notices available.'));
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                children: <Widget>[
                  _NoticeHeroBanner(
                    noticeCount: notices.length,
                    horizontalPadding: horizontalPadding,
                  ),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () =>
                          context.read<NoticeProvider>().refreshNotices(),
                      child: isWide
                          ? GridView.builder(
                              padding: EdgeInsets.fromLTRB(
                                horizontalPadding,
                                4,
                                horizontalPadding,
                                24,
                              ),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: 14,
                                  crossAxisSpacing: 14,
                                  mainAxisExtent: 210,
                                ),
                                itemCount: notices.length,
                                itemBuilder: (context, index) => _NoticeCard(
                                  notice: notices[index],
                                  accentColor: _accentForIndex(index),
                                  margin: EdgeInsets.zero,
                                  maxBodyLines: 3,
                                  expandBody: true,
                                ),
                              )
                            : ListView.builder(
                                padding: EdgeInsets.fromLTRB(
                                  horizontalPadding,
                                  4,
                                  horizontalPadding,
                                  24,
                                ),
                                itemCount: notices.length,
                                itemBuilder: (context, index) => _NoticeCard(
                                  notice: notices[index],
                                  accentColor: _accentForIndex(index),
                                  margin: const EdgeInsets.only(bottom: 12),
                                  maxBodyLines: 4,
                                  expandBody: false,
                                ),
                              ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Color _accentForIndex(int index) {
    const palette = <Color>[
      Colors.indigo,
      Colors.teal,
      Colors.deepOrange,
      Colors.deepPurple,
      Colors.blue,
      Colors.pink,
    ];
    return palette[index % palette.length];
  }
}

class _NoticeHeroBanner extends StatelessWidget {
  const _NoticeHeroBanner({
    required this.noticeCount,
    required this.horizontalPadding,
  });

  final int noticeCount;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        8,
        horizontalPadding,
        12,
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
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
        child: Row(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colorScheme.onPrimary.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.campaign_rounded,
                color: colorScheme.onPrimary,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Latest Circulars',
                    style: textTheme.titleMedium?.copyWith(
                      color: colorScheme.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Tap any notice card to read the full announcement.',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onPrimary.withValues(alpha: 0.88),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: colorScheme.onPrimary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$noticeCount',
                style: textTheme.labelLarge?.copyWith(
                  color: colorScheme.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({
    required this.notice,
    required this.accentColor,
    required this.margin,
    required this.maxBodyLines,
    required this.expandBody,
  });

  final NoticeModel notice;
  final Color accentColor;
  final EdgeInsetsGeometry margin;
  final int maxBodyLines;
  final bool expandBody;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bodyText = Text(
      notice.body,
      maxLines: maxBodyLines,
      overflow: TextOverflow.ellipsis,
      style: textTheme.bodySmall?.copyWith(
        color: colorScheme.onSurfaceVariant,
        height: 1.4,
      ),
    );

    return Card(
      margin: margin,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: accentColor.withValues(alpha: 0.25)),
      ),
      child: InkWell(
        onTap: () => _showNoticeDetails(context, notice, accentColor),
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: accentColor, width: 4),
            ),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'CIRCULAR ${notice.id}',
                      style: textTheme.labelSmall?.copyWith(
                        color: accentColor,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.article_outlined,
                    size: 18,
                    color: accentColor,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                notice.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 6),
              if (expandBody) Expanded(child: bodyText) else bodyText,
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Text(
                    'Read full circular',
                    style: textTheme.labelMedium?.copyWith(
                      color: accentColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 15,
                    color: accentColor,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showNoticeDetails(
    BuildContext context,
    NoticeModel notice,
    Color accentColor,
  ) {
    final textTheme = Theme.of(context).textTheme;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: CircleAvatar(
          radius: 22,
          backgroundColor: accentColor.withValues(alpha: 0.14),
          foregroundColor: accentColor,
          child: const Icon(Icons.campaign_rounded),
        ),
        title: Text(
          'Notice #${notice.id}: ${notice.title}',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        content: SingleChildScrollView(
          child: Text(
            notice.body,
            style: textTheme.bodyMedium?.copyWith(height: 1.5),
          ),
        ),
        actions: <Widget>[
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _NoticeLoadingView extends StatelessWidget {
  const _NoticeLoadingView();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withValues(alpha: 0.45),
              shape: BoxShape.circle,
            ),
            child: const CircularProgressIndicator(),
          ),
          const SizedBox(height: 14),
          const Text('Loading school notices...'),
        ],
      ),
    );
  }
}

class _NoticeErrorView extends StatelessWidget {
  const _NoticeErrorView({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                CircleAvatar(
                  radius: 26,
                  backgroundColor: colorScheme.errorContainer,
                  foregroundColor: colorScheme.onErrorContainer,
                  child: const Icon(Icons.cloud_off_outlined, size: 28),
                ),
                const SizedBox(height: 14),
                Text(
                  'Unable to load school notices.',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
