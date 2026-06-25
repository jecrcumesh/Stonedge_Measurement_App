import 'dart:io';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/company_settings.dart';
import '../repositories/company_settings_repository.dart';

class CompanySettingsScreen
    extends StatefulWidget {
  const CompanySettingsScreen({
    super.key,
  });

  @override
  State<CompanySettingsScreen>
      createState() =>
          _CompanySettingsScreenState();
}

class _CompanySettingsScreenState
    extends State<
        CompanySettingsScreen> {
  final repository =
      CompanySettingsRepository();

  final companyController =
      TextEditingController();

  final addressController =
      TextEditingController();

  final phoneController =
      TextEditingController();

  final emailController =
      TextEditingController();

  final websiteController =
      TextEditingController();
  final gstinController =
    TextEditingController();

  String logoPath = '';

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  Future<void> loadSettings() async {
    final settings =
        await repository.getSettings();

    companyController.text =
        settings.companyName;

    addressController.text =
        settings.address;

    phoneController.text =
        settings.phone;

    emailController.text =
        settings.email;

    websiteController.text =
        settings.website;
    gstinController.text =
    settings.gstin;

    logoPath =
        settings.logoPath;

    if (mounted) {
      setState(() {});
    }
  }

Future<void> pickLogo() async {

  try {
    final result =
        await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );

    if (result == null) {
      return;
    }

    final selectedPath =
        result.files.single.path;

    if (selectedPath == null) {
      return;
    }

    final appDir =
        await getApplicationDocumentsDirectory();

    final logoDir = Directory(
      '${appDir.path}/logos',
    );

    if (!await logoDir.exists()) {
      await logoDir.create(
        recursive: true,
      );
    }

    final fileName =
        p.basename(selectedPath);

    final storedLogoPath =
        '${logoDir.path}/$fileName';

    await File(selectedPath)
        .copy(storedLogoPath);

    setState(() {
      logoPath = storedLogoPath;
    });

  } catch (e) {
    print(
      'File picker error: $e',
    );
  }
}

  Future<void> removeLogo() async {
    setState(() {
      logoPath = '';
    });
  }

  Future<void> saveSettings() async {
    final settings =
        CompanySettings(
      id: 1,
      companyName:
          companyController.text,
      address:
          addressController.text,
      phone:
          phoneController.text,
      email:
          emailController.text,
      website:
          websiteController.text,
      gstin:
    gstinController.text,
      logoPath: logoPath,
    );

    await repository.save(
      settings,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(
      const SnackBar(
        content: Text(
          'Company Settings Saved',
        ),
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Company Settings',
        ),
      ),
      body: SingleChildScrollView(
        padding:
            const EdgeInsets.all(
                16),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment
                  .stretch,
          children: [
            TextField(
              controller:
                  companyController,
              decoration:
                  const InputDecoration(
                labelText:
                    'Company Name',
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            TextField(
              controller:
                  addressController,
              maxLines: 4,
              decoration:
                  const InputDecoration(
                labelText:
                    'Address',
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            TextField(
              controller:
                  phoneController,
              decoration:
                  const InputDecoration(
                labelText:
                    'Phone',
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            TextField(
              controller:
                  emailController,
              decoration:
                  const InputDecoration(
                labelText:
                    'Email',
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            TextField(
              controller:
                  websiteController,
              decoration:
                  const InputDecoration(
                labelText:
                    'Website',
                border:
                    OutlineInputBorder(),
              ),
            ),
            
            const SizedBox(
  height: 12,
),

TextField(
  controller:
      gstinController,
  decoration:
      const InputDecoration(
    labelText:
        'GSTIN',
    border:
        OutlineInputBorder(),
  ),
),

            const SizedBox(
              height: 20,
            ),

            const SizedBox(
  height: 12,
),


const SizedBox(
  height: 20,
),

            Card(
              child: Padding(
                padding:
                    const EdgeInsets
                        .all(12),
                child: Column(
                  children: [
                    const Text(
                      'Company Logo',
                      style:
                          TextStyle(
                        fontWeight:
                            FontWeight
                                .bold,
                      ),
                    ),

                    const SizedBox(
                      height: 12,
                    ),

                    if (logoPath
                            .isNotEmpty &&
                        File(
                                logoPath)
                            .existsSync())
                      Image.file(
                        File(
                            logoPath),
                        height: 120,
                      ),

                    if (logoPath
                        .isEmpty)
                      const Icon(
                        Icons.business,
                        size: 80,
                      ),

                    const SizedBox(
                      height: 12,
                    ),

                    Row(
                      children: [
                        Expanded(
                          child:
                              ElevatedButton.icon(
                            onPressed:
                                pickLogo,
                            icon:
                                const Icon(
                              Icons
                                  .image,
                            ),
                            label:
                                const Text(
                              'Choose Logo',
                            ),
                          ),
                        ),

                        const SizedBox(
                          width: 10,
                        ),

                        if (logoPath
                            .isNotEmpty)
                          Expanded(
                            child:
                                ElevatedButton.icon(
                              onPressed:
                                  removeLogo,
                              icon:
                                  const Icon(
                                Icons
                                    .delete,
                              ),
                              label:
                                  const Text(
                                'Remove',
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(
              height: 24,
            ),

            SizedBox(
              width:
                  double.infinity,
              child:
                  ElevatedButton(
                onPressed:
                    saveSettings,
                child: const Text(
                  'Save',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}