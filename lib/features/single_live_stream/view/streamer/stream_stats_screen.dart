import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class StreamStatsScreen extends StatefulWidget {
  const StreamStatsScreen({super.key});

  @override
  State<StreamStatsScreen> createState() => _StreamStatsScreenState();
}

class _StreamStatsScreenState extends State<StreamStatsScreen> {
  final List<FlSpot> _spots = [
    FlSpot(0, 0),
    FlSpot(15, 0.2),
    FlSpot(30, 0.1),
    FlSpot(45, 0.3),
    FlSpot(60, 0.25),
    FlSpot(75, 0.4),
    FlSpot(90, 0.5),
    FlSpot(105, 0.45),
    FlSpot(120, 0.6),
  ];

  Color get _cardColor => Colors.white.withOpacity(0.06);

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Real-time performance',
          style: GoogleFonts.openSans(fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.greenAccent,
                    shape: BoxShape.circle,
                  ),
                ),
                Text(
                  'Good connection',
                  style: GoogleFonts.openSans(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(width: 4),
                    Icon(Icons.timer, size: 18, color: Colors.white70),
                    const SizedBox(width: 4),
                    Text(
                      '1m',
                      style: GoogleFonts.openSans(color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Overview card
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: _cardColor,
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Overview',
                    style: GoogleFonts.openSans(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _statItem('0', 'Total views', Icons.remove_red_eye),
                      _statItem('0', 'New followers', Icons.person_add),
                      _statItem('0', 'Diamonds', Icons.diamond),
                      _statItem('0', 'Gifters', Icons.card_giftcard),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // mini chart area
                  // Constrain chart height and ensure it never becomes too large
                  // on very tall devices. Also make bottom title widgets have
                  // fixed width so they don't overflow at the sides.
                  SizedBox(
                    width: double.infinity,
                    height: min(mq.height * 0.28, 260),
                    child: Card(
                      color: Colors.transparent,
                      elevation: 0,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: LineChart(
                          LineChartData(
                            minX: 0,
                            maxX: 120,
                            minY: 0,
                            maxY: 1,
                            gridData: FlGridData(show: false),
                            titlesData: FlTitlesData(
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 22,
                                  getTitlesWidget: (v, meta) {
                                    final intVal = v.toInt();
                                    String text = '';
                                    if (intVal == 0)
                                      text = '0s';
                                    else if (intVal == 30)
                                      text = '30s';
                                    else if (intVal == 60)
                                      text = '45s';
                                    else if (intVal == 120)
                                      text = 'Now';

                                    // Give each bottom title a fixed width so long
                                    // labels or small screen sizes don't cause
                                    // overflow at the chart edges.
                                    return SideTitleWidget(
                                      meta: meta,
                                      child: SizedBox(
                                        width: 42,
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.center,
                                          child: Text(
                                            text,
                                            style: const TextStyle(
                                              color: Colors.white60,
                                              fontSize: 10,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              topTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              rightTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                            ),
                            borderData: FlBorderData(show: false),
                            lineBarsData: [
                              LineChartBarData(
                                spots: _spots,
                                isCurved: true,
                                gradient: const LinearGradient(
                                  colors: [Colors.yellow, Colors.orange],
                                ),
                                barWidth: 3,
                                dotData: FlDotData(show: false),
                                belowBarData: BarAreaData(
                                  show: true,
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.yellow.withOpacity(0.2),
                                      Colors.orange.withOpacity(0.05),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // LIVE Journey
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'LIVE Journey',
                  style: GoogleFonts.openSans(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'View all',
                  style: GoogleFonts.openSans(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _challengeCard('Challenge progress', [
              'Go LIVE on Sunday',
              'Go LIVE for a total of 120 minutes',
              'Perfumex10 sent in your LIVE',
            ]),
            const SizedBox(height: 12),
            _stageCard(4),
          ],
        ),
      ),
    );
  }

  Widget _statItem(String value, String label, IconData icon) {
    // Use Flexible so each stat can shrink on small screens. Also ensure
    // the label text can ellipsize to avoid overflow when space is tight.
    return Flexible(
      fit: FlexFit.loose,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            value,
            style: GoogleFonts.openSans(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: Colors.white54),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: GoogleFonts.openSans(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _challengeCard(String title, List<String> items) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.openSans(
              color: Colors.white70,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          ...items.map(
            (t) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      t,
                      style: GoogleFonts.openSans(color: Colors.white70),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white12,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '0/1',
                      style: GoogleFonts.openSans(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stageCard(int stage) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Stage $stage',
            style: GoogleFonts.openSans(
              color: Colors.white70,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(
              4,
              (i) => Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Icon(
                  Icons.circle,
                  size: 12,
                  color: i < stage ? Colors.amber : Colors.white12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
