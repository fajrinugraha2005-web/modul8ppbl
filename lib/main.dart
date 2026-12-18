import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'cubit/sensor_cubit.dart';
import 'pages/dashboard.dart';
import 'theme/app_theme.dart';

void main() => runApp(BlocProvider(
      create: (_) => SensorCubit(),
      child: MaterialApp(
        title: 'Peringatan Dini Bencana',
        theme: AppTheme.buat(Brightness.light),
        darkTheme: AppTheme.buat(Brightness.dark),
        home: const Dashboard(),
      ),
    ));