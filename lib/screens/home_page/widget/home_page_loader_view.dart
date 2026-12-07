
/*
 *   Webkul Software.
 *   @package Mobikul Application Code.
 *   @Category Mobikul
 *   @author Webkul <support@webkul.com>
 *   @Copyright (c) Webkul Software Private Limited (https://webkul.com)
 *   @license https://store.webkul.com/license.html
 *   @link https://store.webkul.com/license.html
 */

import 'package:flutter/material.dart';

/// Pantalla de carga de la tienda: fondo de marca, logo y barra de progreso.
class HomePageLoader extends StatelessWidget {
  const HomePageLoader({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE8F3FB), Color(0xFFFFF8DF)],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset('assets/images/logo.png', width: 180),
          const SizedBox(height: 28),
          const SizedBox(
            width: 140,
            child: LinearProgressIndicator(
              minHeight: 4,
              color: Color(0xFFF4B400),
              backgroundColor: Color(0x330F4C81),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Cargando productos...',
            style: TextStyle(
                color: Color(0xFF0F4C81),
                fontWeight: FontWeight.w600,
                fontSize: 14),
          ),
        ],
      ),
    );
  }
}
