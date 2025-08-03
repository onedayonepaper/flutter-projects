import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _autoUpdate = true;
  bool _darkMode = true;
  bool _powerSavingMode = true; // 24시간 운영 모드
  double _updateInterval = 30.0; // 기본값을 30초로 변경 (배터리 절약)
  String _selectedCity = '서울';
  
  final List<String> _cities = [
    '서울', '부산', '대구', '인천', '광주', '대전', '울산'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'NowBoard 설정',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1e3c72),
              Color(0xFF2a5298),
            ],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _buildSectionTitle('일반 설정'),
            _buildSettingCard(
              child: Column(
                children: [
                  _buildSwitchTile(
                    title: '자동 업데이트',
                    subtitle: '실시간으로 데이터를 업데이트합니다',
                    value: _autoUpdate,
                    onChanged: (value) {
                      setState(() {
                        _autoUpdate = value;
                      });
                      HapticFeedback.lightImpact();
                    },
                    icon: Icons.refresh,
                  ),
                  const Divider(color: Colors.white24),
                  _buildSwitchTile(
                    title: '다크 모드',
                    subtitle: '어두운 테마를 사용합니다',
                    value: _darkMode,
                    onChanged: (value) {
                      setState(() {
                        _darkMode = value;
                      });
                      HapticFeedback.lightImpact();
                    },
                    icon: Icons.dark_mode,
                  ),
                  const Divider(color: Colors.white24),
                  _buildSwitchTile(
                    title: '24시간 운영 모드',
                    subtitle: '배터리 최적화로 장시간 운영에 적합',
                    value: _powerSavingMode,
                    onChanged: (value) {
                      setState(() {
                        _powerSavingMode = value;
                        // 24시간 모드 활성화 시 업데이트 간격 자동 조정
                        if (value) {
                          _updateInterval = 30.0;
                        } else {
                          _updateInterval = 10.0;
                        }
                      });
                      HapticFeedback.lightImpact();
                    },
                    icon: Icons.power_settings_new,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            _buildSectionTitle('데이터 설정'),
            _buildSettingCard(
              child: Column(
                children: [
                  _buildSliderTile(
                    title: '업데이트 주기',
                    subtitle: '${_updateInterval.round()}초마다 업데이트 ${_powerSavingMode ? "(절전 모드)" : ""}',
                    value: _updateInterval,
                    min: _powerSavingMode ? 30.0 : 5.0, // 24시간 모드에서는 최소 30초
                    max: _powerSavingMode ? 120.0 : 60.0, // 24시간 모드에서는 최대 2분
                    divisions: _powerSavingMode ? 9 : 11,
                    onChanged: (value) {
                      setState(() {
                        _updateInterval = value;
                      });
                    },
                    icon: Icons.timer,
                  ),
                  const Divider(color: Colors.white24),
                  _buildDropdownTile(
                    title: '도시 선택',
                    subtitle: '날씨 정보를 가져올 도시',
                    value: _selectedCity,
                    items: _cities,
                    onChanged: (value) {
                      setState(() {
                        _selectedCity = value!;
                      });
                      HapticFeedback.lightImpact();
                    },
                    icon: Icons.location_city,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            _buildSectionTitle('위젯 설정'),
            _buildSettingCard(
              child: Column(
                children: [
                  _buildActionTile(
                    title: '위젯 순서 변경',
                    subtitle: '대시보드 위젯 배치를 변경합니다',
                    icon: Icons.dashboard_customize,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      _showWidgetOrderDialog();
                    },
                  ),
                  const Divider(color: Colors.white24),
                  _buildActionTile(
                    title: '색상 테마',
                    subtitle: '대시보드 색상을 변경합니다',
                    icon: Icons.palette,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      _showColorThemeDialog();
                    },
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            _buildSectionTitle('정보'),
            _buildSettingCard(
              child: Column(
                children: [
                  _buildInfoTile(
                    title: '앱 버전',
                    subtitle: '1.0.0',
                    icon: Icons.info_outline,
                  ),
                  const Divider(color: Colors.white24),
                  _buildInfoTile(
                    title: '개발자',
                    subtitle: 'NowBoard Team',
                    icon: Icons.person,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildSettingCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: child,
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required IconData icon,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70, size: 24),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.7),
          fontSize: 14,
        ),
      ),
      trailing: Switch.adaptive(
        value: value,
        onChanged: onChanged,
        activeColor: Colors.blue[400],
      ),
    );
  }

  Widget _buildSliderTile({
    required String title,
    required String subtitle,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white70, size: 24),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: Colors.blue[400],
              inactiveTrackColor: Colors.white24,
              thumbColor: Colors.blue[300],
              overlayColor: Colors.blue.withValues(alpha: 0.2),
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownTile({
    required String title,
    required String subtitle,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    required IconData icon,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70, size: 24),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.7),
          fontSize: 14,
        ),
      ),
      trailing: DropdownButton<String>(
        value: value,
        dropdownColor: const Color(0xFF2a5298),
        style: const TextStyle(color: Colors.white),
        underline: Container(),
        icon: const Icon(Icons.arrow_drop_down, color: Colors.white70),
        items: items.map((String item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(item),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildActionTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70, size: 24),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.7),
          fontSize: 14,
        ),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 16),
      onTap: onTap,
    );
  }

  Widget _buildInfoTile({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70, size: 24),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.7),
          fontSize: 14,
        ),
      ),
    );
  }

  void _showWidgetOrderDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2a5298),
        title: const Text(
          '위젯 순서 변경',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          '위젯 순서 변경 기능은 향후 업데이트에서 제공될 예정입니다.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              '확인',
              style: TextStyle(color: Colors.blue[300]),
            ),
          ),
        ],
      ),
    );
  }

  void _showColorThemeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2a5298),
        title: const Text(
          '색상 테마',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          '색상 테마 변경 기능은 향후 업데이트에서 제공될 예정입니다.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              '확인',
              style: TextStyle(color: Colors.blue[300]),
            ),
          ),
        ],
      ),
    );
  }
}