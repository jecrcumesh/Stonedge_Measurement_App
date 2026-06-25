import 'package:flutter/material.dart';

import '../models/challan.dart';
import '../repositories/challan_repository.dart';
import 'challan_form_screen.dart';
import 'company_settings_screen.dart';
import 'measurement_screen.dart';

class ChallanListScreen
    extends StatefulWidget {
  const ChallanListScreen({
    super.key,
  });

  @override
  State<ChallanListScreen>
      createState() =>
          _ChallanListScreenState();
}

class _ChallanListScreenState
    extends State<
        ChallanListScreen> {
  final repo = ChallanRepository();

  List<Challan> challans = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final data =
        await repo.getAll();

    setState(() {
      challans = data;
    });
  }

  Future<void> search(
    String text,
  ) async {
    if (text.isEmpty) {
      loadData();
      return;
    }

    final result =
        await repo.search(text);

    setState(() {
      challans = result;
    });
  }

  Future<void> deleteChallan(
    int id,
  ) async {
    await repo.delete(id);
    loadData();
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Challans',
        ),
        actions: [
          IconButton(
            icon:
                const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const CompanySettingsScreen(),
                ),
              );
            },
          ),
        ],
      ),

      floatingActionButton:
          FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const ChallanFormScreen(),
            ),
          );

          loadData();
        },
        icon: const Icon(
          Icons.add,
        ),
        label: const Text(
          'New Challan',
        ),
      ),

      body: Column(
        children: [
          Padding(
            padding:
                const EdgeInsets.all(
              12,
            ),
            child: TextField(
              decoration:
                  const InputDecoration(
                hintText:
                    'Search Challan',
                prefixIcon:
                    Icon(Icons.search),
              ),
              onChanged: search,
            ),
          ),

          Expanded(
            child: ListView.builder(
              itemCount:
                  challans.length,
              itemBuilder:
                  (context, index) {
                final challan =
                    challans[index];

                return Card(
                  margin:
                      const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.all(
                      12,
                    ),

                    title: Text(
                      challan.customerName,
                      style:
                          const TextStyle(
                        fontSize: 18,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    subtitle: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        const SizedBox(
                          height: 6,
                        ),

                        Text(
                          'Challan #${challan.challanNo}',
                        ),

                        Text(
                          challan.material,
                        ),

                        Text(
                          challan.date,
                        ),
                      ],
                    ),

trailing: PopupMenuButton<String>(
  onSelected: (value) async {
    switch (value) {
      case 'edit':
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                ChallanFormScreen(
              challan: challan,
            ),
          ),
        );

        loadData();
        break;

      case 'delete':
        if (challan.id != null) {
          await deleteChallan(
            challan.id!,
          );
        }
        break;
    }
  },
  itemBuilder: (context) => [
    const PopupMenuItem(
      value: 'edit',
      child: Text(
        'Edit Challan',
      ),
    ),
    const PopupMenuItem(
      value: 'delete',
      child: Text(
        'Delete',
      ),
    ),
  ],
),

                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) =>
                                  MeasurementScreen(
                            challanId:
                                challan.id!,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}