import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/primary_button.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'auth_form_validators.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final succeeded = await context.read<AuthViewModel>().register(
      displayName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
    if (succeeded && mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();
    return AppScaffold(
      showAppBar: false,
      body: LayoutBuilder(
        builder: (context, viewport) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: viewport.maxHeight - 32),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  _BackBrandHeader(onBack: () => Navigator.maybePop(context)),
                  const SizedBox(height: 12),
                  Text(
                    'Tạo tài khoản mới',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Bắt đầu hành trình chinh phục tiếng Anh từ A1 Cơ bản đến B1 Trung cấp.',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: AppColors.subtext),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const _FieldLabel('Họ và tên'),
                            TextFormField(
                              key: const Key('register-name'),
                              controller: _nameController,
                              textInputAction: TextInputAction.next,
                              textCapitalization: TextCapitalization.words,
                              validator: (value) =>
                                  AuthFormValidators.requiredText(
                                    value,
                                    label: 'họ và tên',
                                  ),
                              decoration: _inputDecoration(
                                hint: 'Nhập họ và tên',
                                icon: Icons.person_outline,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const _FieldLabel('Email'),
                            TextFormField(
                              key: const Key('register-email'),
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.email],
                              validator: AuthFormValidators.email,
                              decoration: _inputDecoration(
                                hint: 'Nhập email',
                                icon: Icons.mail_outline,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const _FieldLabel('Mật khẩu'),
                            TextFormField(
                              key: const Key('register-password'),
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.newPassword],
                              validator: AuthFormValidators.password,
                              decoration: _inputDecoration(
                                hint: 'Tối thiểu 8 ký tự',
                                icon: Icons.lock_outline,
                                suffix: _visibilityButton(
                                  hidden: _obscurePassword,
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const _FieldLabel('Xác nhận mật khẩu'),
                            TextFormField(
                              key: const Key('register-confirm-password'),
                              controller: _confirmPasswordController,
                              obscureText: _obscureConfirmation,
                              textInputAction: TextInputAction.done,
                              validator: (value) {
                                final passwordError =
                                    AuthFormValidators.password(value);
                                if (passwordError != null) return passwordError;
                                if (value != _passwordController.text) {
                                  return 'Mật khẩu xác nhận chưa khớp.';
                                }
                                return null;
                              },
                              onFieldSubmitted: (_) => _submit(),
                              decoration: _inputDecoration(
                                hint: 'Nhập lại mật khẩu',
                                icon: Icons.lock_reset_outlined,
                                suffix: _visibilityButton(
                                  hidden: _obscureConfirmation,
                                  onPressed: () => setState(
                                    () => _obscureConfirmation =
                                        !_obscureConfirmation,
                                  ),
                                ),
                              ),
                            ),
                            if (authViewModel.errorMessage != null) ...[
                              const SizedBox(height: 12),
                              _InlineError(authViewModel.errorMessage!),
                            ],
                            const SizedBox(height: 20),
                            PrimaryButton(
                              text: 'Đăng ký',
                              isLoading: authViewModel.isLoading,
                              onPressed: _submit,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(height: 20),
                  Center(
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text('Đã có tài khoản?'),
                        TextButton(
                          onPressed: authViewModel.isLoading
                              ? null
                              : () => Navigator.maybePop(context),
                          child: const Text('Đăng nhập'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BackBrandHeader extends StatelessWidget {
  final VoidCallback onBack;

  const _BackBrandHeader({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Quay lại',
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back),
          style: IconButton.styleFrom(
            side: const BorderSide(color: AppColors.outline),
            shape: const CircleBorder(),
            fixedSize: const Size(48, 48),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'English Roadmap',
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}

InputDecoration _inputDecoration({
  required String hint,
  required IconData icon,
  Widget? suffix,
}) {
  return InputDecoration(
    hintText: hint,
    prefixIcon: Icon(icon),
    suffixIcon: suffix,
  );
}

Widget _visibilityButton({
  required bool hidden,
  required VoidCallback onPressed,
}) {
  return IconButton(
    tooltip: hidden ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
    onPressed: onPressed,
    icon: Icon(
      hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
    ),
  );
}

class _InlineError extends StatelessWidget {
  final String message;

  const _InlineError(this.message);

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: AppColors.error),
    );
  }
}
