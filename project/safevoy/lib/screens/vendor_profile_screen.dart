import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/vendor.dart';
import '../models/price_data.dart';
import '../services/supabase_service.dart';

class VendorProfileScreen extends StatefulWidget {
  final String? vendorId;
  const VendorProfileScreen({super.key, this.vendorId});

  @override
  State<VendorProfileScreen> createState() => _VendorProfileScreenState();
}

class _VendorProfileScreenState extends State<VendorProfileScreen> {
  Vendor? _vendor;
  PriceData? _priceData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadVendorData();
  }

  Future<void> _loadVendorData() async {
    try {
      Vendor? vendor;
      if (widget.vendorId != null) {
        vendor = await SupabaseService.getVendorById(widget.vendorId!);
      }
      if (vendor == null) {
        final vendors = await SupabaseService.getVendors();
        if (vendors.isNotEmpty) {
          vendor = vendors.first;
        }
      }

      if (vendor != null) {
        final prices = await SupabaseService.getPriceData(category: vendor.category);
        setState(() {
          _vendor = vendor;
          _priceData = prices.isNotEmpty ? prices.first : null;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint('Error loading vendor: $e');
      setState(() => _isLoading = false);
    }
  }

  void _showReportSheet() {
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
                  Text('Report Issue: $_name', style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: descController,
                    maxLines: 3,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Describe the issue (overcharging, scam, etc.)...',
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
                        if (descController.text.trim().isEmpty) return;

                        await SupabaseService.reportScamHotspot(
                          name: _name,
                          description: descController.text.trim(),
                          severityLevel: severity,
                        );

                        if (context.mounted) Navigator.pop(context);

                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Report submitted. Thanks for keeping travelers safe!')),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.red,
                        foregroundColor: Colors.white,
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

  // Fallback values when no vendor data exists in Supabase yet
  String get _name => _vendor?.name ?? 'Barraca do Sr. Ricardo';
  String get _city => _vendor?.city ?? 'Copacabana, Rio de Janeiro';
  String get _rating => _vendor != null ? '${_vendor!.averageRating.toStringAsFixed(1)} ★' : '4.9 ★';
  String get _reviews => _vendor != null ? '${_vendor!.totalReviews}+' : '850+';
  String get _priceRange => _priceData != null
      ? 'R\$ ${_priceData!.minFairPrice.toStringAsFixed(0)} – ${_priceData!.maxFairPrice.toStringAsFixed(0)}'
      : 'R\$ 10 – 15';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.yellow))
            : Column(
                children: [
                  _buildTopBar(context),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          _buildHeroSection(),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(children: [
                              const SizedBox(height: 16),
                              _buildGoThereButton(),
                              const SizedBox(height: 16),
                              _buildStatsRow(),
                              const SizedBox(height: 16),
                              _buildAboutSection(),
                              const SizedBox(height: 16),
                              _buildCommunityFeedback(),
                              const SizedBox(height: 16),
                              _buildMarketEtiquette(),
                              const SizedBox(height: 16),
                              _buildReportSection(),
                              const SizedBox(height: 24),
                            ]),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(width: 36, height: 36, decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)), child: const Icon(Icons.arrow_back, color: AppColors.textPrimary, size: 18)),
        ),
        const SizedBox(width: 12),
        Row(children: [
          Container(width: 24, height: 24, decoration: BoxDecoration(color: AppColors.yellow, borderRadius: BorderRadius.circular(5)), child: const Icon(Icons.shield, color: Colors.black, size: 13)),
          const SizedBox(width: 6),
          const Text('SafeVoy', style: TextStyle(color: AppColors.textPrimary, fontSize: 17, fontWeight: FontWeight.w700)),
        ]),
      ]),
    );
  }

  Widget _buildHeroSection() {
    return Stack(
      children: [
        Container(
          height: 220,
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF2A1A0A), Color(0xFF3A2A10), Color(0xFF1A2A1A)]),
          ),
          child: const Center(child: Icon(Icons.store, color: Color(0xFF4A3A1A), size: 80)),
        ),
        Positioned.fill(child: Container(decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0xEE000000)])))),
        Positioned(
          top: 12, left: 12,
          child: Row(children: [
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: AppColors.green, borderRadius: BorderRadius.circular(6)), child: const Text('VERIFIED SAFE', style: TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.5))),
            const SizedBox(width: 8),
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(6), border: Border.all(color: AppColors.border)), child: const Text('COPACABANA MARKET', style: TextStyle(color: AppColors.textSecondary, fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.5))),
          ]),
        ),
        Positioned(
          bottom: 16, left: 16,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_name, style: const TextStyle(color: AppColors.textPrimary, fontSize: 26, fontWeight: FontWeight.w800, height: 1.2)),
            const SizedBox(height: 6),
            Row(children: [
              const Icon(Icons.location_on, color: AppColors.textMuted, size: 13),
              const SizedBox(width: 4),
              Text(_city, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ]),
          ]),
        ),
      ],
    );
  }

  Widget _buildGoThereButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: () {},
        icon: const Icon(Icons.near_me, color: Colors.black, size: 18),
        label: const Text('Go There', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w700, fontSize: 15)),
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.yellow, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(children: [
      Expanded(child: _statCard(_rating, 'COMMUNITY RATING', AppColors.yellow)),
      const SizedBox(width: 12),
      Expanded(child: _statCard(_priceRange, 'FAIR PRICE RANGE', AppColors.textPrimary)),
    ]);
  }

  Widget _statCard(String value, String label, Color valueColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border, width: 0.5)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: TextStyle(color: valueColor, fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
      ]),
    );
  }

  Widget _buildAboutSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border, width: 0.5)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('About this Vendor', style: TextStyle(color: AppColors.textPrimary, fontSize: 17, fontWeight: FontWeight.w700)),
          Row(children: [
            _infoBadge(_reviews, 'VERIFIED SALES'),
            const SizedBox(width: 8),
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5), decoration: BoxDecoration(color: AppColors.darkGreen, borderRadius: BorderRadius.circular(8)), child: Row(children: const [
              Icon(Icons.shield_outlined, color: AppColors.green, size: 12),
              SizedBox(width: 4),
              Text('Scam-Free', style: TextStyle(color: AppColors.green, fontSize: 11, fontWeight: FontWeight.w600)),
            ])),
          ]),
        ]),
        const SizedBox(height: 12),
        const Text("Ricardo has been serving the Copacabana community for over 20 years. He specializes in hand-harvested fruit from the North, bringing fresh Açaí pulp and Cupuaçu directly from Pará. Known for his honesty and \"Preço Justo\" (Fair Price), he is a favorite among locals and savvy travelers alike.", style: TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.6)),
        const SizedBox(height: 14),
        Wrap(spacing: 8, runSpacing: 8, children: [
          _chip(Icons.translate, 'Portuguese & English'),
          _chip(Icons.credit_card, 'Pix & Card Accepted'),
        ]),
      ]),
    );
  }

  Widget _infoBadge(String val, String label) {
    return Column(children: [
      Text(val, style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w800)),
      Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 9, letterSpacing: 0.4)),
    ]);
  }

  Widget _chip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: const Color(0xFF252A25), borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.border, width: 0.5)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: AppColors.textMuted, size: 12),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      ]),
    );
  }

  Widget _buildCommunityFeedback() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border, width: 0.5)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Community\nFeedback', style: TextStyle(color: AppColors.textPrimary, fontSize: 17, fontWeight: FontWeight.w700, height: 1.2)),
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: const Color(0xFF252A25), borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.border)), child: const Text('Write a\nReview', style: TextStyle(color: AppColors.textMuted, fontSize: 10, height: 1.3), textAlign: TextAlign.center)),
        ]),
        const SizedBox(height: 16),
        _reviewItem('Elena S.', '2 days ago', 'The Açaí bowl here is incredible. No "tourist tax" added, exactly the price SafeVoy predicted. Ricardo is super friendly!'),
        const SizedBox(height: 12),
        _reviewItem('Marcus L.', '1 week ago', 'Trustworthy guy. He even helped me with my Portuguese pronunciation while I waited. Definitely coming back.'),
      ]),
    );
  }

  Widget _reviewItem(String name, String time, String text) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: 36, height: 36, decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.darkGreen), child: Center(child: Text(name[0], style: const TextStyle(color: AppColors.green, fontWeight: FontWeight.w700, fontSize: 14)))),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(name, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(width: 6),
          Text('· $time', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
        ]),
        const SizedBox(height: 3),
        Row(children: List.generate(5, (i) => const Icon(Icons.star, color: AppColors.yellow, size: 12))),
        const SizedBox(height: 5),
        Text(text, style: const TextStyle(color: AppColors.textMuted, fontSize: 12, height: 1.5)),
      ])),
    ]);
  }

  Widget _buildMarketEtiquette() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.darkGreen, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF1A5A3A), width: 0.5)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: const [
          Icon(Icons.menu_book_outlined, color: AppColors.green, size: 20),
          SizedBox(width: 10),
          Text('Market Etiquette', style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 14),
        _etiquetteItem('"Bom Dia" First', 'Always greet the vendor before asking for prices. It shows respect and builds rapport.'),
        _etiquetteItem('Ask for a "Chorinho"', 'If you buy multiple items, ask for a small extra. It\'s a local tradition!'),
        _etiquetteItem('The "Joinha" 👍', 'Thumbs-up is the universal sign for "okay" or "thanks." Use it often!'),
      ]),
    );
  }

  Widget _etiquetteItem(String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(padding: EdgeInsets.only(top: 2), child: Icon(Icons.check_circle, color: AppColors.green, size: 16)),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('"$title"', style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(desc, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.4)),
        ])),
      ]),
    );
  }

  Widget _buildReportSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border, width: 0.5)),
      child: Column(children: [
        const Text('Help the community?', style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        const Text('Spotted a price change or a suspicious vendor? Your report keeps everyone safe.', style: TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.5), textAlign: TextAlign.center),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 46,
          child: ElevatedButton(
            onPressed: _showReportSheet,
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.red, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text('Report Issue', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          ),
        ),
      ]),
    );
  }
}