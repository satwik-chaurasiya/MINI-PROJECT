import 'package:pricespy_server/src/services/catalog_and_scraper.dart';
import 'package:pricespy_server/src/services/price_forecaster.dart';
import 'package:test/test.dart';

void main() {
  group('PriceForecasterService', () {
    test('produces 3 horizons and 45 chart points with bounded confidence', () {
      final pred = PriceForecasterService.generatePredictionPayload(
        productId: 'prod_iphone15_128',
        name: 'Apple iPhone 15 (128 GB, Black)',
        category: 'Smartphones',
        platform: 'Amazon',
        currentPrice: 65999.0,
        imageUrl: 'https://example.com/iphone.jpg',
        storeUrl: 'https://www.amazon.in/dp/B0CHX1W1XY',
      );

      expect(pred.forecasts.length, 3);
      expect(pred.forecasts[0].timeframe, '7 Days');
      expect(pred.forecasts[1].timeframe, '15 Days');
      expect(pred.forecasts[2].timeframe, '30 Days');
      expect(pred.chartData.length, 45);
      expect(pred.confidenceScore, inInclusiveRange(88, 98));
      expect(pred.verdict, anyOf('WAIT', 'BUY NOW'));
      expect(pred.chartData.take(15).every((p) => p.historical != null), isTrue);
      expect(pred.chartData.skip(15).every((p) => p.predicted != null), isTrue);
    });
  });

  group('CatalogAndScraperService', () {
    test('matches curated product and suppresses accessories', () async {
      final curated = CatalogAndScraperService.findCuratedProduct('iphone 15');
      expect(curated, isNotNull);
      expect(curated!.id, 'prod_iphone15_128');

      final quotes = await CatalogAndScraperService.fetchAllEcommerceData(
        'MacBook Air M3',
      );
      expect(quotes.length, 4);
      expect(
        quotes.map((q) => q.platform).toList(),
        containsAll(['Amazon', 'Flipkart', 'Walmart', 'eBay']),
      );

      expect(
        CatalogAndScraperService.isAccessory('iPhone 15 MagSafe Cover', 'iphone 15'),
        isTrue,
      );
      expect(
        CatalogAndScraperService.isAccessory('iPhone 15 MagSafe Cover', 'iphone cover'),
        isFalse,
      );
    });
  });
}
