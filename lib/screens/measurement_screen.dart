import 'package:flutter/material.dart';
import '../repositories/measurement_repository.dart';
import '../models/measurement.dart';
import '../models/less_area.dart';
import '../services/excel_export_service_syncfusion.dart';
import '../services/file_share_service.dart';
import '../services/pdf_export_service.dart';

class LessArea {
  final TextEditingController lengthController;
  final TextEditingController widthController;

  LessArea()
      : lengthController = TextEditingController(),
        widthController = TextEditingController();

  double get sqft {
    final length =
        double.tryParse(lengthController.text) ?? 0;

    final width =
        double.tryParse(widthController.text) ?? 0;

    return (length * width) / 144;
  }

  void dispose() {
    lengthController.dispose();
    widthController.dispose();
  }
}

class MeasurementRow {
  final TextEditingController grossLengthController;
  final TextEditingController grossWidthController;

  final List<LessArea> lessAreas;

  MeasurementRow()
      : grossLengthController =
            TextEditingController(),
        grossWidthController =
            TextEditingController(),
        lessAreas = [];

  double get grossSqFt {
    final length =
        double.tryParse(
              grossLengthController.text,
            ) ??
            0;

    final width =
        double.tryParse(
              grossWidthController.text,
            ) ??
            0;

    return (length * width) / 144;
  }

  double get totalLessSqFt {
    return lessAreas.fold(
      0,
      (sum, area) => sum + area.sqft,
    );
  }

  double get finalSqFt {
    return grossSqFt - totalLessSqFt;
  }

  void dispose() {
    grossLengthController.dispose();
    grossWidthController.dispose();

    for (final area in lessAreas) {
      area.dispose();
    }
  }
}

class MeasurementScreen
    extends StatefulWidget {
  final int challanId;

  const MeasurementScreen({
    super.key,
    required this.challanId,
  });

  @override
  State<MeasurementScreen>
      createState() =>
          _MeasurementScreenState();
}

