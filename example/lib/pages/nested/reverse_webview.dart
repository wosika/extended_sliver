import 'dart:io';
import 'dart:ui';

import 'package:extended_sliver/extended_sliver.dart';
import 'package:ff_annotation_route_library/ff_annotation_route_library.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'webview.dart';

@FFRoute(
  name: 'fluttercandies://ReverseNestedWebviewDemo',
  routeName: 'ReverseNestedWebviewDemo',
  description: 'show how to nested webview in reverse customscrollview',
  exts: <String, dynamic>{
    'group': 'Nested',
    'order': 1,
  },
)
class ReverseNestedWebviewDemo extends StatelessWidget {
  ReverseNestedWebviewDemo({Key? key}) : super(key: key);

  final NestedWebviewController nestedWebviewController =
      NestedWebviewController('https://flutter.cn');
  final ScrollController scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: const Text('Reverse NestedWebview'),
      //   actions: <Widget>[
      //     TextButton(
      //         onPressed: () {
      //           scrollController.animateTo(
      //             nestedWebviewController.scrollHeightNotifier.value,
      //             duration: const Duration(seconds: 1),
      //             curve: Curves.linear,
      //           );
      //         },
      //         child: const Text(
      //           'animate to Webview bottom',
      //           style: TextStyle(
      //             color: Colors.white,
      //           ),
      //         ))
      //   ],
      // ),
      body: ValueListenableBuilder<WebViewStatus>(
        valueListenable: nestedWebviewController.webViewStatusNotifier,
        builder:
            (BuildContext context, WebViewStatus webViewStatus, Widget? child) {
          return Stack(
            children: <Widget>[
              CustomScrollView(
                reverse: true,
                controller: scrollController,
                slivers: <Widget>[
           
                  if (webViewStatus == WebViewStatus.completed)
                    SliverToBoxAdapter(
                      child: Container(
                        height: 100,
                        color: Colors.red,
                        child: const Center(
                          child: Text(
                            'Header (at bottom in reverse)',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ValueListenableBuilder<double>(
                    valueListenable:
                        nestedWebviewController.scrollHeightNotifier,
                    builder: (
                      BuildContext context,
                      double scrollHeight,
                      Widget? child,
                    ) {
                      return SliverToNestedScrollBoxAdapter(
                     //   reverse: true,
                        childExtent: scrollHeight,
                        onScrollOffsetChanged: (double scrollOffset) {
                          double y = scrollOffset;
                          if (Platform.isAndroid) {
                            // https://github.com/flutter/flutter/issues/75841
                            y *= window.devicePixelRatio;
                          }
                          nestedWebviewController.webviewController
                              ?.scrollTo(0, y.ceil());
                        },
                        child: child,
                      );
                    },
                    child: WebViewWidget(
                        controller: nestedWebviewController.webviewController),
                  ),
                  if (webViewStatus == WebViewStatus.completed)
                    SliverToBoxAdapter(
                      child: Container(
                        height: 300,
                        color: Colors.green,
                        child: const Center(
                          child: Text(
                            'Footer (at top in reverse)',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              Container(
                height: webViewStatus != WebViewStatus.completed
                    ? double.infinity
                    : 0,
                child: webViewStatus == WebViewStatus.loading
                    ? Container(
                        alignment: Alignment.center,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.7),
                              borderRadius:
                                  const BorderRadius.all(Radius.circular(8))),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: <Widget>[
                              const SizedBox(
                                width: 45.0,
                                height: 45.0,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(
                                height: 14.0,
                              ),
                              ValueListenableBuilder<int>(
                                  valueListenable:
                                      nestedWebviewController.progressNotifier,
                                  builder: (BuildContext context, int progress,
                                      Widget? child) {
                                    return Text(
                                      '${(progress / 100 * 100).toInt()}%',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white,
                                      ),
                                    );
                                  }),
                            ],
                          ),
                        ),
                      )
                    : Container(
                        alignment: Alignment.center,
                        child: const Text('loading failed'),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
