import 'package:flutter/material.dart';
class AppTheme {
 static ThemeData dark()=>_make(Brightness.dark,const Color(0xFF101815),const Color(0xFF1B2922),const Color(0xFF29C58B));
 static ThemeData light()=>_make(Brightness.light,const Color(0xFFF1F6F1),Colors.white,const Color(0xFF087D55));
 static ThemeData _make(Brightness b,Color bg,Color panel,Color accent){final s=ColorScheme.fromSeed(seedColor:accent,brightness:b,surface:panel);return ThemeData(useMaterial3:true,colorScheme:s,scaffoldBackgroundColor:bg,appBarTheme:const AppBarTheme(backgroundColor:Colors.transparent,elevation:0),cardTheme:CardThemeData(color:panel.withValues(alpha:.8),elevation:0,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20),side:BorderSide(color:s.outlineVariant.withValues(alpha:.5)))),navigationBarTheme:NavigationBarThemeData(backgroundColor:panel,indicatorColor:accent.withValues(alpha:.15)));}
}