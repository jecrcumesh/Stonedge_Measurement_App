import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/challan.dart';
import '../models/material_section.dart';
import '../repositories/challan_repository.dart';
import '../repositories/material_repository.dart';
import 'measurement_screen.dart';

// One row in the "Materials" list shown when
// creating a new challan. Lets the user add
// several materials (each with its own
// Granite/Marble choice + a free-text Material
// name, e.g. "White Satvario Italian Marble")
// under a single challan, matching challans
// like the Sayaji Hotels sample sheet.
class _MaterialEntry {
  String materialType = 'Marble';
  final TextEditingController qualityController;

  _MaterialEntry()
      : qualityController =
            TextEditingController();

  void dispose() {
    qualityController.dispose();
  }
}

class ChallanFormScreen extends StatefulWidget {
  final Challan? challan;

  const ChallanFormScreen({
    super.key,
    this.challan,
  });

  @override
  State<ChallanFormScreen> createState() =>
      _ChallanFormScreenState();
}

class _ChallanFormScreenState
    extends State<ChallanFormScreen> {
      bool get isEdit =>
    widget.challan != null;
  final challanController =
      TextEditingController();

  final customerController =
      TextEditingController();

  final dateController =
      TextEditingController();

  // Used only when isEdit == true: existing
  // challans keep their original single
  // Granite/Marble selector, unchanged.
  String? selectedMaterial;

  // Used only when isEdit == false: a new
  // challan can have one or more material
  // sections.
  final List<_MaterialEntry> materialEntries = [
    _MaterialEntry(),
  ];

  final vehicleController =
      TextEditingController();

  final remarksController =
      TextEditingController();

  final repo = ChallanRepository();
  final materialRepo = MaterialRepository();

@override
void initState() {
  super.initState();

  if (isEdit) {
    final c = widget.challan!;

    challanController.text =
        c.challanNo;

    customerController.text =
        c.customerName;

    dateController.text =
        c.date;

    selectedMaterial =
        (c.material == 'Granite' ||
                c.material == 'Marble')
            ? c.material
            : null;

    vehicleController.text =
        c.vehicleNo;

    remarksController.text =
        c.remarks;
  } else {
    dateController.text =
        DateFormat(
          'dd/MM/yyyy',
        ).format(
          DateTime.now(),
        );
  }
}

  Future<void> pickDate() async {
    final selectedDate =
        await showDatePicker(
      context: context,
      initialDate:
          DateTime.now(),
      firstDate:
          DateTime(2020),
      lastDate:
          DateTime(2100),
    );

    if (selectedDate == null) {
      return;
    }

    dateController.text =
        DateFormat(
          'dd/MM/yyyy',
        ).format(
          selectedDate,
        );

    setState(() {});
  }

  void addMaterialEntry() {
    setState(() {
      materialEntries.add(
        _MaterialEntry(),
      );
    });
  }

  void removeMaterialEntry(int index) {
    if (materialEntries.length == 1) {
      return;
    }

    materialEntries[index].dispose();

    setState(() {
      materialEntries.removeAt(index);
    });
  }

  Future<void> save() async {
    if (isEdit) {
      if (selectedMaterial == null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
          const SnackBar(
            content: Text(
              'Please select Granite or Marble',
            ),
          ),
        );
        return;
      }
    }

    try {
      int id;

final challan = Challan(
  id: widget.challan?.id,
  challanNo:
      challanController.text,
  date:
      dateController.text,
  customerName:
      customerController.text,
  material: isEdit
      ? (selectedMaterial ?? '')
      : materialEntries.first.materialType,
  vehicleNo:
      vehicleController.text,
  remarks:
      remarksController.text,
);

if (isEdit) {
  await repo.update(challan);
  id = challan.id!;
} else {
  id = await repo.insert(challan);

  for (
    int i = 0;
    i < materialEntries.length;
    i++
  ) {
    final entry = materialEntries[i];

    await materialRepo.insert(
      MaterialSection(
        challanId: id,
        materialType: entry.materialType,
        quality: entry.qualityController.text
            .trim(),
        sortOrder: i,
      ),
    );
  }
}

      debugPrint(
        'SAVE SUCCESS. ID = $id',
      );

if (!mounted) return;

await Navigator.pushReplacement(
  context,
  MaterialPageRoute(
    builder: (_) => MeasurementScreen(
      challanId: id,
    ),
  ),
);

if (mounted) {
  Navigator.pop(context, true);
}
    } catch (e, stackTrace) {
      debugPrint(
        'SAVE ERROR: $e',
      );

      debugPrint(
        stackTrace.toString(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Save Error: $e',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    challanController.dispose();
    customerController.dispose();
    dateController.dispose();
    vehicleController.dispose();
    remarksController.dispose();

    for (final entry in materialEntries) {
      entry.dispose();
    }

    super.dispose();
  }

  Widget buildMaterialEntryCard(
    int index,
  ) {
    final entry = materialEntries[index];

    return Card(
      color: Colors.grey.shade100,
      margin: const EdgeInsets.only(
        bottom: 10,
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Material ${index + 1}',
                  style: const TextStyle(
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (materialEntries.length >
                    1)
                  IconButton(
                    iconSize: 20,
                    constraints:
                        const BoxConstraints(),
                    padding:
                        const EdgeInsets.all(
                      6,
                    ),
                    tooltip: 'Remove',
                    onPressed: () {
                      removeMaterialEntry(
                        index,
                      );
                    },
                    icon: const Icon(
                      Icons.close,
                      color: Colors.red,
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 6),

            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'Granite',
                  label: Text('Granite'),
                ),
                ButtonSegment(
                  value: 'Marble',
                  label: Text('Marble'),
                ),
              ],
              selected: <String>{
                entry.materialType,
              },
              onSelectionChanged:
                  (Set<String> selection) {
                setState(() {
                  entry.materialType =
                      selection.first;
                });
              },
            ),

            const SizedBox(height: 10),

            TextField(
              controller:
                  entry.qualityController,
              decoration:
                  const InputDecoration(
                labelText:
                    'Material (optional)',
                hintText:
                    'e.g. White Satvario Italian Marble',
                border:
                    OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: Text(
  isEdit
      ? 'Edit Challan'
      : 'New Challan',
),
    ),
    body: SingleChildScrollView(
      padding:
          const EdgeInsets.all(16),
      child: Card(
        child: Padding(
          padding:
              const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                'Challan Details',
                style:
                    Theme.of(context)
                        .textTheme
                        .titleLarge,
              ),

              const SizedBox(
                height: 20,
              ),

              TextField(
                controller:
                    challanController,
                decoration:
                    const InputDecoration(
                  labelText:
                      'Challan Number',
                ),
              ),

              const SizedBox(
                height: 12,
              ),

              TextField(
                controller:
                    dateController,
                readOnly: true,
                onTap: pickDate,
                decoration:
                    const InputDecoration(
                  labelText: 'Date',
                  suffixIcon: Icon(
                    Icons.calendar_month,
                  ),
                ),
              ),

              const SizedBox(
                height: 12,
              ),

              TextField(
                controller:
                    customerController,
                decoration:
                    const InputDecoration(
                  labelText:
                      'Customer Name',
                ),
              ),

              const SizedBox(
                height: 12,
              ),

              if (isEdit) ...[
                Align(
                  alignment:
                      Alignment.centerLeft,
                  child: Text(
                    'Material',
                    style:
                        Theme.of(context)
                            .textTheme
                            .bodySmall,
                  ),
                ),

                const SizedBox(
                  height: 6,
                ),

                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'Granite',
                      label: Text('Granite'),
                    ),
                    ButtonSegment(
                      value: 'Marble',
                      label: Text('Marble'),
                    ),
                  ],
                  selected: selectedMaterial ==
                          null
                      ? <String>{}
                      : <String>{
                          selectedMaterial!,
                        },
                  emptySelectionAllowed: true,
                  onSelectionChanged:
                      (Set<String> selection) {
                    setState(() {
                      selectedMaterial =
                          selection.isEmpty
                              ? null
                              : selection.first;
                    });
                  },
                ),
              ] else ...[
                Align(
                  alignment:
                      Alignment.centerLeft,
                  child: Text(
                    'Materials',
                    style:
                        Theme.of(context)
                            .textTheme
                            .bodySmall,
                  ),
                ),

                const SizedBox(
                  height: 6,
                ),

                ...List.generate(
                  materialEntries.length,
                  (index) =>
                      buildMaterialEntryCard(
                    index,
                  ),
                ),

                Align(
                  alignment:
                      Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed:
                        addMaterialEntry,
                    icon: const Icon(
                      Icons.add,
                    ),
                    label: const Text(
                      'Add Material',
                    ),
                  ),
                ),
              ],

              const SizedBox(
                height: 12,
              ),

              TextField(
                controller:
                    vehicleController,
                decoration:
                    const InputDecoration(
                  labelText:
                      'Vehicle Number',
                ),
              ),

              const SizedBox(
                height: 12,
              ),

              TextField(
                controller:
                    remarksController,
                maxLines: 3,
                decoration:
                    const InputDecoration(
                  labelText:
                      'Remarks',
                ),
              ),

              const SizedBox(
                height: 24,
              ),

              SizedBox(
                width:
                    double.infinity,
                child:
                    FilledButton.icon(
                  onPressed: save,
                  icon:
                      const Icon(Icons.save),
                  label: Text(
  isEdit
      ? 'Update Challan'
      : 'Save',
),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
}
