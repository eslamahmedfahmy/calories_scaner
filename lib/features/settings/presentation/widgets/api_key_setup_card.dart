import 'package:cal_scanner/core/config/groq_config.dart';
import 'package:cal_scanner/core/extensions/context_extension.dart';
import 'package:cal_scanner/theme/app_colors.dart';
import 'package:cal_scanner/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Shown wherever the app would otherwise say it cannot scan: it explains the
/// key in one line and offers the two things a new user needs, add a key or go
/// and get one.
class ApiKeySetupCard extends StatelessWidget {
  final VoidCallback onAddKey;
  final bool compact;

  const ApiKeySetupCard({
    super.key,
    required this.onAddKey,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.key_outlined,
            size: compact ? 32 : 44,
            color: AppColors.kOrange,
          ),
          const SizedBox(height: 12),
          Text(
            'Add your own Groq key to scan meals',
            textAlign: TextAlign.center,
            style: AppTypography.headlineMedium.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            'A scan sends the photo to Groq, which needs a key. The key is free, '
            'it stays on your device, and you can remove it any time.',
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              onPressed: onAddKey,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.kOrange,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: Text(
                'Add my key',
                style: AppTypography.headlineMedium.copyWith(
                  fontSize: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => openApiKeyPage(),
            child: Text(
              'Get a free key',
              style: AppTypography.bodyMedium.copyWith(
                color: context.colors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens Groq's key page, where a free key takes about a minute to create.
Future<void> openApiKeyPage() async {
  final uri = Uri.parse(GroqConfig.apiKeyPageUrl);
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}
