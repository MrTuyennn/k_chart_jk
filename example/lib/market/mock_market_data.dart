import 'dart:math';

import 'package:decimal/decimal.dart';

import 'market_kline.dart';

/// Nguồn dữ liệu giả lập (random-walk OHLCV) — dùng làm fallback khi REST
/// history thật (`fetchMarketHistory`) không kết nối được (mất mạng, server
/// sập, DNS lỗi...), để demo app vẫn hiển thị chart "sống" thay vì màn lỗi
/// đứng im. Xem `ChartBloc._loadHistory` (catch) và `_subscribeMockRealtime`.
class MockMarketData {
  MockMarketData({Random? random}) : _random = random ?? Random();

  final Random _random;

  // Snapshot mock lấy từ dữ liệu người dùng cung cấp: [time, open, high, low,
  // close, volume]. Timestamp trong dữ liệu là openTime/id của nến.
  static const _sampleBars = <List<num>>[
    [1791796620000, 146180, 146180, 146180, 146180, 1],
    [1791796920000, 146050, 146050, 146050, 146050, 6],
    [1791796980000, 146050, 146140, 146050, 146140, 29],
    [1791797160000, 146150, 146180, 146150, 146170, 33],
    [1791797340000, 146170, 146170, 146170, 146170, 1],
    [1791797400000, 146140, 146140, 146140, 146140, 4],
    [1791797460000, 146140, 146140, 146050, 146050, 20],
    [1791797520000, 146050, 146050, 145940, 145940, 17],
    [1791797580000, 145940, 145940, 145940, 145940, 11],
    [1791797640000, 145940, 145940, 145940, 145940, 9],
    [1791797700000, 145940, 145940, 145940, 145940, 4],
    [1791797760000, 145940, 145940, 145940, 145940, 1],
    [1791797820000, 145820, 145820, 145760, 145760, 37],
    [1791797880000, 145760, 145780, 145700, 145700, 54],
    [1791797940000, 145700, 145780, 145700, 145780, 33],
    [1791798000000, 145780, 145780, 145720, 145720, 22],
    [1791798060000, 145720, 145770, 145720, 145740, 29],
    [1791798120000, 145740, 145740, 145700, 145700, 44],
    [1791798180000, 145700, 145730, 145670, 145730, 62],
    [1791798240000, 145730, 145730, 145730, 145730, 11],
    [1791798300000, 145730, 145810, 145730, 145780, 57],
    [1791798360000, 145780, 145790, 145780, 145790, 9],
    [1791798480000, 145790, 145790, 145730, 145730, 36],
    [1791798540000, 145730, 145730, 145680, 145680, 14],
    [1791798600000, 145680, 145680, 145640, 145660, 94],
    [1791798660000, 145660, 145670, 145660, 145670, 51],
    [1791798720000, 145670, 145680, 145670, 145680, 15],
    [1791798780000, 145680, 145700, 145680, 145690, 43],
    [1791798840000, 145690, 145790, 145690, 145790, 42],
    [1791798960000, 145790, 145790, 145630, 145660, 84],
    [1791799020000, 145660, 145660, 145640, 145640, 18],
    [1791799080000, 145640, 145660, 145590, 145590, 31],
    [1791799140000, 145590, 145590, 145590, 145590, 1],
    [1791859740000, 146160, 146400, 146160, 146400, 189],
    [1791859800000, 146400, 146510, 146260, 146340, 267],
    [1791859860000, 146470, 146560, 146300, 146430, 285],
    [1791859920000, 146560, 146630, 146380, 146630, 501],
    [1791859980000, 146630, 146670, 146470, 146670, 112],
    [1791860280000, 146720, 146760, 146560, 146570, 119],
    [1791860340000, 146720, 146820, 146560, 146820, 397],
    [1791860460000, 146600, 146600, 146440, 146440, 89],
  ];

  /// Sinh [count] nến lịch sử liên tục, đóng tại [toMs] (caller làm tròn về
  /// mốc [intervalMs]), random-walk quanh [startPrice].
  List<MarketKline> generateHistory({
    required String symbol,
    required String period,
    required int intervalMs,
    required int toMs,
    required int count,
    double startPrice = 50000,
  }) {
    final sample = _sampleBars
        .where((bar) => bar[0].toInt() <= toMs)
        .toList(growable: false);
    if (sample.isNotEmpty) {
      final selected = sample.length > count
          ? sample.sublist(sample.length - count)
          : sample;
      return [
        for (final row in selected)
          MarketKline(
            symbol: symbol,
            period: period,
            barCloseTime: DateTime.fromMillisecondsSinceEpoch(
              row[0].toInt(),
              isUtc: true,
            ),
            open: _decimal(row[1].toDouble()),
            high: _decimal(row[2].toDouble()),
            low: _decimal(row[3].toDouble()),
            close: _decimal(row[4].toDouble()),
            volume: _decimal(row[5].toDouble()),
            turnover: _decimal(row[4].toDouble() * row[5].toDouble()),
          ),
      ];
    }

    var price = startPrice;
    var closeTimeMs = toMs - (count - 1) * intervalMs;
    final bars = <MarketKline>[];
    for (var i = 0; i < count; i++) {
      final bar = _randomBar(
        symbol: symbol,
        period: period,
        openPrice: price,
        barCloseTimeMs: closeTimeMs,
        volatility: 0.004,
      );
      bars.add(bar);
      price = bar.close.toDouble();
      closeTimeMs += intervalMs;
    }
    return bars;
  }

  /// Sinh 1 tick tiếp theo nối từ [previousClose] — `barCloseTime` lấy wall
  /// clock HIỆN TẠI để `mergeKlineBar` tự merge đúng vào nến đang chạy hoặc
  /// mở nến mới (cùng cơ chế `_isSameCandle` dùng cho frame WS thật — xem
  /// `kline_merge.dart`).
  MarketKline nextTick({
    required String symbol,
    required String period,
    required double previousClose,
  }) => _randomBar(
    symbol: symbol,
    period: period,
    openPrice: previousClose,
    barCloseTimeMs: DateTime.now().toUtc().millisecondsSinceEpoch,
    volatility: 0.0015,
  );

  MarketKline _randomBar({
    required String symbol,
    required String period,
    required double openPrice,
    required int barCloseTimeMs,
    required double volatility,
  }) {
    final changePct = (_random.nextDouble() - 0.5) * volatility;
    final close = max(openPrice * (1 + changePct), 0.01);
    final high =
        max(openPrice, close) * (1 + _random.nextDouble() * volatility / 2);
    final low =
        min(openPrice, close) * (1 - _random.nextDouble() * volatility / 2);
    final volume = _random.nextDouble() * 5 + 0.05;
    return MarketKline(
      symbol: symbol,
      period: period,
      open: _decimal(openPrice),
      high: _decimal(high),
      low: _decimal(low),
      close: _decimal(close),
      volume: _decimal(volume),
      turnover: _decimal(volume * close),
      barCloseTime: DateTime.fromMillisecondsSinceEpoch(
        barCloseTimeMs,
        isUtc: true,
      ),
    );
  }

  Decimal _decimal(double value) => Decimal.parse(value.toStringAsFixed(8));
}
