import 'dart:io';

import 'package:cal_scanner/app_widgets/buttons/back_button.dart';
import 'package:cal_scanner/core/extensions/context_extension.dart';
import 'package:cal_scanner/features/calories/presentation/widgets/food_edit_form.dart';
import 'package:cal_scanner/features/settings/presentation/widgets/api_key_setup_card.dart';
import 'package:cal_scanner/theme/app_colors.dart';
import 'package:cal_scanner/theme/app_typography.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/routes/app_routes.dart';
import '../../domain/entities/food.dart';
import '../cubit/food_log_cubit.dart';
import '../cubit/food_log_state.dart';

/// Runs the scan, then shows the estimate for the user to check and correct
/// before anything is saved.
class ScanResultScreen extends StatefulWidget {
  final File imageFile;

  const ScanResultScreen({super.key, required this.imageFile});

  @override
  State<ScanResultScreen> createState() => _ScanResultScreenState();
}

class _ScanResultScreenState extends State<ScanResultScreen> {
  bool _scanStarted = false;
  bool _analyzing = true;
  Food? _meal;
  String? _error;
  bool _needsApiKey = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _scanStarted) return;
      _scanStarted = true;
      context.read<FoodLogCubit>().addMealFromImage(widget.imageFile);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.surface,
      appBar: AppBar(
        backgroundColor: context.colors.surface,
        leading: AppBackButton(),
        centerTitle: false,
        title: Text(
          'Your meal',
          style: AppTypography.displaySmall.copyWith(fontSize: 19),
        ),
      ),
      body: SafeArea(
        child: BlocConsumer<FoodLogCubit, FoodLogState>(
          listener: (context, state) {
            if (state.isScanning) return;
            // Latch the first answer so a later cubit emit cannot wipe it.
            if (state.scannedMeal != null || state.error != null) {
              setState(() {
                _analyzing = false;
                _meal = state.scannedMeal;
                _error = state.error;
                _needsApiKey = state.needsApiKey;
              });
            }
          },
          builder: (context, state) {
            if (state.isScanning || _analyzing) return _analyzingView(context);
            if (_needsApiKey) return _apiKeyView(context);
            if (_error != null) return _errorView(context, _error!);
            if (_meal != null) return _confirmView(context, _meal!);
            return _analyzingView(context);
          },
        ),
      ),
    );
  }

  Widget _analyzingView(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CupertinoActivityIndicator(radius: 14),
          const SizedBox(height: 16),
          Text(
            'Analyzing your food...',
            style: AppTypography.headlineMedium.copyWith(fontSize: 16),
          ),
          const SizedBox(height: 6),
          Text(
            'Identifying dish & estimating nutrition',
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _apiKeyView(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 40),
      children: [
        ApiKeySetupCard(onAddKey: () => context.push(AppRoutes.settings)),
        const SizedBox(height: 20),
        Center(
          child: TextButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.camera_alt_outlined, size: 18),
            label: const Text('Back to my log'),
          ),
        ),
      ],
    );
  }

  Widget _errorView(BuildContext context, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 48),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Try another photo'),
          ),
        ],
      ),
    );
  }

  Widget _confirmView(BuildContext context, Food meal) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.file(
              widget.imageFile,
              height: 150.h,
              width: 130.w,
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: Text(
            'AI estimate: check it, fix the portion, then log it',
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 18),
        FoodEditForm(
          initial: meal,
          submitLabel: 'Add to log',
          onSubmit: (food) {
            context.read<FoodLogCubit>().logConfirmedMeal(food);
            Navigator.pop(context);
          },
          onCancel: () {
            context.read<FoodLogCubit>().discardScan();
            Navigator.pop(context);
          },
          cancelLabel: 'Discard this scan',
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '~  ',
              style: AppTypography.bodyLarge.copyWith(color: AppColors.kOrange),
            ),
            Flexible(
              child: Text(
                'Values are AI-powered estimates, not a lab measurement.',
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
