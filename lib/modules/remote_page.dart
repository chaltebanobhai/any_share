import 'drive_bookmarks.dart';
import 'package:dio/dio.dart' as http;
import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:global_repository/global_repository.dart';
import 'package:speed_share/app/controller/controller.dart';
import 'package:speed_share/generated/l10n.dart';
import 'package:speed_share/global/constant.dart';
import 'package:file_manager_view/file_manager_view.dart' as fm;
import 'package:speed_share/themes/app_colors.dart';
import 'widget/header.dart';

class RemotePage extends StatefulWidget {
  const RemotePage({Key? key}) : super(key: key);

  @override
  State<RemotePage> createState() => _RemotePageState();
}

class _RemotePageState extends State<RemotePage> {
  Widget? page;
  ChatController chatController = Get.find();
  @override
  Widget build(BuildContext context) {
    page ??= remoteList(context);
    return WillPopScope(
      onWillPop: () async {
        page = remoteList(context);
        setState(() {});
        return false;
      },
      child: PageTransitionSwitcher(
        transitionBuilder: (
          Widget child,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
        ) {
          return FadeThroughTransition(
            animation: animation,
            secondaryAnimation: secondaryAnimation,
            fillColor: Colors.transparent,
            child: child,
          );
        },
        duration: const Duration(milliseconds: 600),
        layoutBuilder: (widgets) {
          return Material(
            color: Colors.transparent,
            child: Stack(
              children: widgets,
            ),
          );
        },
        child: page,
      ),
    );
  }

  Future<void> openDevice(Device device, {String? bookmark}) async {
    Uri uri = Uri.tryParse(device.url!)!;
    final base = 'http://${uri.host}:${fm.Config.port}';
    const key = String.fromEnvironment('SPEEDSHARE_DRIVE_KEY');
    const id = String.fromEnvironment('SPEEDSHARE_DRIVE_ID');
    bool drives = false;
    if (device.deviceType == desktop && id.isNotEmpty && key.length >= 32) {
      try {
        final response = await http.Dio(http.BaseOptions(connectTimeout: 2500, receiveTimeout: 2500)).get('$base/token');
        drives = response.headers.value('x-speedshare-drives') == id;
      } on http.DioError {
        // Older desktops still support the standard shared folder.
      }
    }
    if (!mounted) return;
    if (!drives && bookmark != null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('This PC is unavailable. Reconnect and try again.')));
      return;
    }
    page = fm.FileManager(
      key: ValueKey('${device.id}:${bookmark ?? '/'}'),
      folderActions: drives && device.id != null ? (folder, open) => DriveBookmarks(
        deviceId: device.id!, folder: folder, open: open, lightBackground: true,
      ) : null,
      address: drives ? '$base/paired/$key' : base,
      usePackage: true,
      path: drives ? (bookmark ?? '/') : device.deviceType == desktop ? '/Users' : '/sdcard',
    );
    setState(() {});
  }

  GetBuilder<DeviceController> remoteList(BuildContext context) {
    S? s = S.of(context);
    return GetBuilder<DeviceController>(builder: (controller) {
      return Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            child: const Header(),
          ),
          SizedBox(height: 10.w),
          Padding(
            padding: EdgeInsets.all(10.w),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Theme.of(context).surface1,
                borderRadius: BorderRadius.circular(12.w),
              ),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.remoteAccessFile,
                    style: TextStyle(
                      fontSize: 18.w,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(s.remoteAccessDes),
                  SizedBox(
                    height: chatController.addrs.length * 18.w,
                    child: ListView.builder(
                      itemCount: chatController.addrs.length,
                      itemBuilder: (context, index) {
                        return SelectableText(
                          'http://${chatController.addrs[index]}:12000/',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onBackground,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: controller.connectDevice.length,
              itemBuilder: (c, i) {
                Device device = controller.connectDevice[i];
                return Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    if (device.deviceType == desktop && device.id != null)
                      DriveBookmarks(deviceId: device.id!, open: (path) => openDevice(device, bookmark: path)),
                    GestureWithScale(
                    onTap: () => openDevice(device),
                    child: Container(
                      decoration: BoxDecoration(
                        color: device.deviceColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12.w),
                      ),
                      padding: EdgeInsets.all(24.w),
                      margin: EdgeInsets.symmetric(vertical: 10.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                device.deviceName!,
                                style: TextStyle(
                                  fontSize: 20.w,
                                  fontWeight: FontWeight.bold,
                                  color: device.deviceColor,
                                ),
                              ),
                              SizedBox(height: 10.w),
                              Text(
                                'Browse files on ${device.deviceName}',
                                style: TextStyle(
                                  color: device.deviceColor,
                                ),
                              ),
                            ],
                          ),
                          const Icon(Icons.arrow_forward_ios)
                        ],
                      ),
                    ),
                  ),
                  ]),
                );
              },
            ),
          ),
        ],
      );
    });
  }
}
