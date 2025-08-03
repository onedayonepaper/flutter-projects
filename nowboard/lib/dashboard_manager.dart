import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class DashboardManager {
  static final DashboardManager _instance = DashboardManager._internal();
  factory DashboardManager() => _instance;
  DashboardManager._internal();

  // API 키들 (실제 환경에서는 환경변수나 설정 파일에서 관리)
  final String openWeatherApiKey = "YOUR_API_KEY"; // OpenWeatherMap API 키
  final String newsApiKey = "YOUR_API_KEY"; // News API 키
  
  // 위치 정보
  double latitude = 37.5665; // 서울 위도
  double longitude = 126.9780; // 서울 경도

  /// 실시간 날씨 정보 가져오기
  Future<Map<String, dynamic>> getWeatherData() async {
    try {
      final url = 'https://api.openweathermap.org/data/2.5/weather'
          '?lat=$latitude&lon=$longitude&appid=$openWeatherApiKey&units=metric&lang=kr';
      
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'temperature': data['main']['temp'].round(),
          'description': data['weather'][0]['description'],
          'location': data['name'],
          'humidity': data['main']['humidity'],
          'windSpeed': data['wind']['speed'],
        };
      }
    } catch (e) {
      debugPrint('Weather API Error: $e');
    }
    
    // 실패 시 시뮬레이션 데이터 반환
    return _getSimulatedWeather();
  }

  /// 암호화폐 가격 정보 가져오기
  Future<List<Map<String, dynamic>>> getCryptoPrices() async {
    try {
      final url = 'https://api.coingecko.com/api/v3/simple/price'
          '?ids=bitcoin,ethereum,ripple&vs_currencies=usd&include_24hr_change=true';
      
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return [
          {
            'name': 'Bitcoin',
            'symbol': 'BTC',
            'price': data['bitcoin']['usd'],
            'change': data['bitcoin']['usd_24h_change'],
          },
          {
            'name': 'Ethereum', 
            'symbol': 'ETH',
            'price': data['ethereum']['usd'],
            'change': data['ethereum']['usd_24h_change'],
          },
          {
            'name': 'Ripple',
            'symbol': 'XRP', 
            'price': data['ripple']['usd'],
            'change': data['ripple']['usd_24h_change'],
          },
        ];
      }
    } catch (e) {
      debugPrint('Crypto API Error: $e');
    }
    
    // 실패 시 시뮬레이션 데이터 반환
    return _getSimulatedCrypto();
  }

  /// 뉴스 정보 가져오기
  Future<List<Map<String, dynamic>>> getNewsData() async {
    try {
      final url = 'https://newsapi.org/v2/top-headlines'
          '?country=kr&apiKey=$newsApiKey&pageSize=5';
      
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return (data['articles'] as List).map((article) => {
          'title': article['title'],
          'source': article['source']['name'],
          'publishedAt': article['publishedAt'],
        }).toList();
      }
    } catch (e) {
      debugPrint('News API Error: $e');
    }
    
    // 실패 시 시뮬레이션 데이터 반환
    return _getSimulatedNews();
  }


  /// 할 일 목록 관리
  List<Map<String, dynamic>> getTodoList() {
    return [
      {'id': 1, 'text': '프로젝트 진행 상황 체크', 'completed': false},
      {'id': 2, 'text': '운동하기', 'completed': false},
      {'id': 3, 'text': '독서 30분', 'completed': false},
      {'id': 4, 'text': '팀 미팅 준비', 'completed': true},
      {'id': 5, 'text': '이메일 확인', 'completed': false},
    ];
  }

  /// 시뮬레이션 데이터들
  Map<String, dynamic> _getSimulatedWeather() {
    final random = Random();
    final temps = [18, 19, 20, 21, 22, 23, 24, 25, 26];
    final conditions = ['맑음', '흐림', '구름 조금', '구름 많음', '비'];
    
    return {
      'temperature': temps[random.nextInt(temps.length)],
      'description': conditions[random.nextInt(conditions.length)],
      'location': '서울, 대한민국',
      'humidity': random.nextInt(40) + 40, // 40-80%
      'windSpeed': random.nextInt(10) + 1, // 1-10 m/s
    };
  }

  List<Map<String, dynamic>> _getSimulatedCrypto() {
    final random = Random();
    return [
      {
        'name': 'Bitcoin',
        'symbol': 'BTC',
        'price': 45000 + random.nextInt(10000),
        'change': (random.nextDouble() - 0.5) * 10,
      },
      {
        'name': 'Ethereum',
        'symbol': 'ETH', 
        'price': 2800 + random.nextInt(500),
        'change': (random.nextDouble() - 0.5) * 8,
      },
      {
        'name': 'Ripple',
        'symbol': 'XRP',
        'price': 0.5 + random.nextDouble() * 0.3,
        'change': (random.nextDouble() - 0.5) * 15,
      },
    ];
  }

  List<Map<String, dynamic>> _getSimulatedNews() {
    final news = [
      {
        'title': '새로운 기술 트렌드 발표',
        'source': 'TechNews',
        'publishedAt': DateTime.now().toIso8601String(),
      },
      {
        'title': '경제 지표 상승세 지속',
        'source': 'Economic Times',
        'publishedAt': DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
      },
      {
        'title': '환경 보호 정책 새로운 방향',
        'source': 'Environmental News',
        'publishedAt': DateTime.now().subtract(const Duration(hours: 4)).toIso8601String(),
      },
      {
        'title': '스포츠 경기 결과 발표',
        'source': 'Sports Daily',
        'publishedAt': DateTime.now().subtract(const Duration(hours: 6)).toIso8601String(),
      },
    ];
    
    news.shuffle();
    return news.take(3).toList();
  }

  /// 모든 대시보드 데이터를 JSON으로 반환
  Future<String> getDashboardDataJson() async {
    final weather = await getWeatherData();
    final news = await getNewsData();
    final todos = getTodoList();

    final data = {
      'weather': weather,
      'news': news,
      'todos': todos,
      'timestamp': DateTime.now().toIso8601String(),
    };

    return json.encode(data);
  }
}