import 'package:material_ui/material_ui.dart';

class TableBasic extends StatelessWidget {
  const TableBasic({super.key});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: DataTable(
      columns: const [
        DataColumn(label: Text('Test')),
        DataColumn(label: Text('Date')),
        DataColumn(label: Text('Price'), numeric: true),
      ],
      rows: const [
        DataRow(
          cells: [
            DataCell(Text('Blood count')),
            DataCell(Text('May 12')),
            DataCell(Text(r'$48.00')),
          ],
        ),
        DataRow(
          cells: [
            DataCell(Text('X-ray')),
            DataCell(Text('May 14')),
            DataCell(Text(r'$120.00')),
          ],
        ),
      ],
    ),
  );
}
