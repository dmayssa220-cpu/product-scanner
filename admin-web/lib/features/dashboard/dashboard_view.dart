import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../admin/admin_shell.dart';
import 'dashboard_viewmodel.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardViewModel>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = context.watch<DashboardViewModel>();
    final l10n = AppLocalizations.of(context);
    return AdminShell(
      title: l10n.dashboard,
      selectedRoute: '/dashboard',
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.dashboard,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.dashboardHint,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          Expanded(child: _DashboardBody(dashboard: dashboard)),
        ],
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({required this.dashboard});

  final DashboardViewModel dashboard;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (dashboard.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (dashboard.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(dashboard.error!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: dashboard.load,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.retry),
            ),
          ],
        ),
      );
    }

    final data = dashboard.data;
    if (data == null) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth >= 1200
            ? (constraints.maxWidth - 32) / 3
            : constraints.maxWidth >= 700
                ? (constraints.maxWidth - 16) / 2
                : constraints.maxWidth;
        return SingleChildScrollView(
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _MetricCard(
                label: l10n.products,
                value: data.products,
                icon: Icons.inventory_2_outlined,
                color: Colors.blue,
                width: cardWidth,
                route: '/products',
              ),
              _MetricCard(
                label: l10n.users,
                value: data.users,
                icon: Icons.people_outline,
                color: Colors.purple,
                width: cardWidth,
                route: '/users',
              ),
              _MetricCard(
                label: l10n.pendingSubmissions,
                value: data.pendingSubmissions,
                icon: Icons.hourglass_top_outlined,
                color: Colors.orange,
                width: cardWidth,
                route: '/submissions?status=pending',
              ),
              _MetricCard(
                label: l10n.approvedSubmissions,
                value: data.approvedSubmissions,
                icon: Icons.check_circle_outline,
                color: Colors.green,
                width: cardWidth,
                route: '/submissions?status=approved',
              ),
              _MetricCard(
                label: l10n.rejectedSubmissions,
                value: data.rejectedSubmissions,
                icon: Icons.cancel_outlined,
                color: Colors.red,
                width: cardWidth,
                route: '/submissions?status=rejected',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.width,
    required this.route,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color color;
  final double width;
  final String route;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      width: width,
      height: 150,
      child: Card(
        child: InkWell(
          onTap: () => context.go(route),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: color.withValues(alpha: 0.12),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$value',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      Text(
                        label,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.viewDetails,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
