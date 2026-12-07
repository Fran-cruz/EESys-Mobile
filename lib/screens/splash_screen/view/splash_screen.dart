/*
 *   Webkul Software.
 *   @package Mobikul Application Code.
 *   @Category Mobikul
 *   @author Webkul <support@webkul.com>
 *   @Copyright (c) Webkul Software Private Limited (https://webkul.com)
 *   @license https://store.webkul.com/license.html
 *   @link https://store.webkul.com/license.html
 */



import 'package:bagisto_app_demo/screens/splash_screen/utils/index.dart';

import '../../../utils/prefetching_helper.dart';
class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    _navigateHomepage();
    preCacheCMSData();
    preCacheLanguageData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: dark ? const Color(0xFF121212) : Colors.white,
      body: Center(
        child: Container(
          padding: dark ? const EdgeInsets.all(16) : EdgeInsets.zero,
          decoration: BoxDecoration(
            color: dark ? Colors.white : null,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Image.asset('assets/images/logo.png', width: 180),
        ),
      ),
    );
  }

  _navigateHomepage() async {
    Directory appDocDir = await getApplicationDocumentsDirectory();
    appDocPath = appDocDir.path;
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, home);
  }
}
