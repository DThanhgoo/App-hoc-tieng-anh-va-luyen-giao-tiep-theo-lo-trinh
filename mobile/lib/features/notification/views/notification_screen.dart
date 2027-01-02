import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/app_scaffold.dart';
import '../models/notification_permission_status.dart';
import '../viewmodels/notification_viewmodel.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<NotificationViewModel>().refreshPermissionStatus();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<NotificationViewModel>().refreshPermissionStatus();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<NotificationViewModel>();
    return AppScaffold(
      title: 'Thông báo',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Nhắc học', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(
            child: SwitchListTile(
              value: viewModel.isRegistered,
              onChanged: viewModel.isSyncing && !viewModel.isOptedIn
                  ? null
                  : (enabled) {
                      if (viewModel.isOptedIn && !viewModel.isRegistered) {
                        viewModel.disableReminders();
                        return;
                      }
                      if (enabled) {
                        viewModel.enableReminders();
                      } else {
                        viewModel.disableReminders();
                      }
                    },
              title: const Text('Nhận thông báo nhắc học'),
              subtitle: Text(_registrationLabel(viewModel)),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: Icon(
                _permissionIcon(viewModel.permissionStatus),
                color: _permissionGranted(viewModel.permissionStatus)
                    ? Theme.of(context).colorScheme.primary
                    : null,
              ),
              title: const Text('Quyền thông báo'),
              subtitle: Text(_permissionLabel(viewModel.permissionStatus)),
              trailing:
                  viewModel.permissionStatus ==
                          NotificationPermissionStatus.denied ||
                      viewModel.permissionStatus ==
                          NotificationPermissionStatus.deniedPermanently
                  ? TextButton(
                      onPressed: viewModel.isSyncing
                          ? null
                          : () async {
                              await viewModel.openNotificationSettings();
                              await viewModel.refreshPermissionStatus();
                            },
                      child: const Text('Cài đặt'),
                    )
                  : null,
            ),
          ),
          if (viewModel.isSyncing) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(),
            const SizedBox(height: 8),
            const Text('Đang đồng bộ thiết bị...'),
          ],
          if (viewModel.errorMessage case final error?) ...[
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.error_outline,
                  color: Theme.of(context).colorScheme.error,
                ),
                title: Text(error),
                trailing: IconButton(
                  tooltip: 'Thử lại',
                  onPressed: viewModel.isSyncing ? null : viewModel.retry,
                  icon: const Icon(Icons.refresh),
                ),
              ),
            ),
          ],
          if (viewModel.isOptedIn && !viewModel.isRegistered) ...[
            const SizedBox(height: 12),
            const Text(
              'Bạn đã chọn nhắc học nhưng thiết bị chưa được đăng ký thành công.',
            ),
          ],
          const SizedBox(height: 16),
          Text(
            'Thông báo chỉ được bật sau khi quyền thiết bị được cấp và đăng ký máy chủ thành công.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  bool _permissionGranted(NotificationPermissionStatus status) =>
      status == NotificationPermissionStatus.authorized ||
      status == NotificationPermissionStatus.provisional;

  IconData _permissionIcon(NotificationPermissionStatus status) =>
      switch (status) {
        NotificationPermissionStatus.authorized ||
        NotificationPermissionStatus.provisional => Icons.notifications_active,
        NotificationPermissionStatus.denied ||
        NotificationPermissionStatus.deniedPermanently =>
          Icons.notifications_off,
        NotificationPermissionStatus.notDetermined ||
        NotificationPermissionStatus.unknown => Icons.notifications_outlined,
      };

  String _permissionLabel(NotificationPermissionStatus status) =>
      switch (status) {
        NotificationPermissionStatus.authorized => 'Đã cho phép',
        NotificationPermissionStatus.provisional => 'Được phép tạm thời',
        NotificationPermissionStatus.denied => 'Đã bị từ chối trong cài đặt',
        NotificationPermissionStatus.deniedPermanently =>
          'Đã bị từ chối trong cài đặt',
        NotificationPermissionStatus.notDetermined => 'Chưa được yêu cầu',
        NotificationPermissionStatus.unknown => 'Chưa kiểm tra',
      };

  String _registrationLabel(NotificationViewModel viewModel) {
    if (viewModel.isRegistered) return 'Đã đồng bộ với máy chủ';
    if (viewModel.isSyncing) return 'Đang đồng bộ...';
    if (viewModel.isOptedIn) return 'Đang chờ đăng ký thiết bị';
    return 'Chưa bật';
  }
}
