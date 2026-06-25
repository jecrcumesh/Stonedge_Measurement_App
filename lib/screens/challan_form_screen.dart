import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/challan.dart';
import '../repositories/challan_repository.dart';
import 'measurement_screen.dart';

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

  final materialController =
      TextEditingController();

  final vehicleController =
      TextEditingController();

  final remarksController =
      TextEditingController();

  final repo = ChallanRepository();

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

    materialController.text =
        c.material;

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

  Future<void> save() async {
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
  material:
      materialController.text,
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
    materialController.dispose();
    vehicleController.dispose();
    remarksController.dispose();
    super.dispose();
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

              TextField(
                controller:
                    materialController,
                decoration:
                    const InputDecoration(
                  labelText:
                      'Material',
                ),
              ),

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