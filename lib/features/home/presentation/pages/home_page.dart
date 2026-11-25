import 'package:flutter/material.dart';
import 'package:getlead_hq/features/tasks/presentation/pages/my_tasks_page.dart';
import 'package:provider/provider.dart';

import '../providers/home_provider.dart';
import 'package:getlead_hq/core/widgets/app_top_bar.dart';

class HomePage extends StatelessWidget{
  const HomePage({super.key});

  static const List<Widget> _tabs = [
    MyTasksPage(),
    Center(child: Text('Daily Report')),
    Center(child: Text('Assets')),
    Center(child: Text('Staff'))

  ];

  @override
  Widget build(BuildContext context) {
   final currentindex = context.watch<HomeProvider>().currentIndex;

   return Scaffold(
    appBar: AppTopBar(name: context.watch<HomeProvider>().staffName),
    body: SafeArea(child: _tabs[currentindex]),
    bottomNavigationBar: BottomNavigationBar(
    type:  BottomNavigationBarType.fixed,
    currentIndex: currentindex,
    selectedItemColor: Colors.grey,
    onTap: context.read<HomeProvider>().changeTab,
    items: [
      BottomNavigationBarItem(
        icon: Icon(Icons.check_box_outlined),
        label: 'My Tasks',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.description_outlined),
          label: 'Daily Report'
        ),
        BottomNavigationBarItem(
        icon: Icon(Icons.work_outline),
        label: 'Assets'
        ),
        BottomNavigationBarItem(
        icon: Icon(Icons.person_outline),
        label: 'Staff',
        )
    ],
    ),
   );
  }
}