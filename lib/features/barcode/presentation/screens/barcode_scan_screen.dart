import 'package:cal_scanner/app_widgets/buttons/back_button.dart';
import 'package:cal_scanner/core/di/service_locator.dart';
import 'package:cal_scanner/core/extensions/context_extension.dart';
import 'package:cal_scanner/features/barcode/data/openfoodfacts_client.dart';
import 'package:cal_scanner/features/barcode/domain/entities/product_nutrition.dart';
import 'package:cal_scanner/features/calories/presentation/cubit/food_log_cubit.dart';
import 'package:cal_scanner/features/calories/presentation/widgets/food_edit_form.dart';
import 'package:cal_scanner/theme/app_colors.dart';
import 'package:cal_scanner/theme/app_typography.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Scan the barcode on a packet and log the product.
///
/// Packaged food has a printed barcode and published nutrition, so this needs
/// no model and no key: Open Food Facts answers with the numbers per 100 g and
/// the user sets how much they ate.
class BarcodeScanScreen extends StatefulWidget {
  const BarcodeScanScreen({super.key});

  @override
  State<BarcodeScanScreen> createState() => _BarcodeScanScreenState();
}

class _BarcodeScanScreenState extends State<BarcodeScanScreen> {
  final _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.upcA,
      BarcodeFormat.upcE,
      BarcodeFormat.code128,
    ],
  );
  final _manualController = TextEditingController();

  bool _busy = false;
  bool _manual = false;
  String? _error;
  ProductNutrition? _product;

  @override
  void dispose() {
    _controller.dispose();
    _manualController.dispose();
    super.dispose();
  }

  Future<void> _lookup(String code) async {
    if (_busy || _product != null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    await _controller.stop();

    final result = await sl<OpenFoodFactsClient>().lookup(code);
    if (!mounted) return;
    result.match(
      (failure) => setState(() {
        _busy = false;
        _error = failure.message;
      }),
      (product) => setState(() {
        _busy = false;
        _product = product;
      }),
    );
  }

  void _onDetect(BarcodeCapture capture) {
    if (capture.barcodes.isEmpty) return;
    final code = capture.barcodes.first.rawValue;
    if (code == null || code.isEmpty) return;
    _lookup(code);
  }

  Future<void> _scanAgain() async {
    setState(() {
      _product = null;
      _error = null;
    });
    await _controller.start();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.surface,
      appBar: AppBar(
        title: Text(
          'Scan a barcode',
          style: AppTypography.displaySmall.copyWith(fontSize: 19),
        ),
        leading: const AppBackButton(),
        backgroundColor: context.colors.surface,
      ),
      body: SafeArea(child: _body(context)),
    );
  }

  Widget _body(BuildContext context) {
    if (_product != null) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Text(
            'Found it',
            style: AppTypography.headlineMedium.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 4),
          Text(
            'Set how much you ate, then check the numbers against the packet.',
            style: AppTypography.bodyMedium.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          FoodEditForm(
            initial: _product!.toFood(),
            submitLabel: 'Add to log',
            onSubmit: (food) {
              context.read<FoodLogCubit>().logConfirmedMeal(food);
              context.pop();
            },
            onCancel: _scanAgain,
            cancelLabel: 'Scan another',
          ),
        ],
      );
    }

    return Column(
      children: [
        Expanded(
          child: _manual
              ? _manualEntry(context)
              : Stack(
                  children: [
                    MobileScanner(
                      controller: _controller,
                      onDetect: _onDetect,
                      errorBuilder: (context, error) => _cameraProblem(context),
                    ),
                    if (_busy)
                      const Positioned.fill(
                        child: ColoredBox(
                          color: Color(0x66000000),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              if (_error != null) ...[
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium.copyWith(
                    color: context.colors.error,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 48,
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _scanAgain,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.kOrange,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: Text(
                      'Try again',
                      style: AppTypography.bodyMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ] else
                Text(
                  _manual
                      ? 'Type the digits under the barcode.'
                      : 'Point the camera at the barcode on the packet.',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              TextButton(
                onPressed: () => setState(() {
                  _manual = !_manual;
                  _error = null;
                }),
                child: Text(
                  _manual ? 'Use the camera' : 'Type the barcode instead',
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _manualEntry(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _manualController,
              keyboardType: TextInputType.number,
              autofocus: true,
              style: AppTypography.bodyMedium,
              decoration: InputDecoration(
                labelText: 'Barcode',
                hintText: '3017620422003',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onSubmitted: _lookup,
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 48,
              width: double.infinity,
              child: FilledButton(
                onPressed: () => _lookup(_manualController.text),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.kOrange,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: Text(
                  'Look it up',
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cameraProblem(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.no_photography_outlined,
              size: 40,
              color: context.colors.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              'The camera is not available here. Allow camera access, or type '
              'the barcode instead.',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            OutlinedButton(
              onPressed: () => setState(() => _manual = true),
              child: const Text('Type the barcode'),
            ),
          ],
        ),
      ),
    );
  }
}
