import 'package:flutter/material.dart';
import 'package:submission_ml/helper/permission_helper.dart';
import 'package:submission_ml/pages/home_page.dart';

class Application extends StatefulWidget {
  const Application({super.key});

  @override
  State<Application> createState() => _ApplicationState();
}

class _ApplicationState extends State<Application> {
  @override
  void initState() {
    super.initState();
    PermissionHelper.instance.initCameraPermission();
  }

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: HomePage(),
      debugShowCheckedModeBanner: false,
      title: 'Submission Flutter - Machine Learning',
    );
  }
}
