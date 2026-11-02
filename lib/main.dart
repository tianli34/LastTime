import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/app_repository.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = await AppRepository.open();
  final state = AppState(repository);
  await state.load();
  runApp(
    ChangeNotifierProvider.value(
      value: state,
      child: const LastTimeApp(),
    ),
  );
}
