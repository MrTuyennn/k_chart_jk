# Changelog

## 2.0.0

- **Breaking:** `import 'package:k_chart_jk/wikex.dart'` đổi thành `import 'package:k_chart_jk/k_chart_jk.dart'`.
- **Breaking:** `KChartColors` / `KChartStyle` được tái cấu trúc:

  | Trước                                                 | Sau                                                |
  | ----------------------------------------------------- | -------------------------------------------------- |
  | `upColor`, `dnColor`, `kLineColor`, `kLineFillColors` | `candleStyle`                                      |
  | `volUpColor`, `volDnColor`, `ma5Color`, `ma10Color`   | `volumeStyle`                                      |
  | `nowPriceUpColor`, `nowPriceDnColor`                  | `livePriceStyle.upColor`, `livePriceStyle.dnColor` |
  | Text style trong `KChartStyle`                        | `candleStyle.textStyle`, `volumeStyle.textStyle`   |
  | `volColor`                                            | Đã xoá                                             |

- **Breaking:** `KChartStyle.gridColumns` không còn tác dụng.
- Đổi mặc định: `xFrontPadding` `100` → `40`; `timeFormat` tự động theo khung thời gian và mức zoom; màu tăng/giảm đổi nhẹ.
- Thêm indicator Ichimoku, BRAR, BIAS, PSY, ATR.
- Thêm kiểu thân nến (`CandleBodyStyle`), badge bid/ask (`bidPrice`, `askPrice`).
- Thêm trạng thái loading và rỗng (`loading`, `loadingWidget`, `emptyPlaceholder`).
- Cho phép kéo chừa khoảng trống bên phải nến cuối (`xOverscrollPadding`).
- Thêm màu và `textStyle` riêng cho từng indicator, `KChartColors.copyWith()`.
- Viết lại trục thời gian và trục giá; nến không còn đè lên trục giá.
- Sửa crash khi `datas` null hoặc rỗng.
- Giảm giật lag khi giá realtime cập nhật liên tục.
- Nâng lên Flutter 3.50.4; example Android dùng Gradle 9.5.0, AGP 9.3.1, Kotlin 2.4.20.
- Example tự dùng dữ liệu giả lập khi không kết nối được server.
- Giấy phép đổi từ MIT sang giấy phép độc quyền.

## 1.0.3

- Thêm indicator StochRSI, AVL, MTM và đường tham chiếu ngang cho secondary indicator.
- Sửa công thức AVL và StochRSI khi giá đi ngang.

## 1.0.2

- Thêm indicator SuperTrend, TRIX.

## 1.0.1

- Lưu và khôi phục trạng thái zoom (`KChartScaleState`, `onChartScaleChanged`).
- Sửa `onLoadMore` không được gọi khi data chưa lấp đầy chart.

## 1.0.0

- Đổi layout: chart chính → volume → thanh thời gian → secondary indicator.
- Volume hiển thị thêm giá trị nhỏ nhất.
- Sửa zoom trục giá, vị trí cuộn khi data thay đổi, repaint thừa và một số crash.

## 0.0.1

- Phát hành đầu tiên: nến và line chart, pan/zoom, MA, EMA, BOLL, SAR, ZigZag, MACD, KDJ, RSI, WR, CCI, volume, depth chart.
