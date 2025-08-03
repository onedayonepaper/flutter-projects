import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'dashboard_manager.dart';
import 'settings_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 24시간 운영을 위한 최적화 설정
  await WakelockPlus.enable(); // 화면 항상 켜기
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky); // 풀스크린
  
  // 배터리 최적화를 위한 화면 밝기 조정
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.black,
  ));
  
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});
  
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false, 
    title: 'NowBoard - 무선 디버깅 테스트',
    theme: ThemeData.dark(), 
    home: const Home()
  );
}

class Home extends StatefulWidget { 
  const Home({super.key}); 
  
  @override 
  State<Home> createState() => _HomeState(); 
}

class _HomeState extends State<Home> {
  bool isLoading = true;
  String? dashboardHtml;
  InAppWebViewController? webViewController;
  final DashboardManager dashboardManager = DashboardManager();
  Timer? dataUpdateTimer;
  
  @override
  void initState() {
    super.initState();
    loadDashboard();
    startDataUpdates();
  }
  
  @override
  void dispose() {
    dataUpdateTimer?.cancel();
    super.dispose();
  }
  
  Future<void> loadDashboard() async {
    try {
      dashboardHtml = await rootBundle.loadString('assets/dashboard.html');
      setState(() {});
    } catch (e) {
      debugPrint('Dashboard loading error: $e');
    }
  }
  
  void startDataUpdates() {
    // 24시간 운영 최적화: 30초마다 데이터 업데이트 (배터리 절약)
    dataUpdateTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      updateDashboardData();
    });
  }
  
  Future<void> updateDashboardData() async {
    if (webViewController == null) return;
    
    try {
      final jsonData = await dashboardManager.getDashboardDataJson();
      
      // JavaScript 함수 호출하여 데이터 업데이트
      await webViewController!.evaluateJavascript(source: '''
        if (typeof updateDashboardData === 'function') {
          updateDashboardData($jsonData);
        }
      ''');
      
      debugPrint('Dashboard data updated');
    } catch (e) {
      debugPrint('Data update error: $e');
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            dashboardHtml != null 
              ? InAppWebView(
                  initialData: InAppWebViewInitialData(data: dashboardHtml!),
                  initialSettings: InAppWebViewSettings(
                    javaScriptEnabled: true,
                    geolocationEnabled: true,
                    allowsInlineMediaPlayback: true,
                    mediaPlaybackRequiresUserGesture: false,
                    useShouldInterceptRequest: false,
                    transparentBackground: true,
                    supportZoom: false,
                    useOnLoadResource: true,
                  ),
                  onWebViewCreated: (InAppWebViewController controller) {
                    webViewController = controller;
                    debugPrint("Dashboard WebView Created");
                  },
                  onLoadStart: (InAppWebViewController controller, Uri? url) {
                    debugPrint("Dashboard loading started: $url");
                  },
                  onLoadStop: (InAppWebViewController controller, Uri? url) async {
                    debugPrint("Dashboard loading finished: $url");
                    setState(() {
                      isLoading = false;
                    });
                    
                    // 첫 번째 데이터 로드
                    await Future.delayed(const Duration(milliseconds: 500));
                    updateDashboardData();
                  },
                  onConsoleMessage: (InAppWebViewController controller, ConsoleMessage consoleMessage) {
                    debugPrint("Dashboard Console: ${consoleMessage.message}");
                  },
                  onReceivedError: (InAppWebViewController controller, WebResourceRequest request, WebResourceError error) {
                    debugPrint("Dashboard Load error: ${error.description}");
                  },
                  shouldInterceptRequest: (controller, request) async {
                    // CORS 우회를 위한 프록시
                    final url = request.url;
                    if (url.scheme == 'https' && url.host == 'proxy') {
                      final target = Uri.decodeFull(url.pathSegments.join('/'));
                      try {
                        final response = await http.get(Uri.parse(target));
                        final mime = response.headers['content-type'] ?? 'text/plain; charset=utf-8';
                        return WebResourceResponse(
                          data: response.bodyBytes,
                          contentType: mime,
                          statusCode: response.statusCode,
                          reasonPhrase: 'OK',
                          headers: response.headers.map((k, v) => MapEntry(k, v)),
                        );
                      } catch (_) {}
                    }
                    return null;
                  },
                )
              : Container(
                  color: Colors.black,
                  child: const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                ),
        if (isLoading)
          Container(
            color: Colors.black,
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.white),
                  SizedBox(height: 16),
                  Text('WebView 로딩 중...', style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
          ),
        
        // 설정 버튼
        Positioned(
          top: 20,
          right: 20,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: IconButton(
              icon: const Icon(
                Icons.settings,
                color: Colors.white,
                size: 24,
              ),
              onPressed: () {
                HapticFeedback.lightImpact();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SettingsPage(),
                  ),
                );
              },
            ),
          ),
        ),
          ],
        ),
      ),
    );
  }
}
