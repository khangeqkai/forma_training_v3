import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/home/domain/entities/max_pull_chart_data_entity.dart';
import 'package:forma_training/features/home/presentation/widgets/max_pull_line_chart.dart';

MaxPullChartPointEntity _point(int day, double left, double right) =>
    MaxPullChartPointEntity(
      date: DateTime(2026, 12, day),
      deviceId: 'd1',
      deviceName: 'Tindeq',
      maxPullLeft: left,
      maxPullRight: right,
      deviceColor: Colors.blue,
    );

void main() {
  testWidgets('a hand that was not tested has no point that day',
      (tester) async {
    final points = [_point(1, 30, 0), _point(2, 32, 28), _point(3, 0, 29)];
    final data = MaxPullChartDataEntity(
      dataPoints: points,
      deviceGroups: [
        MaxPullDeviceGroupEntity(
            deviceId: 'd1',
            deviceName: 'Tindeq',
            deviceColor: Colors.blue,
            points: points),
      ],
      startDate: DateTime(2026, 12, 1),
      endDate: DateTime(2026, 12, 3),
    );
    await tester.pumpWidget(MaterialApp(
      home: SizedBox(
        width: 400,
        height: 400,
        child: MaxPullLineChart(
            chartData: data,
            isMetric: true,
            valueMode: MaxPullChartValueMode.weight),
      ),
    ));

    final chart = tester.widget<LineChart>(find.byType(LineChart));
    final bars = chart.data.lineBarsData;
    expect(bars.length, 2);
    expect(bars[0].spots.map((s) => s.x), [0, 1]);
    expect(bars[1].spots.map((s) => s.x), [1, 2]);
    expect(bars.expand((b) => b.spots).every((s) => s.y > 0), isTrue);
  });
}
