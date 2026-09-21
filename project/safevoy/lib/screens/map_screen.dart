import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/scam_hotspot.dart';
import '../models/vendor.dart';
import '../services/supabase_service.dart';
import 'vendor_profile_screen.dart';

class MapScreen extends StatefulWidget {
  final Function(int) onNavTap;
  final VoidCallback onVendorTap;
  const MapScreen({super.key, required this.onNavTap, required this.onVendorTap});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  List<ScamHotspot> _hotspots = [];
  List<Vendor> _vendors = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHotspots();
    _loadVendors();
  }

  Future<void> _loadVendors() async {
    try {
      final vendors = await SupabaseService.getVendors();
      setState(() => _vendors = vendors);
    } catch (e) {
      debugPrint('Error loading vendors: $e');
    }
  }

  void _showReportSheet() {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    String severity = 'medium';

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20, right: 20, top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Report a Scam', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameController,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Location name (e.g. Copacabana Beach)',
                      hintStyle: const TextStyle(color: AppColors.textMuted),
                      filled: true,
                      fillColor: AppColors.cardDark,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descController,
                    maxLines: 3,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Describe what happened...',
                      hintStyle: const TextStyle(color: AppColors.textMuted),
                      filled: true,
                      fillColor: AppColors.cardDark,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: ['low', 'medium', 'high'].map((level) {
                      final isSelected = severity == level;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => setSheetState(() => severity = level),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.yellow : AppColors.cardDark,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              level.toUpperCase(),
                              style: TextStyle(color: isSelected ? Colors.black : AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (nameController.text.trim().isEmpty || descController.text.trim().isEmpty) return;

                        await SupabaseService.reportScamHotspot(
                          name: nameController.text.trim(),
                          description: descController.text.trim(),
                          severityLevel: severity,
                        );

                        if (context.mounted) Navigator.pop(context);
                        await _loadHotspots();

                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Scam reported. Thanks for keeping travelers safe!')),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.yellow,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Submit Report', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _loadHotspots() async {
    try {
      final hotspots = await SupabaseService.getScamHotspots();
      setState(() {
        _hotspots = hotspots;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      debugPrint('Error loading hotspots: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(),
              _buildHeader(),
              _buildSearchBar(),
              const SizedBox(height: 12),
              _buildMapView(context),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(children: [
                  _buildActiveAlertsCard(),
                  const SizedBox(height: 12),
                  _buildSafeRoutingCard(),
                  const SizedBox(height: 12),
                  _buildLocalIntelCard(),
                  const SizedBox(height: 12),
                  _buildHotspotsList(),
                  const SizedBox(height: 24),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(children: [
            Container(width: 26, height: 26, decoration: BoxDecoration(color: AppColors.yellow, borderRadius: BorderRadius.circular(6)), child: const Icon(Icons.shield, color: Colors.black, size: 14)),
            const SizedBox(width: 8),
            const Text('SafeVoy', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
          ]),
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.border), color: const Color(0xFF1E3A2A)),
            child: ClipOval(child: Container(color: const Color(0xFF2A5A3A), child: const Icon(Icons.person, color: AppColors.green, size: 20))),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Rio de Janeiro Scam\nMap', style: TextStyle(color: AppColors.textPrimary, fontSize: 28, fontWeight: FontWeight.w800, height: 1.2, letterSpacing: -0.5)),
        const SizedBox(height: 8),
        Row(children: const [
          Icon(Icons.location_on_outlined, color: AppColors.textMuted, size: 14),
          SizedBox(width: 4),
          Text('Real-time safety intelligence for\nCopacabana, Ipanema & Lapa.', style: TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.4)),
        ]),
        const SizedBox(height: 16),
      ]),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border, width: 0.5)),
        child: Row(children: const [
          Icon(Icons.search, color: AppColors.textMuted, size: 18),
          SizedBox(width: 10),
          Text('Find safe paths in Rio...', style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
        ]),
      ),
    );
  }

List<Widget> _buildVendorPins(BuildContext context) {
    return _vendors.asMap().entries.map((entry) {
      final vendor = entry.value;

      final top = 30.0 + ((vendor.latitude.abs() * 1000) % 200);
      final left = 20.0 + ((vendor.longitude.abs() * 1000) % 280);

      return Positioned(
        top: top,
        left: left,
        child: GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => VendorProfileScreen(vendorId: vendor.id)),
          ),
          child: _MapPin(isDanger: false, label: vendor.name),
        ),
      );
    }).toList();
  }

  Widget _buildMapView(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            // Map background
            Container(
              height: 280,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF3A2A1A), Color(0xFF2A1A2A), Color(0xFF1A2A1A)],
                ),
              ),
            ),
            // Grid lines simulating map
            Positioned.fill(
              child: CustomPaint(painter: _MapGridPainter()),
            ),
            // Real vendor pins from Supabase
            ..._buildVendorPins(context),
            // Keep a danger pin for now
            const Positioned(
              top: 80, left: 80,
              child: _MapPin(isDanger: true, label: 'Scam Zone'),
            ),
            // Map controls
            Positioned(
              top: 12, right: 12,
              child: Column(children: [
                _mapControl(Icons.add),
                const SizedBox(height: 6),
                _mapControl(Icons.remove),
                const SizedBox(height: 6),
                _mapControl(Icons.my_location),
                const SizedBox(height: 6),
                _mapControl(Icons.sports_soccer, active: true),
              ]),
            ),
            // Report button
            Positioned(
              bottom: 14, left: 0, right: 0,
              child: Center(
                child: GestureDetector(
                  onTap: () {
                    debugPrint('TAPPED');
                    _showReportSheet();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(color: AppColors.yellow, borderRadius: BorderRadius.circular(30)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: const [
                      Icon(Icons.shield_outlined, color: Colors.black, size: 16),
                      SizedBox(width: 8),
                      Text('Report Scam', style: TextStyle(color: Colors.black, fontSize: 14, fontWeight: FontWeight.w700)),
                    ]),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHotspotsList() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: CircularProgressIndicator(color: AppColors.yellow)),
      );
    }

    if (_hotspots.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Text('No scam reports found.', style: TextStyle(color: AppColors.textMuted)),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Text(
            'Reported Scam Zones',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 17, fontWeight: FontWeight.w700),
          ),
        ),
        ..._hotspots.map((hotspot) => _hotspotCard(hotspot)),
      ],
    );
  }

  Widget _hotspotCard(ScamHotspot hotspot) {
    final isHigh = hotspot.severityLevel == 'high';
    final color = isHigh ? AppColors.red : AppColors.yellow;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.warning_amber_rounded, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(hotspot.name, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w700)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)),
                      child: Text(hotspot.severityLevel.toUpperCase(), style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(hotspot.description, style: const TextStyle(color: AppColors.textMuted, fontSize: 12, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _mapControl(IconData icon, {bool active = false}) {
    return Container(
      width: 36, height: 36,
      decoration: BoxDecoration(
        color: active ? AppColors.yellow : const Color(0xFF1E2A1E),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Icon(icon, color: active ? Colors.black : AppColors.textPrimary, size: 18),
    );
  }

  Widget _buildActiveAlertsCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border, width: 0.5)),
      child: Row(
        children: [
          Container(width: 44, height: 44, decoration: BoxDecoration(color: const Color(0xFF2A2010), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.campaign_outlined, color: AppColors.yellow, size: 22)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
            Text('Active Alerts', style: TextStyle(color: AppColors.textPrimary, fontSize: 17, fontWeight: FontWeight.w700)),
            SizedBox(height: 4),
            Text('12 reports in the last hour near your location.', style: TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.4)),
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: AppColors.red, borderRadius: BorderRadius.circular(6)),
            child: const Text('LIVE', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
          ),
        ],
      ),
    );
  }

  Widget _buildSafeRoutingCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.darkGreen,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1A5A3A), width: 0.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(width: 36, height: 36, decoration: BoxDecoration(color: const Color(0xFF0A3A28), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.route, color: AppColors.green, size: 20)),
              const SizedBox(height: 12),
              const Text('Safe Routing', style: TextStyle(color: AppColors.textPrimary, fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              const Text('Rio is currently 85% safe on main tourist corridors.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4)),
              const SizedBox(height: 12),
              Row(children: const [
                Text('View routes', style: TextStyle(color: AppColors.yellow, fontSize: 13, fontWeight: FontWeight.w600)),
                SizedBox(width: 4),
                Icon(Icons.arrow_forward, color: AppColors.yellow, size: 14),
              ]),
            ]),
          ),
          const Opacity(
            opacity: 0.15,
            child: Icon(Icons.route, color: AppColors.green, size: 80),
          ),
        ],
      ),
    );
  }

  Widget _buildLocalIntelCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border, width: 0.5)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 40, height: 40, decoration: BoxDecoration(color: const Color(0xFF1A2A3A), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.groups_outlined, color: Color(0xFF60A5FA), size: 22)),
        const SizedBox(height: 12),
        const Text('Local Intel', style: TextStyle(color: AppColors.textPrimary, fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Row(children: [
          ...[0xFF4ADE80, 0xFF60A5FA, 0xFFFBBF24].map((color) => Container(
            width: 28, height: 28,
            margin: const EdgeInsets.only(right: 4),
            decoration: BoxDecoration(shape: BoxShape.circle, color: Color(color).withValues(alpha: 0.3), border: Border.all(color: Color(color).withValues(alpha: 0.5))),
            child: Icon(Icons.person, color: Color(color), size: 14),
          )),
          Container(
            width: 28, height: 28,
            decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.card, border: Border.all(color: AppColors.border)),
            child: const Center(child: Text('+4k', style: TextStyle(color: AppColors.textMuted, fontSize: 8, fontWeight: FontWeight.w600))),
          ),
          const SizedBox(width: 10),
          const Text('4,281 local guides monitoring\nthe city right now.', style: TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.4)),
        ]),
      ]),
    );
  }
}

class _MapPin extends StatelessWidget {
  final bool isDanger;
  final String label;
  const _MapPin({required this.isDanger, required this.label});

  @override
  Widget build(BuildContext context) {
    final color = isDanger ? AppColors.red : AppColors.green;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: 32, height: 32,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: 0.2), border: Border.all(color: color, width: 1.5)),
        child: Icon(isDanger ? Icons.warning_amber_rounded : Icons.sports_soccer, color: color, size: 16),
      ),
    ]);
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 40) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}