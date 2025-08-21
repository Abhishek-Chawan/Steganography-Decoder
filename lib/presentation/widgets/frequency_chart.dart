// lib/presentation/widgets/frequency_chart.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class FrequencyChart extends StatelessWidget {
  final List<double> spectrum;

  const FrequencyChart({super.key, required this.spectrum});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(show: false),
          barGroups: spectrum.asMap().entries.map((entry) {
            final i = entry.key;
            final value = entry.value;
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: value,
                  color: Colors.blue,
                  width: 2,
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
