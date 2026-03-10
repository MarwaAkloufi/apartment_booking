import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart';

import '../cubits/theme_bloc.dart';
import '../cubits/theme_event.dart';
import 'enum_app_theme.dart';
import 'log_out_screen.dart';
class Setting extends StatelessWidget {
  const Setting({super.key});
static String id='Setting';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title:  Text('setting'.tr()),

          actions: [

            IconButton(
              icon: const Icon(Icons.language),
              onPressed: () {
                if (context.locale.languageCode == 'ar') {
                  context.setLocale(const Locale('en'));
                } else {
                  context.setLocale(const Locale('ar'));
                }
              },
            ),

            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const LogoutScreenSimple(),
                  ),
                );
              },
            ),
          ],

        ),

        body: ListView.builder(padding:const EdgeInsets.all(8),



            itemCount:

            AppTheme.values.length,itemBuilder: (context,index){
              final itemAppThem=AppTheme.values[index];
              return Card(
                color:appThemeData[itemAppThem]!.primaryColor,
                child: ListTile(
                  title: Text(
                    itemAppThem.name,
                    style: appThemeData[itemAppThem]!.textTheme.titleMedium,
                  ),
                  onTap: (){
                    context.read<ThemeBloc>().add(ThemeChangedEvent(theme: itemAppThem));
                  },
                ),
              );
            }


        )



    );




  }
}