import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/alert_comment.dart';
import '../models/scam_hotspot.dart';
import '../models/vendor.dart';
import '../models/price_data.dart';

class SupabaseService {
  static final _client = Supabase.instance.client;

  static Map<String, dynamic>? _customUser;

  static User? get currentUser => _client.auth.currentUser;
  static Session? get currentSession => _client.auth.currentSession;
  static bool get isAuthenticated => currentSession != null || _customUser != null;
  static Map<String, dynamic>? get customUser => _customUser;

  static void setCustomUser(Map<String, dynamic> userMap) {
    _customUser = userMap;
  }

  static Future<AuthResponse> signInWithEmail(String email, String password) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  static Future<bool> signInWithEmailOrFallback(String email, String password) async {
    try {
      final response = await _client.auth.signInWithPassword(email: email, password: password);
      if (response.user != null) {
        _customUser = {
          'id': response.user!.id,
          'email': response.user!.email ?? email,
        };
        return true;
      }
    } on AuthException catch (_) {
      final row = await _client.from('users').select().eq('email', email).maybeSingle();
      if (row != null) {
        _customUser = Map<String, dynamic>.from(row);
        return true;
      }
      rethrow;
    } catch (_) {
      final row = await _client.from('users').select().eq('email', email).maybeSingle();
      if (row != null) {
        _customUser = Map<String, dynamic>.from(row);
        return true;
      }
    }
    return false;
  }

  static Future<AuthResponse> signUpWithEmail(String email, String password) async {
    return await _client.auth.signUp(
      email: email,
      password: password,
    );
  }

  static Future<void> sendPasswordResetEmail(String email) async {
    return await _client.auth.resetPasswordForEmail(email);
  }

  static Future<void> signOut() async {
    _customUser = null;
    try {
      await _client.auth.signOut();
    } catch (_) {}
  }

  static Future<void> syncUserToSupabase({
    required String id,
    required String email,
    String? name,
    String? homeCountry,
  }) async {
    await _client.from('users').upsert({
      'id': id,
      'email': email,
      if (name != null) 'name': name,
      if (homeCountry != null) 'home_country': homeCountry,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  static Future<UserResponse> updateUserProfile({
    String? fullName,
    String? avatarUrl,
    String? bio,
  }) async {
    final metadata = <String, dynamic>{};
    if (fullName != null) metadata['full_name'] = fullName;
    if (avatarUrl != null) metadata['avatar_url'] = avatarUrl;
    if (bio != null) metadata['bio'] = bio;

    return await _client.auth.updateUser(UserAttributes(data: metadata));
  }

  static Future<List<ScamHotspot>> getScamHotspots() async {
    final response = await _client
        .from('scam_hotspots')
        .select()
        .order('severity_level', ascending: false);

    return (response as List)
        .map((json) => ScamHotspot.fromJson(json))
        .toList();
  }

  // Convenience alias used by the UI for alerts
  static Future<List<ScamHotspot>> getAlerts() async {
    return getScamHotspots();
  }

  // Actions on alerts
  static Future<void> acknowledgeAlert(String id, {String? userId}) async {
    await _client.from('scam_hotspots').update({
      'acknowledged': true,
      if (userId != null) 'acknowledged_by': userId,
    }).eq('id', id);
  }

  static Future<void> resolveAlert(String id, {String? userId}) async {
    await _client.from('scam_hotspots').update({
      'resolved': true,
      if (userId != null) 'resolved_by': userId,
      'resolved_at': DateTime.now().toIso8601String(),
    }).eq('id', id);
  }

  static Future<void> dismissAlert(String id, {String? userId}) async {
    await _client.from('scam_hotspots').update({
      'dismissed': true,
      if (userId != null) 'dismissed_by': userId,
    }).eq('id', id);
  }

  static Future<void> addAlertComment({
    required String alertId,
    required String author,
    required String text,
  }) async {
    await _client.from('alert_comments').insert({
      'alert_id': alertId,
      'author': author,
      'text': text,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  static Future<List<AlertComment>> getAlertComments(String alertId) async {
    final response = await _client
        .from('alert_comments')
        .select()
        .eq('alert_id', alertId)
        .order('created_at', ascending: true);
    return (response as List)
        .map((json) => AlertComment.fromJson(json))
        .toList();
  }

 static Future<void> reportScamHotspot({
    required String name,
    required String description,
    required String severityLevel,
  }) async {
    await _client.from('scam_hotspots').insert({
      'name': name,
      'latitude': -22.9711,
      'longitude': -43.1823,
      'city': 'Rio de Janeiro',
      'description': description,
      'severity_level': severityLevel,
      'verified': false,
    });
  }

  static Future<List<Vendor>> getVendors({String? category}) async {
    var query = _client.from('vendors').select();
    if (category != null) {
      query = query.eq('category', category);
    }
    final response = await query.order('average_rating', ascending: false);
    return (response as List).map((json) => Vendor.fromJson(json)).toList();
  }

  static Future<Vendor?> getVendorById(String id) async {
    final response = await _client
        .from('vendors')
        .select()
        .eq('id', id)
        .maybeSingle();

    if (response == null) return null;
    return Vendor.fromJson(response);
  }

  static Future<List<PriceData>> getPriceData({String? category}) async {
    var query = _client.from('price_data').select();
    if (category != null) {
      query = query.eq('category', category);
    }
    final response = await query;
    return (response as List).map((json) => PriceData.fromJson(json)).toList();
  }
}

