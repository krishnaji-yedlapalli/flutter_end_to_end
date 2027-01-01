import 'package:app_core/analytics_exception_handler/error_presenter.dart';
import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/device/config/device_configurations.dart';
import 'package:flutter/material.dart';

class ExceptionView extends StatelessWidget {
  final AppFailure failure;
  final VoidCallback? onRetry;

  const ExceptionView(this.failure, {this.onRetry, super.key});

  @override
  Widget build(BuildContext context) {
    final image = switch (failure.kind) {
      AppFailureKind.noInternet => 'asset/exception_error/no_internet.png',
      AppFailureKind.unauthorized ||
      AppFailureKind.forbidden =>
        'asset/exception_error/no_access.png',
      AppFailureKind.timeout => 'asset/exception_error/timeout.png',
      _ => 'asset/exception_error/something_went_wrong.png',
    };
    return Center(child: LayoutBuilder(builder: (context, constraints) {
      final size = DeviceConfiguration.isMobileResolution
          ? null : constraints.maxHeight / 2;
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Image.asset(image, fit: BoxFit.scaleDown, height: size, width: size),
          const SizedBox(height: 5),
          Text(ErrorPresenter.message(failure, context),
            style: Theme.of(context).textTheme.titleLarge),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: const Text('Retry')),
        ]),
      );
    }));
  }
}
