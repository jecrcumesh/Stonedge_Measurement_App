import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../repositories/measurement_repository.dart';
import '../repositories/challan_repository.dart';
import '../repositories/material_repository.dart';
import '../models/measurement.dart';
import '../models/less_area.dart';
import '../models/challan.dart';
import '../models/material_section.dart';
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

// Holds one material section's own rows, for
// challans that have multiple materials (e.g.
// several marble qualities) under one Challan
// No. Legacy single-material challans never
// create any of these; they keep using the
// plain `rows` list below instead.
class MaterialSectionState {
  final MaterialSection info;
  final List<MeasurementRow> rows;

  MaterialSectionState(this.info)
      : rows = [MeasurementRow()];

  double get totalGross {
    return rows.fold(
      0,
      (sum, row) => sum + row.grossSqFt,
    );
  }

  double get totalLess {
    return rows.fold(
      0,
      (sum, row) => sum + row.totalLessSqFt,
    );
  }

  double get grandTotal {
    return rows.fold(
      0,
      (sum, row) => sum + row.finalSqFt,
    );
  }

  void dispose() {
    for (final row in rows) {
      row.dispose();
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
  final ChallanRepository challanRepository =
      ChallanRepository();
  final MaterialRepository materialRepository =
      MaterialRepository();

  // Legacy single-section state. Used whenever
  // the challan has no material sections.
  final List<MeasurementRow> rows = [
    MeasurementRow(),
  ];

  // Multi-material state. Non-empty only for
  // challans that were created with (or later
  // gained) more than one material section.
  List<MaterialSectionState> sections = [];

  bool get isMultiMaterial => sections.isNotEmpty;

  Challan? challan;

  bool get isGranite =>
      challan?.material == 'Granite';

  @override
  void initState() {
    super.initState();
    loadAll();
  }

  Future<void> loadAll() async {
    await loadChallan();

    final materials = await materialRepository
        .getByChallan(widget.challanId);

    if (materials.isNotEmpty) {
      if (mounted) {
        setState(() {
          sections = materials
              .map(
                (m) => MaterialSectionState(m),
              )
              .toList();
        });
      }

      await loadSectionMeasurements();
    } else {
      await loadMeasurements();
    }
  }

  Future<void> loadChallan() async {
    final result = await challanRepository
        .getById(widget.challanId);

    if (mounted) {
      setState(() {
        challan = result;
      });
    }
  }
  void refresh() {
    setState(() {});
  }

  void addRowTo(
    List<MeasurementRow> targetRows, [
    int count = 1,
  ]) {
    setState(() {
      for (
        int i = 0;
        i < count;
        i++
      ) {
        targetRows.add(
          MeasurementRow(),
        );
      }
    });
  }

Future<void> showAddRowsBottomSheet(
  List<MeasurementRow> targetRows,
) async {
  final controller =
      TextEditingController();

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape:
        const RoundedRectangleBorder(
      borderRadius:
          BorderRadius.vertical(
        top: Radius.circular(20),
      ),
    ),
    builder: (context) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20 +
              MediaQuery.of(context)
                  .viewInsets
                  .bottom,
        ),
        child: SingleChildScrollView(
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
                    addRowTo(targetRows, 5);
                  },
                  child: const Text(
                    '5 Rows',
                  ),
                ),

                FilledButton(
                  onPressed: () {
                    Navigator.pop(
                        context);
                    addRowTo(targetRows, 10);
                  },
                  child: const Text(
                    '10 Rows',
                  ),
                ),

                FilledButton(
                  onPressed: () {
                    Navigator.pop(
                        context);
                    addRowTo(targetRows, 20);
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
                  TextInputType.text,
              inputFormatters: [
                FilteringTextInputFormatter
                    .digitsOnly,
              ],
              textInputAction:
                  TextInputAction.done,
              onSubmitted: (_) {
                FocusScope.of(context)
                    .unfocus();
              },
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

                      addRowTo(
                        targetRows,
                        count,
                      );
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
        ),
      );
    },
  );
}

  void deleteRowFrom(
    List<MeasurementRow> targetRows,
    int index,
  ) {
    // No minimum-row guard: every screen/section
    // always has its own visible "Add Row"
    // control, so it's fine to delete down to
    // zero rows.
    targetRows[index].dispose();

    setState(() {
      targetRows.removeAt(index);
    });
  }

