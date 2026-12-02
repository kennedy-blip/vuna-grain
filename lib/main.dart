import 'package:flutter/material.dart';
import 'package:vuna_grain/storage/local_store.dart';
import 'package:vuna_grain/theme/app_theme.dart';
import 'package:vuna_grain/screens/app_shell.dart';
Future<void> main()async{WidgetsFlutterBinding.ensureInitialized();final s=LocalStore();await s.init();runApp(VunaGrainApp(store:s));}
class VunaGrainApp extends StatelessWidget{const VunaGrainApp({super.key,required this.store});final LocalStore store;@override Widget build(BuildContext c)=>AnimatedBuilder(animation:store,builder:(_,__)=>MaterialApp(title:'VunaGrain',debugShowCheckedModeBanner:false,theme:AppTheme.light(),darkTheme:AppTheme.dark(),themeMode:store.themeMode,home:AppShell(store:store)));}