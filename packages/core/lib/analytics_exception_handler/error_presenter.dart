import 'package:app_core/core/data/network/app_failure.dart';
import 'package:app_core/core/mixins/notifiers.dart';
import 'package:app_core/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';

class ErrorPresenter {
  static String message(AppFailure failure, BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return switch (failure.kind) {
      AppFailureKind.noInternet => l10n.errorNoInternet,
      AppFailureKind.timeout => l10n.errorTimeout,
      AppFailureKind.unauthorized => l10n.errorUnauthorized,
      AppFailureKind.forbidden => l10n.errorForbidden,
      AppFailureKind.notFound => l10n.errorNotFound,
      AppFailureKind.validationError => l10n.errorValidation,
      AppFailureKind.conflict => l10n.errorConflict,
      AppFailureKind.rateLimited => l10n.errorRateLimited,
      AppFailureKind.serverError || AppFailureKind.serviceUnavailable => l10n.errorServer,
      AppFailureKind.cancelled => l10n.errorCancelled,
      AppFailureKind.staleState => l10n.errorStaleState,
      AppFailureKind.unknown => l10n.errorUnknown,
    };
  }

  static void presentToast(AppFailure failure, BuildContext context) {
    if (!failure.isCancellation) Notifiers.toastNotifier(message(failure, context));
  }
}
