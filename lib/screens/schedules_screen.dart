import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/bus_line.dart';
import 'line_details_screen.dart';

class SchedulesScreen extends StatefulWidget {
  const SchedulesScreen({super.key});

  @override
  State<SchedulesScreen> createState() => _SchedulesScreenState();
}

class _SchedulesScreenState extends State<SchedulesScreen> {
  late List<BusLine> _lines;

  @override
  void initState() {
    super.initState();
    _lines = MockData.getBusLines();
  }

  Future<void> _onRefresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    setState(() {
      _lines = MockData.getBusLines();
    });
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: _lines.length,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
        itemBuilder: (context, index) {
          final line = _lines[index];
          return _buildLineTile(context, line);
        },
      ),
    );
  }

  Widget _buildLineTile(BuildContext context, BusLine line) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        title: Text(
          'Ligne ${line.id}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(line.route),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Départ')),
                DataColumn(label: Text('Arrivée')),
                DataColumn(label: Text('Fréquence')),
              ],
              rows: [
                DataRow(cells: [
                  const DataCell(Text('06:00')),
                  const DataCell(Text('06:30')),
                  DataCell(Text(line.frequency)),
                ]),
                DataRow(cells: [
                  const DataCell(Text('07:00')),
                  const DataCell(Text('07:30')),
                  DataCell(Text(line.frequency)),
                ]),
                DataRow(cells: [
                  const DataCell(Text('08:00')),
                  const DataCell(Text('08:30')),
                  DataCell(Text(line.frequency)),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => LineDetailsScreen(line: line),
                  ),
                );
              },
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Suivre ce bus'),
            ),
          ),
        ],
      ),
    );
  }
}