class _MeasurementScreenState
    extends State<MeasurementScreen> {
  final MeasurementRepository repository =
    MeasurementRepository();
  final List<MeasurementRow> rows = [
    MeasurementRow(),
  ];

  @override
  void initState() {
    super.initState();
    loadMeasurements();
  }
  void refresh() {
    setState(() {});
  }

  void addRow([
  int count = 1,
]) {
  setState(() {
    for (
      int i = 0;
      i < count;
      i++
    ) {
      rows.add(
        MeasurementRow(),
      );
    }
  });
}

Future<void> showAddRowsBottomSheet() async {
  final controller =
      TextEditingController();

  await showModalBottomSheet(
    context: context,
    shape:
        const RoundedRectangleBorder(
      borderRadius:
          BorderRadius.vertical(
        top: Radius.circular(20),
      ),
    ),
    builder: (context) {
      return Padding(
        padding:
            const EdgeInsets.all(20),
        child: Column(
          mainAxisSize:
              MainAxisSize.min,
          children: [

            const Text(
              'Add Measurement Rows',
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [

                FilledButton(
                  onPressed: () {
                    Navigator.pop(
                        context);
                    addRow(5);
                  },
                  child: const Text(
                    '5 Rows',
                  ),
                ),

                FilledButton(
                  onPressed: () {
                    Navigator.pop(
                        context);
                    addRow(10);
                  },
                  child: const Text(
                    '10 Rows',
                  ),
                ),

                FilledButton(
                  onPressed: () {
                    Navigator.pop(
                        context);
                    addRow(20);
                  },
                  child: const Text(
                    '20 Rows',
                  ),
                ),
              ],
            ),

            const SizedBox(
              height: 20,
            ),

            TextField(
              controller:
                  controller,
              keyboardType:
                  TextInputType.number,
              decoration:
                  const InputDecoration(
                labelText:
                    'Custom Rows',
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            Row(
              children: [

                Expanded(
                  child:
                      OutlinedButton(
                    onPressed: () {
                      Navigator.pop(
                          context);
                    },
                    child:
                        const Text(
                      'Cancel',
                    ),
                  ),
                ),

                const SizedBox(
                  width: 10,
                ),

                Expanded(
                  child:
                      FilledButton(
                    onPressed: () {

                      final count =
                          int.tryParse(
                                controller
                                    .text,
                              ) ??
                              1;

                      Navigator.pop(
                          context);

                      addRow(count);
                    },
                    child:
                        const Text(
                      'Add',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

  void deleteRow(int index) {
    if (rows.length == 1) {
      return;
    }

    rows[index].dispose();

    setState(() {
      rows.removeAt(index);
    });
  }

void duplicateRow(
  int index,
) {
  final source = rows[index];

  final newRow = MeasurementRow();

  newRow.grossLengthController.text =
      source.grossLengthController.text;

  newRow.grossWidthController.text =
      source.grossWidthController.text;

  for (final less in source.lessAreas) {
    final area = LessArea();

    area.lengthController.text =
        less.lengthController.text;

    area.widthController.text =
        less.widthController.text;

    newRow.lessAreas.add(area);
  }

  setState(() {
    rows.insert(
      index + 1,
      newRow,
    );
  });
}

  void addLessArea(
    MeasurementRow row,
  ) {
    setState(() {
      row.lessAreas.add(
        LessArea(),
      );
    });
  }

  void deleteLessArea(
    MeasurementRow row,
    int lessIndex,
  ) {
    row.lessAreas[lessIndex].dispose();

    setState(() {
      row.lessAreas.removeAt(
        lessIndex,
      );
    });
  }

  double get totalGross {
    return rows.fold(
      0,
      (sum, row) =>
          sum + row.grossSqFt,
    );
  }

  double get totalLess {
    return rows.fold(
      0,
      (sum, row) =>
          sum + row.totalLessSqFt,
    );
  }

  double get grandTotal {
    return rows.fold(
      0,
      (sum, row) =>
          sum + row.finalSqFt,
    );
  }

Future<void> saveMeasurements() async {
  final repository = MeasurementRepository();

  List<MeasurementModel> measurements = [];
  Map<int, List<LessAreaModel>> lessMap = {};

  int tempId = 1;

  for (final row in rows) {
    final measurement = MeasurementModel(
      challanId: widget.challanId,
      grossLength:
          double.tryParse(
                row.grossLengthController.text,
              ) ??
              0,
      grossWidth:
          double.tryParse(
                row.grossWidthController.text,
              ) ??
              0,
    );

    measurements.add(measurement);

    lessMap[tempId] =
        row.lessAreas.map((e) {
      return LessAreaModel(
        measurementId: tempId,
        length:
            double.tryParse(
                  e.lengthController.text,
                ) ??
                0,
        width:
            double.tryParse(
                  e.widthController.text,
                ) ??
                0,
      );
    }).toList();

    tempId++;
  }

  await repository.saveMeasurementSet(
    widget.challanId,
    measurements,
    lessMap,
  );

  if (mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Measurements Saved'),
      ),
    );
  }
}

  Widget buildNumberField(
    TextEditingController controller,
  ) {
    return TextField(
      controller: controller,
      keyboardType:
          const TextInputType.numberWithOptions(
        decimal: true,
      ),
      onChanged: (_) => refresh(),
      decoration:
          InputDecoration(
  border: const OutlineInputBorder(),
  isDense: true,
  contentPadding:
      const EdgeInsets.symmetric(
    horizontal: 8,
    vertical: 8,
  ),
),
    );
  }

  Widget buildLessAreaCard(
    MeasurementRow row,
    int lessIndex,
  ) {
    final lessArea =
        row.lessAreas[lessIndex];

    return Card(
      color: Colors.grey.shade100,
      margin:
          const EdgeInsets.only(
        bottom: 8,
      ),
      child: Padding(
        padding:
            const EdgeInsets.all(6),
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  'Less Area ${lessIndex + 1}',
                  style:
                      const TextStyle(
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () {
                    deleteLessArea(
                      row,
                      lessIndex,
                    );
                  },
                  icon: const Icon(
                    Icons.close,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      const Text(
                        'L (in)',
                      ),
                      buildNumberField(
                        lessArea
                            .lengthController,
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  width: 8,
                ),
                Expanded(
                  child: Column(
                    children: [
                      const Text(
                        'W (in)',
                      ),
                      buildNumberField(
                        lessArea
                            .widthController,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(
              height: 8,
            ),
            Align(
              alignment:
                  Alignment.centerRight,
              child: Text(
                'SqFt : ${lessArea.sqft.toStringAsFixed(2)}',
                style:
                    const TextStyle(
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildMeasurementCard(
    MeasurementRow row,
    int index,
  ) {
return Card(
  elevation: 4,
  margin: const EdgeInsets.only(
    bottom: 16,
  ),
  shape: RoundedRectangleBorder(
    borderRadius:
        BorderRadius.circular(16),
  ),
      child: Padding(
        padding:
            const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Container(
  padding:
      const EdgeInsets.symmetric(
    horizontal: 12,
    vertical: 6,
  ),
  decoration:
      BoxDecoration(
    color:
        const Color(0xFF1A3C5E),
    borderRadius:
        BorderRadius.circular(
      12,
    ),
  ),
  child: Row(
  children: [

    Text(
      'Measurement ${index + 1}',
      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    ),

    const Spacer(),

    IconButton(
      iconSize: 20,
      constraints: const BoxConstraints(),
      padding: const EdgeInsets.all(6),
      tooltip: 'Duplicate',
      onPressed: () {
        duplicateRow(index);
        ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Measurement duplicated'),
          duration: Duration(seconds: 1),
        ),
      );
      },
      icon: const Icon(
        Icons.copy_all,
        color: Colors.white,
      ),
    ),

    IconButton(
      iconSize: 20,
      constraints: const BoxConstraints(),
      padding: const EdgeInsets.all(6),
      tooltip: 'Delete',
      onPressed: () {
        deleteRow(index);
      },
      icon: const Icon(
        Icons.delete,
        color: Colors.white,
      ),
    ),
  ],
),
),

            const SizedBox(
              height: 12,
            ),

            const SizedBox(
              height: 8,
            ),

            Row(
  crossAxisAlignment:
      CrossAxisAlignment.start,
  children: [
    Expanded(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Text('L (in)'),
          const SizedBox(height: 4),
          buildNumberField(
            row.grossLengthController,
          ),
        ],
      ),
    ),

    const SizedBox(width: 12),

    Expanded(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Text('W (in)'),
          const SizedBox(height: 4),
          buildNumberField(
            row.grossWidthController,
          ),
        ],
      ),
    ),
  ],
),

            const SizedBox(
              height: 12,
            ),

            Container(
  padding: const EdgeInsets.symmetric(
    horizontal: 10,
    vertical: 6,
  ),
  decoration: BoxDecoration(
    color: const Color(0xFFE8F5E9),
    borderRadius: BorderRadius.circular(8),
  ),
  child: Text(
    'Gross SqFt : ${row.grossSqFt.toStringAsFixed(2)}',
    style: const TextStyle(
      fontWeight: FontWeight.bold,
      fontSize: 14,
    ),
  ),
),

            const Divider(
              height: 24,
            ),

            Row(
              children: [
                const Text(
                  'Less Areas',
                  style: TextStyle(
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: () {
                    addLessArea(
                      row,
                    );
                  },
                  icon:
                      const Icon(Icons.add),
                  label: const Text(
                    'Add Less',
                  ),
                ),
              ],
            ),

            const SizedBox(
              height: 8,
            ),

            ...List.generate(
              row.lessAreas.length,
              (lessIndex) =>
                  buildLessAreaCard(
                row,
                lessIndex,
              ),
            ),

            const Divider(
  color: Colors.white30,
),

            Row(
              children: [
                const Text(
                  'Total Less SqFt',
                ),
                const Spacer(),
                Text(
                  row.totalLessSqFt
                      .toStringAsFixed(
                    2,
                  ),
                ),
              ],
            ),

            const SizedBox(
              height: 8,
            ),

            Row(
              children: [
                const Text(
                  'Final SqFt',
                  style: TextStyle(
                    fontWeight:
                        FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const Spacer(),
                Text(
                  row.finalSqFt
                      .toStringAsFixed(
                    2,
                  ),
                  style:
                      const TextStyle(
                    fontWeight:
                        FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    for (final row in rows) {
      row.dispose();
    }

    super.dispose();
  }


Future<void> loadMeasurements() async {
  final result =
      await repository.loadMeasurementSet(
    widget.challanId,
  );

  if (result.isEmpty) {
    return;
  }

  for (final row in rows) {
    row.dispose();
  }

  rows.clear();

  for (final item in result) {
    final measurement =
        item['measurement']
            as Map<String, dynamic>;

    final lessAreas =
        item['less_areas']
            as List<dynamic>;

    final row =
        MeasurementRow();

    row.grossLengthController.text =
        measurement['gross_length']
            .toString();

    row.grossWidthController.text =
        measurement['gross_width']
            .toString();

    for (final less
        in lessAreas) {
      final area =
          LessArea();

      area.lengthController.text =
          less['length']
              .toString();

      area.widthController.text =
          less['width']
              .toString();

      row.lessAreas.add(area);
    }

    rows.add(row);
  }

  if (mounted) {
    setState(() {});
  }
}
  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      appBar: AppBar(
  title: const Text(
    'Measurements',
  ),
  actions: [
    IconButton(
  tooltip: 'Add Row',
  icon: const Icon(
    Icons.add_circle_outline,
  ),
  onPressed:
    showAddRowsBottomSheet,
),

    IconButton(
      tooltip: 'Save',
      icon: const Icon(
        Icons.save,
      ),
      onPressed: saveMeasurements,
    ),
  ],
),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding:
                  const EdgeInsets.all(
                12,
              ),
              itemCount: rows.length,
              itemBuilder:
                  (context, index) {
                return buildMeasurementCard(
                  rows[index],
                  index,
                );
              },
            ),
          ),
          Container(
  padding: const EdgeInsets.all(8),
  color: Colors.white,
  child: LayoutBuilder(
    builder: (context, constraints) {
      final isMobile =
          constraints.maxWidth < 600;

      if (isMobile) {
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed:
                        saveMeasurements,
                    icon:
                        const Icon(Icons.save),
                    label:
                        const Text('Save'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: exportExcel,
                    icon: const Icon(
                      Icons.table_chart,
                    ),
                    label:
                        const Text('Excel'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
  children: [
    Expanded(
      child: FilledButton.icon(
        onPressed: exportPdf,
        icon: const Icon(
          Icons.picture_as_pdf,
        ),
        label: const Text('PDF'),
      ),
    ),
    const SizedBox(width: 8),
    Expanded(
      child: FilledButton.icon(
        onPressed: showShareOptions,
        icon: const Icon(Icons.share),
        label: const Text('Share'),
      ),
    ),
  ],
),
          ],
        );
      }

      return Row(
        children: [
          Expanded(
            child: FilledButton.icon(
              onPressed:
                  saveMeasurements,
              icon:
                  const Icon(Icons.save),
              label:
                  const Text('Save'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FilledButton.icon(
              onPressed: exportExcel,
              icon: const Icon(
                Icons.table_chart,
              ),
              label:
                  const Text('Excel'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FilledButton.icon(
              onPressed: exportPdf,
              icon: const Icon(
                Icons.picture_as_pdf,
              ),
              label:
                  const Text('PDF'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FilledButton.icon(
              onPressed:
                  showShareOptions,
              icon:
                  const Icon(Icons.share),
              label:
                  const Text('Share'),
            ),
          ),
        ],
      );
    },
  ),
),
          Container(
            padding:
                const EdgeInsets.all(
              10,
            ),
            decoration:
                BoxDecoration(
              color:
                  const Color(0xFF1A3C5E),
              border:
                  const Border(
                top: BorderSide(),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Text(
  'Total Gross SqFt',
  style: TextStyle(
    color: Colors.white70,
  ),
),
                    const Spacer(),
Text(
  totalGross.toStringAsFixed(
    2,
  ),
  style: const TextStyle(
    color: Colors.white,
    fontWeight: FontWeight.bold,
  ),
),
                  ],
                ),
                Row(
                  children: [
                    const Text(
  'Total Less SqFt',
  style: TextStyle(
    color: Colors.white70,
  ),
),
                    const Spacer(),
Text(
  totalLess.toStringAsFixed(
    2,
  ),
  style: const TextStyle(
    color: Colors.white,
    fontWeight: FontWeight.bold,
  ),
),
                  ],
                ),
                const Divider(
  color: Colors.white30,
),
                Row(
                  children: [
const Text(
  'NET SQFT',
  style: TextStyle(
    color: Colors.white,
    fontWeight: FontWeight.bold,
    fontSize: 18,
  ),
),
                    const Spacer(),
                    Text(
  grandTotal.toStringAsFixed(
    2,
  ),
  style: const TextStyle(
    color: Color(0xFFD4AF37),
    fontWeight: FontWeight.bold,
    fontSize: 24,
  ),
),
],
),
              ],
            ),
          ),
        ],
      ),
    );
  }

Future<void> exportExcel() async {
  final path =
      await ExcelExportServiceSyncfusion()
          .exportChallan(
    widget.challanId,
  );
debugPrint('Excel Path: $path');
  await FileShareService.shareFile(
  context,
  path,
);
}

Future<void> shareExcel() async {
  final service = ExcelExportServiceSyncfusion();

  final path = await service.exportChallan(
    widget.challanId,
  );

  await FileShareService.shareFile(
    context,
    path,
  );
}

Future<void> exportPdf() async {
  final path =
      await PdfExportService()
          .exportChallanPdf(
    widget.challanId,
  );
  debugPrint('PDF Path: $path');
  await FileShareService.shareFile(
  context,
  path,
);
}

Future<void> sharePdf() async {
  final path =
      await PdfExportService()
          .exportChallanPdf(
    widget.challanId,
  );

  await FileShareService.shareFile(
    context,
    path,
  );
}

Future<void> showShareOptions() async {
  await showModalBottomSheet(
    context: context,
    builder: (context) {
      return SafeArea(
        child: Column(
          mainAxisSize:
              MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(
                Icons.table_chart,
              ),
              title: const Text(
                'Share Excel',
              ),
              onTap: () async {
                Navigator.pop(
                  context,
                );
                await shareExcel();
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.picture_as_pdf,
              ),
              title: const Text(
                'Share PDF',
              ),
              onTap: () async {
                Navigator.pop(
                  context,
                );
                await sharePdf();
              },
            ),
          ],
        ),
      );
    },
  );
}

Future<void> handleExportMenu(
  String value,
) async {
  switch (value) {
    case 'excel':
      await exportExcel();
      break;

    case 'share_excel':
      await shareExcel();
      break;

    case 'pdf':
      await exportPdf();
      break;

    case 'share_pdf':
      await sharePdf();
      break;
  }
}
}