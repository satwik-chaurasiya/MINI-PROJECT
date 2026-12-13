// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pricespy/theme/pricespy_theme.dart';
import 'package:pricespy/widgets/common_widgets.dart';
import 'package:pricespy/widgets/price_forecast_chart.dart';
import 'package:pricespy_client/pricespy_client.dart';

void main() {
  testWidgets('PriceSpy Pro chart & badge widgets render cleanly', (
    tester,
  ) async {
    final points = [
      ChartPoint(date: 'Dec 01', historical: 66500),
      ChartPoint(date: 'Dec 02', historical: 65999),
      ChartPoint(
        date: 'Dec 03',
        predicted: 64500,
        lower: 62000,
        upper: 66200,
      ),
      ChartPoint(
        date: 'Dec 04',
        predicted: 63900,
        lower: 61500,
        upper: 65900,
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: PriceSpyTheme.buildTheme(AppVisualTheme.dark),
        home: Scaffold(
          body: ProCard(
            colors: PriceSpyColors.dark,
            child: Column(
              children: [
                const PlatformBadge(
                  platform: 'Amazon',
                  colors: PriceSpyColors.dark,
                ),
                const SizedBox(height: 12),
                PriceForecastChart(
                  data: points,
                  colors: PriceSpyColors.dark,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Amazon'), findsOneWidget);
    expect(find.text('Historical Price'), findsOneWidget);
    expect(find.text('30-Day Forecast'), findsOneWidget);
    expect(find.text(formatInr(65999)), findsNothing);
  });
}