void duplicateRowIn(
  List<MeasurementRow> targetRows,
  int index,
) {
  final source = targetRows[index];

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
    targetRows.insert(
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

  double get multiTotalGross {
    return sections.fold(
      0,
      (sum, section) =>
          sum + section.totalGross,
    );
  }

  double get multiTotalLess {
    return sections.fold(
      0,
      (sum, section) =>
          sum + section.totalLess,
    );
  }

  double get multiGrandTotal {
    return sections.fold(
      0,
      (sum, section) =>
          sum + section.grandTotal,
    );
  }

Future<void> saveMeasurements() async {
  if (isMultiMaterial) {
    for (final section in sections) {
      await saveSectionMeasurements(section);
    }
  } else {
    await saveLegacyMeasurements();
  }

  if (mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Measurements Saved'),
      ),
    );
  }
}

Future<void> saveLegacyMeasurements() async {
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
}

Future<void> saveSectionMeasurements(
  MaterialSectionState section,
) async {
  List<MeasurementModel> measurements = [];
  Map<int, List<LessAreaModel>> lessMap = {};

  int tempId = 1;

  for (final row in section.rows) {
    final measurement = MeasurementModel(
      challanId: widget.challanId,
      materialId: section.info.id,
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
    materialId: section.info.id,
  );
}

  Widget buildNumberField(
    TextEditingController controller, {
    TextInputAction textInputAction =
        TextInputAction.done,
  }) {
    return TextField(
      controller: controller,
      // Using a text keyboard (instead of a
      // number/decimal pad) so iOS shows a
      // visible Next/Done key on the
      // keyboard's return button. iOS number
      // pads have no return key at all.
      keyboardType: TextInputType.text,
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          RegExp(r'[0-9.]'),
        ),
      ],
      textInputAction: textInputAction,
      onChanged: (_) => refresh(),
      onSubmitted: (_) {
        if (textInputAction ==
            TextInputAction.next) {
          FocusScope.of(context)
              .nextFocus();
        } else {
          FocusScope.of(context)
              .unfocus();
        }
      },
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
                        textInputAction:
                            TextInputAction
                                .next,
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
    List<MeasurementRow> targetRows,
    MeasurementRow row,
    int index, {
    bool? sectionIsGranite,
  }) {
    final effectiveIsGranite =
        sectionIsGranite ?? isGranite;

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
        duplicateRowIn(targetRows, index);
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
        deleteRowFrom(targetRows, index);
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
            textInputAction:
                TextInputAction.next,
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

            if (!effectiveIsGranite) ...[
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
            ],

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

  Widget buildMaterialSectionBlock(
    MaterialSectionState section,
  ) {
    return Container(
      margin: const EdgeInsets.only(
        bottom: 24,
      ),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(
          color: Colors.grey.shade300,
          width: 1.5,
        ),
        borderRadius:
            BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                  children: [
                    Text(
                      section.info
                          .displayLabel,
                      style:
                          const TextStyle(
                        fontSize: 16,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                    Text(
                      section
                          .info.materialType,
                      style: TextStyle(
                        color: Colors
                            .grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  showAddRowsBottomSheet(
                    section.rows,
                  );
                },
                icon: const Icon(
                  Icons.add_circle_outline,
                ),
                label: const Text(
                  'Add Rows',
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          ...List.generate(
            section.rows.length,
            (i) => buildMeasurementCard(
              section.rows,
              section.rows[i],
              i,
              sectionIsGranite:
                  section.info.isGranite,
            ),
          ),

          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Section Total : ${section.grandTotal.toStringAsFixed(2)} SqFt',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMultiSectionList() {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: sections.length + 1,
      itemBuilder: (context, index) {
        if (index == sections.length) {
          return Padding(
            padding: const EdgeInsets.only(
              bottom: 24,
            ),
            child: OutlinedButton.icon(
              onPressed:
                  showAddMaterialSectionDialog,
              icon: const Icon(Icons.add),
              label: const Text(
                'Add Material Section',
              ),
            ),
          );
        }

        return buildMaterialSectionBlock(
          sections[index],
        );
      },
    );
  }

  Future<void> showAddMaterialSectionDialog() async {
    String materialType = 'Marble';
    final qualityController =
        TextEditingController();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(
                'Add Material Section',
              ),
              content: Column(
                mainAxisSize:
                    MainAxisSize.min,
                children: [
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: 'Granite',
                        label: Text(
                          'Granite',
                        ),
                      ),
                      ButtonSegment(
                        value: 'Marble',
                        label: Text(
                          'Marble',
                        ),
                      ),
                    ],
                    selected: <String>{
                      materialType,
                    },
                    onSelectionChanged:
                        (selection) {
                      setDialogState(() {
                        materialType =
                            selection.first;
                      });
                    },
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  TextField(
                    controller:
                        qualityController,
                    decoration:
                        const InputDecoration(
                      labelText:
                          'Material (optional)',
                      hintText:
                          'e.g. Michelangelo Italian Marble',
                      border:
                          OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(
                      dialogContext,
                    );
                  },
                  child: const Text(
                    'Cancel',
                  ),
                ),
                FilledButton(
                  onPressed: () async {
                    final id =
                        await materialRepository
                            .insert(
                      MaterialSection(
                        challanId:
                            widget.challanId,
                        materialType:
                            materialType,
                        quality:
                            qualityController
                                .text
                                .trim(),
                        sortOrder:
                            sections.length,
                      ),
                    );

                    final savedSection =
                        MaterialSection(
                      id: id,
                      challanId:
                          widget.challanId,
                      materialType:
                          materialType,
                      quality:
                          qualityController
                              .text
                              .trim(),
                      sortOrder:
                          sections.length,
                    );

                    if (mounted) {
                      setState(() {
                        sections.add(
                          MaterialSectionState(
                            savedSection,
                          ),
                        );
                      });
                    }

                    if (dialogContext
                        .mounted) {
                      Navigator.pop(
                        dialogContext,
                      );
                    }
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );

    qualityController.dispose();
  }

  @override
  void dispose() {
    for (final row in rows) {
      row.dispose();
    }

    for (final section in sections) {
      section.dispose();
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

Future<void> loadSectionMeasurements() async {
  for (final section in sections) {
    final result =
        await repository.loadMeasurementSet(
      widget.challanId,
      materialId: section.info.id,
    );

    if (result.isEmpty) {
      continue;
    }

    for (final row in section.rows) {
      row.dispose();
    }

    section.rows.clear();

    for (final item in result) {
      final measurement =
          item['measurement']
              as Map<String, dynamic>;

      final lessAreas =
          item['less_areas']
              as List<dynamic>;

      final row = MeasurementRow();

      row.grossLengthController.text =
          measurement['gross_length']
              .toString();

      row.grossWidthController.text =
          measurement['gross_width']
              .toString();

      for (final less in lessAreas) {
        final area = LessArea();

        area.lengthController.text =
            less['length'].toString();

        area.widthController.text =
            less['width'].toString();

        row.lessAreas.add(area);
      }

      section.rows.add(row);
    }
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
    if (!isMultiMaterial)
      IconButton(
    tooltip: 'Add Row',
    icon: const Icon(
      Icons.add_circle_outline,
    ),
    onPressed: () {
      showAddRowsBottomSheet(rows);
    },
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
            child: isMultiMaterial
                ? buildMultiSectionList()
                : ListView.builder(
              padding:
                  const EdgeInsets.all(
                12,
              ),
              itemCount: rows.length,
              itemBuilder:
                  (context, index) {
                return buildMeasurementCard(
                  rows,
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
  (isMultiMaterial
          ? multiTotalGross
          : totalGross)
      .toStringAsFixed(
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
  (isMultiMaterial
          ? multiTotalLess
          : totalLess)
      .toStringAsFixed(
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
  (isMultiMaterial
          ? multiGrandTotal
          : grandTotal)
      .toStringAsFixed(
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
  if (!mounted) return;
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

  if (!mounted) return;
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
  if (!mounted) return;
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

  if (!mounted) return;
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
