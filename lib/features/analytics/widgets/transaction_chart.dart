import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class TransactionBreakdownCard extends StatefulWidget {
  final double sent;
  final double received;

  const TransactionBreakdownCard({
    super.key,
    required this.sent,
    required this.received,
  });

  @override
  State<TransactionBreakdownCard> createState() =>
      _TransactionBreakdownCardState();
}

class _TransactionBreakdownCardState extends State<TransactionBreakdownCard> {
  int? touchedIndex;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Transaction Breakdown',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            'Ratio of outgoing vs incoming funds',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 20),

          /// PIE CHART
          SizedBox(
            height: 180,
            child: PieChart(
              PieChartData(
                centerSpaceRadius: 60,
                sectionsSpace: 4,

                /// TOUCH HANDLING
                pieTouchData: PieTouchData(
                  touchCallback: (event, response) {
                    setState(() {
                      if (!event.isInterestedForInteractions ||
                          response?.touchedSection == null) {
                        touchedIndex = null;
                        return;
                      }
                      touchedIndex =
                          response!.touchedSection!.touchedSectionIndex;
                    });
                  },
                ),

                sections: _buildSections(),
              ),
            ),
          ),

          const SizedBox(height: 16),

          /// LEGEND
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              _Legend(color: Colors.redAccent, text: 'Money Sent'),
              SizedBox(width: 16),
              _Legend(color: Colors.blueAccent, text: 'Money Received'),
            ],
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildSections() {
    return [
      _section(index: 0, value: widget.sent, color: Colors.redAccent),
      _section(index: 1, value: widget.received, color: Colors.blueAccent),
    ];
  }

  PieChartSectionData _section({
    required int index,
    required double value,
    required Color color,
  }) {
    final isTouched = touchedIndex == index;

    return PieChartSectionData(
      value: value,
      color: color,
      radius: isTouched ? 30 : 22, // 👈 ONLY EXPANSION
      title: '', // 👈 NO TEXT EVER
      showTitle: false,
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String text;

  const _Legend({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 10, height: 10, color: color),
        const SizedBox(width: 6),
        Text(text),
      ],
    );
  }
}
