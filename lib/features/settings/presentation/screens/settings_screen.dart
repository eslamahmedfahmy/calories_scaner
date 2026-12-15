import 'package:cal_scanner/app_widgets/buttons/back_button.dart';
import 'package:cal_scanner/core/di/service_locator.dart';
import 'package:cal_scanner/core/extensions/context_extension.dart';
import 'package:cal_scanner/core/security/api_key_store.dart';
import 'package:cal_scanner/theme/app_colors.dart';
import 'package:cal_scanner/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/api_key_setup_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _controller = TextEditingController();
  final _store = sl<ApiKeyStore>();

  bool _loading = true;
  bool _saved = false;
  bool _obscure = true;
  String _masked = '';
  String? _message;
  bool _messageIsError = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final key = await _store.read();
    if (!mounted) return;
    setState(() {
      _saved = key.isNotEmpty;
      _masked = key.isEmpty ? '' : ApiKeyStore.mask(key);
      _loading = false;
    });
  }

  Future<void> _save() async {
    final typed = _controller.text.trim();
    if (typed.isEmpty) {
      setState(() {
        _message = 'Paste a key first, or tap Get a free key.';
        _messageIsError = true;
      });
      return;
    }
    await _store.save(typed);
    if (!mounted) return;
    _controller.clear();
    setState(() {
      _message = typed.startsWith('gsk_')
          ? 'Key saved.'
          : 'Saved. Groq keys usually start with gsk_, so double-check it if scanning fails.';
      _messageIsError = false;
    });
    await _load();
  }

  Future<void> _remove() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove the key?'),
        content: const Text(
          'Scanning stops working until you add a key again. Your logged meals stay.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep it'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _store.clear();
    if (!mounted) return;
    setState(() {
      _message = 'Key removed.';
      _messageIsError = false;
    });
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Settings',
          style: AppTypography.displaySmall.copyWith(fontSize: 19),
        ),
        leading: const AppBackButton(),
        backgroundColor: context.colors.surface,
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                children: [
                  _card(
                    context,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Groq API key',
                              style: AppTypography.headlineMedium.copyWith(
                                fontSize: 17,
                              ),
                            ),
                          ),
                          _statusChip(context),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _saved
                            ? 'Saved on this device as $_masked. Scanning uses it.'
                            : 'No key yet. Scanning needs one; it is free to create.',
                        style: AppTypography.bodyMedium.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      if (_saved) ...[
                        const SizedBox(height: 14),
                        OutlinedButton.icon(
                          onPressed: _remove,
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: const Text('Remove key'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      TextField(
                        controller: _controller,
                        obscureText: _obscure,
                        autocorrect: false,
                        enableSuggestions: false,
                        style: AppTypography.bodyMedium,
                        decoration: InputDecoration(
                          labelText: _saved
                              ? 'Replace with a new key'
                              : 'Paste your key',
                          hintText: 'gsk_...',
                          filled: true,
                          fillColor: context.colors.surface,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              size: 20,
                            ),
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 48,
                              child: FilledButton(
                                onPressed: _save,
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.kOrange,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                child: Text(
                                  'Save key',
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: SizedBox(
                              height: 48,
                              child: OutlinedButton(
                                onPressed: () => openApiKeyPage(),
                                style: OutlinedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                child: Text(
                                  'Get a free key',
                                  style: AppTypography.bodyMedium.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_message != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _message!,
                          style: AppTypography.bodySmall.copyWith(
                            color: _messageIsError
                                ? context.colors.error
                                : context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  _card(
                    context,
                    children: [
                      Text(
                        'Where the key goes',
                        style: AppTypography.headlineMedium.copyWith(
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'The key is kept in this device\'s secure storage and sent '
                        'only to Groq, in the scan request itself. Nothing is sent '
                        'to a server of ours, because there is none. On the web '
                        'build the key stays in this browser and you can remove it '
                        'here whenever you want.',
                        style: AppTypography.bodyMedium.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Anyone holding a key can spend its quota, so if a key '
                        'leaks, delete it in the Groq console and paste a new one '
                        'here.',
                        style: AppTypography.bodySmall.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _card(
                    context,
                    children: [
                      Text(
                        'Your meals',
                        style: AppTypography.headlineMedium.copyWith(
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Meals are stored on this device only. Nothing syncs, and '
                        'nothing leaves the app except the photo you choose to '
                        'scan. Export a day as a PDF from the home screen if you '
                        'want a copy.',
                        style: AppTypography.bodyMedium.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
      ),
    );
  }

  Widget _statusChip(BuildContext context) {
    final color = _saved ? Colors.green : context.colors.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _saved ? 'Saved' : 'Not set',
        style: AppTypography.bodySmall.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _card(BuildContext context, {required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}
