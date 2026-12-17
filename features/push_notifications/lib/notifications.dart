import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/widgets/non_responsive_widgets/non_responsive_widgets.dart';

class NotificationWithRemoteAndLocal extends StatefulWidget {
  final Widget child;
  final String remotePath;
  final String localPath;

  const NotificationWithRemoteAndLocal(
    this.child, {
    required this.remotePath,
    required this.localPath,
    super.key,
  });

  @override
  State<NotificationWithRemoteAndLocal> createState() =>
      _NotificationWithRemoteAndLocalState();
}

class _NotificationWithRemoteAndLocalState
    extends State<NotificationWithRemoteAndLocal> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        appBar: AppBar(),
        title: const Text('Push Notifications'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
                height: 100,
                child: BottomNavigationBar(
                    currentIndex: selectedIndex,
                    onTap: (index) {
                      setState(() {
                        selectedIndex = index;
                      });

                      context.push(
                        index == 0 ? widget.remotePath : widget.localPath,
                      );
                    },
                    items: const [
                      BottomNavigationBarItem(
                          icon: Icon(Icons.notification_add),
                          label: 'Remote Notifications'),
                      BottomNavigationBarItem(
                          icon: Icon(Icons.notification_add_outlined),
                          label: 'Local Notifications')
                    ])),
            Expanded(child: widget.child)
          ],
        ),
      ),
    );
  }
}
