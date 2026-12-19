import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/models/admin_list_models.dart';
import '../../data/repositories/admin_repository.dart';
import '../../l10n/app_localizations.dart';
import 'admin_shell.dart';
import 'paginated_list.dart';
import 'paginated_viewmodel.dart';

class SubmissionsView extends StatefulWidget {
  const SubmissionsView({super.key, this.status});

  final String? status;

  @override
  State<SubmissionsView> createState() => _SubmissionsViewState();
}

class _SubmissionsViewState extends State<SubmissionsView> {
  late final PaginatedViewModel<AdminSubmission> _viewModel;
  late final AdminRepository _repository;
  late String? _status;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _status = widget.status;
    _repository = context.read<AdminRepository>();
    _viewModel = PaginatedViewModel(
      (page, _) => _repository.loadSubmissions(
        page: page,
        status: _status,
      ),
    );
    _initialized = true;
    _viewModel.load();
  }

  @override
  void didUpdateWidget(covariant SubmissionsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.status != widget.status && _initialized) {
      _status = widget.status;
      _viewModel.load();
    }
  }

  @override
  void dispose() {
    if (_initialized) _viewModel.dispose();
    super.dispose();
  }

  void _selectStatus(String? status) {
    final path = status == null
        ? '/submissions'
        : '/submissions?status=$status';
    context.go(path);
  }

  Future<void> _approve(AdminSubmission submission) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.approve),
        content: Text(l10n.approveConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.approve),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await _repository.approveSubmission(submission.id);
      await _viewModel.load(page: _viewModel.page, query: '');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.approveSuccess)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.actionError)),
        );
      }
    }
  }

  Future<void> _reject(AdminSubmission submission) async {
    final l10n = AppLocalizations.of(context);
    final reasonController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.reject),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.rejectConfirmation),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: InputDecoration(
                labelText: l10n.rejectionReasonLabel,
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.reject),
          ),
        ],
      ),
    );
    final reason = reasonController.text.trim();
    reasonController.dispose();
    if (confirmed != true || !mounted) return;

    try {
      await _repository.rejectSubmission(submission.id, reason);
      await _viewModel.load(page: _viewModel.page, query: '');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.rejectSuccess)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.actionError)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return AdminShell(
      title: l10n.submissions,
      selectedRoute: '/submissions',
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.submissions,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: Text(l10n.all),
                selected: _status == null,
                onSelected: (_) => _selectStatus(null),
              ),
              ChoiceChip(
                label: Text(l10n.pending),
                selected: _status == 'pending',
                onSelected: (_) => _selectStatus('pending'),
              ),
              ChoiceChip(
                label: Text(l10n.approved),
                selected: _status == 'approved',
                onSelected: (_) => _selectStatus('approved'),
              ),
              ChoiceChip(
                label: Text(l10n.rejected),
                selected: _status == 'rejected',
                onSelected: (_) => _selectStatus('rejected'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: AnimatedBuilder(
              animation: _viewModel,
              builder: (context, _) => PaginatedList<AdminSubmission>(
                viewModel: _viewModel,
                itemBuilder: (context, submission) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.assignment_outlined),
                    title: Text(submission.name),
                    subtitle: Text(
                      [
                        if (submission.brand != null) submission.brand!,
                        if (submission.category != null) submission.category!,
                        if (submission.barcode != null)
                          'Code-barres : ${submission.barcode}',
                        if (submission.rejectionReason != null)
                          l10n.rejectionReason(submission.rejectionReason!),
                      ].join(' • '),
                    ),
                    trailing: submission.status == 'pending'
                        ? SizedBox(
                            width: 220,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Chip(
                                  label:
                                      Text(_statusLabel(submission.status, l10n)),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    OutlinedButton(
                                      onPressed: () => _reject(submission),
                                      child: Text(l10n.reject),
                                    ),
                                    const SizedBox(width: 8),
                                    FilledButton(
                                      onPressed: () => _approve(submission),
                                      child: Text(l10n.approve),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          )
                        : Chip(
                            label: Text(_statusLabel(submission.status, l10n)),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _statusLabel(String status, AppLocalizations l10n) {
    switch (status) {
      case 'pending':
        return l10n.statusPending;
      case 'approved':
        return l10n.statusApproved;
      case 'rejected':
        return l10n.statusRejected;
      default:
        return status;
    }
  }
}
