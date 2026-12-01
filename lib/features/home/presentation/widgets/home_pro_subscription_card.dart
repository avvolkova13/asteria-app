import 'package:asteria_app/core/di/di.dart';
import 'package:asteria_app/core/payments/catalog/google_subscription_offers.dart';
import 'package:asteria_app/core/payments/catalog/product_catalog.dart';
import 'package:asteria_app/core/payments/gateway/store_kit_gateway.dart';
import 'package:asteria_app/core/payments/routing/payment_provider_route.dart';
import 'package:asteria_app/core/routing/app_route.dart';
import 'package:asteria_app/core/ui_kit/widgets/lotus_feedback.dart';
import 'package:asteria_app/features/monetization/presentation/monetization_provider.dart';
import 'package:asteria_app/core/ui_kit/ui_kit.dart';
import 'package:asteria_app/features/home/presentation/widgets/card_advertisement_widget.dart';
import 'package:flutter/material.dart';

class HomeProSubscriptionCard extends StatelessWidget {
  final VoidCallback onPressed;
  final double? horizontalMargin;
  final bool compactHome;
  final bool hasFreeTrial;

  const HomeProSubscriptionCard({
    super.key,
    required this.onPressed,
    this.horizontalMargin,
    this.compactHome = false,
    this.hasFreeTrial = false,
  });

  @override
  Widget build(BuildContext context) {
    if (compactHome) {
      return _CompactHomePromo(
        key: const ValueKey('home-pro-subscription-card'),
        horizontalMargin: horizontalMargin ?? 16,
        hasFreeTrial: hasFreeTrial,
        onPressed: onPressed,
      );
    }
    return CardAdvertisementWidget(
      key: const ValueKey('home-pro-subscription-card'),
      variant: CardAdvertisementVariant.balanceSubscriptionBanner,
      title: context.l10n.homeProSubscriptionTitle,
      description: context.l10n.homeProSubscriptionDescription,
      buttonText: context.l10n.subscriptionConnect,
      onPressed: onPressed,
      horizontalMargin: horizontalMargin,
    );
  }
}

class TodaySubscriptionOffer extends StatefulWidget {
  const TodaySubscriptionOffer({super.key});

  @override
  State<TodaySubscriptionOffer> createState() => _TodaySubscriptionOfferState();
}

class _TodaySubscriptionOfferState extends State<TodaySubscriptionOffer> {
  late final _availableTrial = _hasFreeTrial();

  Future<bool> _hasFreeTrial() async {
    if (!di.isRegistered<PaymentProviderRouter>() ||
        !di.isRegistered<StoreBillingGateway>()) {
      return false;
    }
    try {
      final route = await di.get<PaymentProviderRouter>().current();
      if (route != PaymentProviderRoute.googlePlay) return false;
      final plans = await di.get<StoreBillingGateway>().loadProducts(
        ProductCatalog.subscriptionIds,
      );
      return plans.any(
        (plan) =>
            googleSubscriptionTerms(plan.rawDetails)?.hasFreeTrial ?? false,
      );
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (MonetizationProvider.maybeOf(context)?.effectivePro ?? false) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: FutureBuilder<bool>(
        future: _availableTrial,
        builder: (context, trial) => HomeProSubscriptionCard(
          compactHome: true,
          hasFreeTrial: trial.data == true,
          onPressed: () => SubscriptionRoute.push(
            context,
            params: SubscriptionRouteParams(originSurface: 'today_pro_offer'),
          ),
        ),
      ),
    );
  }
}

class _CompactHomePromo extends StatelessWidget {
  const _CompactHomePromo({
    super.key,
    required this.horizontalMargin,
    required this.onPressed,
    required this.hasFreeTrial,
  });

  final double horizontalMargin;
  final VoidCallback onPressed;
  final bool hasFreeTrial;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final description = Text(
      strings.todayProOfferDescription,
      style: const TextStyle(
        fontFamily: 'Onest',
        fontSize: 15,
        height: 1.18,
        color: Color(0xFFF9F1F9),
      ),
    );
    const borderRadius = BorderRadius.all(Radius.circular(18));
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalMargin),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF442C4F), Color(0xFF291831), Color(0xFF593451)],
              stops: [0, .53, 1],
            ),
            image: DecorationImage(
              image: AssetImage('assets/images/auth/auth_silk.webp'),
              fit: BoxFit.cover,
              alignment: Alignment(-.1, -.17),
              opacity: .42,
            ),
          ),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              border: Border.all(color: const Color(0xFFB583AA), width: .9),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final scale = MediaQuery.textScalerOf(context);
                  final sideBySide = constraints.maxWidth >= scale.scale(264);
                  final artWidth = (constraints.maxWidth * .31).clamp(
                    64.0,
                    103.0,
                  );
                  final heading = Semantics(
                    header: true,
                    child: Text(
                      strings.homeProSubscriptionTitle,
                      style: const TextStyle(
                        fontFamily: 'Lora',
                        fontSize: 23,
                        height: 1.07,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFFFF7FE),
                      ),
                    ),
                  );
                  final art = Image.asset(
                    'assets/images/home/today_subscription_orb.webp',
                    width: artWidth,
                    height: artWidth * 1.12,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                  );
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!sideBySide) ...[heading, const SizedBox(height: 8)],
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: sideBySide
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      heading,
                                      const SizedBox(height: 8),
                                      description,
                                    ],
                                  )
                                : description,
                          ),
                          const SizedBox(width: 8),
                          art,
                        ],
                      ),
                      const SizedBox(height: 13),
                      LotusFeedback(
                        onActivate: onPressed,
                        builder: (activate) => TextButton(
                          onPressed: activate,
                          style:
                              TextButton.styleFrom(
                                minimumSize: const Size.fromHeight(44),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                backgroundColor: Colors.transparent,
                                foregroundColor: const Color(0xFF241329),
                                shape: const StadiumBorder(
                                  side: BorderSide(
                                    color: Color(0xFFFFD79A),
                                    width: .7,
                                  ),
                                ),
                                textStyle: const TextStyle(
                                  fontFamily: 'Onest',
                                  fontSize: 16,
                                  height: 1.15,
                                  fontWeight: FontWeight.w500,
                                ),
                              ).copyWith(
                                backgroundBuilder: (context, states, child) =>
                                    DecoratedBox(
                                      decoration: const ShapeDecoration(
                                        shape: StadiumBorder(),
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Color(0xFFFFD092),
                                            Color(0xFFE6A355),
                                          ],
                                        ),
                                      ),
                                      child: child,
                                    ),
                              ),
                          child: Text(
                            hasFreeTrial
                                ? strings.homeProSubscriptionCta
                                : strings.subscriptionConnect,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
