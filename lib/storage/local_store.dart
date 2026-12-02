import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
class LocalStore extends ChangeNotifier {
 late SharedPreferences prefs;final lots=<Map<String,dynamic>>[],dispatches=<Map<String,dynamic>>[];
 String role='Warehouse Manager',themeName='Granary Obsidian';
 ThemeMode get themeMode=>themeName=='Daylight Yard'?ThemeMode.light:ThemeMode.dark;
 bool get isAdmin=>role=='Warehouse Manager';
 Future<void> init()async{prefs=await SharedPreferences.getInstance();try{lots.addAll((jsonDecode(prefs.getString('lots')??'[]') as List).cast<Map<String,dynamic>>());dispatches.addAll((jsonDecode(prefs.getString('dispatches')??'[]') as List).cast<Map<String,dynamic>>());}catch(_){lots.clear();dispatches.clear();}role=prefs.getString('role')??role;themeName=prefs.getString('theme')??themeName;notifyListeners();}
 Future<void> save()async{await prefs.setString('lots',jsonEncode(lots));await prefs.setString('dispatches',jsonEncode(dispatches));notifyListeners();}
 Future<void> addLot(Map<String,dynamic> x)async{lots.insert(0,x);await save();}
 Future<void> addDispatch(Map<String,dynamic> x)async{dispatches.insert(0,x);await save();}
 Future<void> updateLot(Map<String,dynamic> x)async{final i=lots.indexWhere((e)=>e['id']==x['id']);if(i>=0){lots[i]=x;await save();}}
 Future<void> deleteLot(String id)async{if(isAdmin){lots.removeWhere((e)=>e['id']==id);await save();}}
 Future<void> settle(Map<String,dynamic> x)async{if(!isAdmin)return;final i=dispatches.indexWhere((e)=>e['id']==x['id']);if(i>=0){dispatches[i]=x;await save();}}
 Future<void> setRole(String x)async{role=x;await prefs.setString('role',x);notifyListeners();}
 Future<void> setTheme(String x)async{themeName=x;await prefs.setString('theme',x);notifyListeners();}
}