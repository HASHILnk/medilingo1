import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class ResultsScreen extends StatelessWidget {
  final Map<String, dynamic> data;
  const ResultsScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final String overallSummary = data['overallSummary'] ?? 'No summary available.';
    final List<dynamic> testSummaries = data['testSummaries'] ?? [];
    final List<dynamic> recommendations = data['recommendations'] ?? [];
    final List<dynamic> doctorQuestions = data['doctorQuestions'] ?? [];
    final List<dynamic> chartData = data['chartData'] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Report Analysis'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSectionTitle('Overall Summary'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(overallSummary, style: const TextStyle(fontSize: 16)),
            ),
          ),
          const SizedBox(height: 24),

          _buildSectionTitle('Recommendations'),
          ...recommendations.map((item) => _buildListItem(item)).toList(),
          const SizedBox(height: 24),

          _buildSectionTitle('Questions for Your Doctor'),
          ...doctorQuestions.map((item) => _buildListItem(item)).toList(),
          const SizedBox(height: 24),

          _buildSectionTitle('Test Details'),
          ...testSummaries.map((item) => _buildListItem(item)).toList(),
          const SizedBox(height: 24),

          if (chartData.isNotEmpty) ...[
            _buildSectionTitle('Test Charts'),
            ...chartData.map((item) => _buildChartCard(item)).toList(),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildListItem(String text) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8.0),
      child: ListTile(
        leading: const Icon(Icons.check_circle_outline, color: Colors.green),
        title: Text(text),
      ),
    );
  }

  Widget _buildChartCard(Map<String, dynamic> chartItem) {
    final String testName = chartItem['testName'] ?? 'Unknown Test';
    final double userValue = (chartItem['userValue'] ?? 0).toDouble();
    final double normalLow = (chartItem['normalLow'] ?? 0).toDouble();
    final double normalHigh = (chartItem['normalHigh'] ?? 0).toDouble();

    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(testName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  barGroups: [
                    BarChartGroupData(x: 0, barRods: [
                      BarChartRodData(toY: userValue, color: Colors.blue),
                    ]),
                    BarChartGroupData(x: 1, barRods: [
                      BarChartRodData(toY: normalLow, color: Colors.green),
                    ]),
                    BarChartGroupData(x: 2, barRods: [
                      BarChartRodData(toY: normalHigh, color: Colors.red),
                    ]),
                  ],
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          switch (value.toInt()) {
                            case 0:
                              return const Text('User');
                            case 1:
                              return const Text('Low');
                            case 2:
                              return const Text('High');
                          }
                          return const Text('');
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
