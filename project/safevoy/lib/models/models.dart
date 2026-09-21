import 'package:flutter/material.dart';

class Vendor {
  final String name;
  final String category;
  final String emoji;
  final double rating;
  final String location;
  final String hours;
  final String languages;
  final String payment;
  final int trustedCount;
  final List<Review> reviews;

  Vendor({
    required this.name,
    required this.category,
    required this.emoji,
    required this.rating,
    required this.location,
    required this.hours,
    required this.languages,
    required this.payment,
    required this.trustedCount,
    required this.reviews,
  });
}

class Review {
  final String author;
  final double rating;
  final String text;
  final String date;

  Review({
    required this.author,
    required this.rating,
    required this.text,
    required this.date,
  });
}

class TranslationItem {
  final String portuguese;
  final String english;
  final String emoji;

  TranslationItem({
    required this.portuguese,
    required this.english,
    required this.emoji,
  });
}

class PriceAlert {
  final String item;
  final String normalPrice;
  final String alertedPrice;
  final String location;
  final AlertSeverity severity;

  PriceAlert({
    required this.item,
    required this.normalPrice,
    required this.alertedPrice,
    required this.location,
    required this.severity,
  });

  Color get severityColor {
    switch (severity) {
      case AlertSeverity.low:
        return const Color(0xFF6B5B00);
      case AlertSeverity.medium:
        return const Color(0xFFFF9800);
      case AlertSeverity.high:
        return const Color(0xFFFF6F00);
      case AlertSeverity.critical:
        return const Color(0xFFba1a1a);
    }
  }

  String get severityLabel {
    switch (severity) {
      case AlertSeverity.low:
        return 'Low';
      case AlertSeverity.medium:
        return 'Medium';
      case AlertSeverity.high:
        return 'High';
      case AlertSeverity.critical:
        return 'Critical';
    }
  }
}

enum AlertSeverity { low, medium, high, critical }

class LearningModule {
  final int id;
  final String title;
  final String description;
  final String icon;
  final double progress;
  final int lessons;
  final int completed;
  final List<String> topics;

  LearningModule({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.progress,
    required this.lessons,
    required this.completed,
    required this.topics,
  });
}

class ScamLocation {
  final String area;
  final String emoji;
  final RiskLevel riskLevel;
  final int scamsCount;
  final List<String> commonScams;
  final String tips;

  ScamLocation({
    required this.area,
    required this.emoji,
    required this.riskLevel,
    required this.scamsCount,
    required this.commonScams,
    required this.tips,
  });

  Color get riskColor {
    switch (riskLevel) {
      case RiskLevel.low:
        return const Color(0xFF1a7a53);
      case RiskLevel.medium:
        return const Color(0xFFFF9800);
      case RiskLevel.high:
        return const Color(0xFFba1a1a);
    }
  }

  String get riskLabel {
    switch (riskLevel) {
      case RiskLevel.low:
        return 'Low Risk';
      case RiskLevel.medium:
        return 'Medium Risk';
      case RiskLevel.high:
        return 'High Risk';
    }
  }

  Color get riskBgColor {
    switch (riskLevel) {
      case RiskLevel.low:
        return const Color(0xFFE8F5E9);
      case RiskLevel.medium:
        return const Color(0xFFFFF3E0);
      case RiskLevel.high:
        return const Color(0xFFFFEBEE);
    }
  }
}

enum RiskLevel { low, medium, high }
