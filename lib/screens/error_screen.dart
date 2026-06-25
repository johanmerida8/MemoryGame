import 'package:flutter/material.dart';
import 'package:juegos_app/Theme/theme_data.dart';

class ErrorScreen extends StatelessWidget {
  const ErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.deepPurple,
      child: Center(
                child: Text(
                  'Error: \n Please, check your internet connection.',
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.center,
                  style: textStyle,
                ),
              ),
    );
  }
}
