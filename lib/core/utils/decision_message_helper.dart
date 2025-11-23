import 'package:flutter/material.dart';
import '../../data/models/decision.dart';
import '../constants/app_constants.dart';

class DecisionMessageHelper {
  /// Get a descriptive message based on the combination of decisions
  static String getMessageForDecisionStatus(
    Decision? myDecision,
    Decision? partnerDecision,
  ) {
    // No decisions yet
    if (myDecision == null && partnerDecision == null) {
      return 'Belum ada keputusan yang dibuat. Luangkan waktu untuk refleksi dan diskusi.';
    }

    // Only I made a decision
    if (myDecision != null && partnerDecision == null) {
      return 'Anda telah membuat keputusan. Menunggu partner untuk membuat keputusan mereka.';
    }

    // Only partner made a decision
    if (myDecision == null && partnerDecision != null) {
      return 'Partner Anda telah membuat keputusan. Luangkan waktu untuk refleksi dan buat keputusan Anda.';
    }

    // Both made decisions - analyze combination
    final myStatus = myDecision!.status;
    final partnerStatus = partnerDecision!.status;

    // Both continue
    if (myStatus == AppConstants.decisionContinue &&
        partnerStatus == AppConstants.decisionContinue) {
      return 'Kedua pihak telah memutuskan untuk melanjutkan proses taaruf.';
    }

    // Both stop
    if (myStatus == AppConstants.decisionStop &&
        partnerStatus == AppConstants.decisionStop) {
      return 'Kedua pihak telah memutuskan untuk menghentikan proses taaruf.';
    }

    // Both in progress
    if (myStatus == AppConstants.decisionInProgress &&
        partnerStatus == AppConstants.decisionInProgress) {
      return 'Kedua pihak masih dalam proses pertimbangan.';
    }

    // One continues, one stops
    if ((myStatus == AppConstants.decisionContinue &&
            partnerStatus == AppConstants.decisionStop) ||
        (myStatus == AppConstants.decisionStop &&
            partnerStatus == AppConstants.decisionContinue)) {
      return 'Terdapat perbedaan dalam keputusan antara kedua pihak.';
    }

    // One stops, one in progress
    if ((myStatus == AppConstants.decisionStop &&
            partnerStatus == AppConstants.decisionInProgress) ||
        (myStatus == AppConstants.decisionInProgress &&
            partnerStatus == AppConstants.decisionStop)) {
      if (myStatus == AppConstants.decisionStop) {
        return 'Anda telah memutuskan untuk berhenti. Partner masih dalam proses pertimbangan.';
      } else {
        return 'Partner Anda telah memutuskan untuk berhenti. Anda masih dalam proses pertimbangan.';
      }
    }

    // One continues, one in progress
    if ((myStatus == AppConstants.decisionContinue &&
            partnerStatus == AppConstants.decisionInProgress) ||
        (myStatus == AppConstants.decisionInProgress &&
            partnerStatus == AppConstants.decisionContinue)) {
      if (myStatus == AppConstants.decisionContinue) {
        return 'Anda telah memutuskan untuk melanjutkan. Partner masih dalam proses pertimbangan.';
      } else {
        return 'Partner Anda telah memutuskan untuk melanjutkan. Anda masih dalam proses pertimbangan.';
      }
    }

    return 'Status keputusan sedang dipertimbangkan.';
  }

  /// Get actionable advice based on the combination of decisions
  static String getActionableAdvice(
    Decision? myDecision,
    Decision? partnerDecision,
  ) {
    // No decisions yet
    if (myDecision == null && partnerDecision == null) {
      return 'Mulai dengan refleksi pribadi dan diskusi dengan partner tentang perjalanan taaruf sejauh ini.';
    }

    // Only I made a decision
    if (myDecision != null && partnerDecision == null) {
      if (myDecision.status == AppConstants.decisionStop) {
        return 'Komunikasikan keputusan Anda dengan jelas dan hormati waktu partner untuk memproses.';
      }
      return 'Berikan ruang untuk partner membuat keputusan tanpa tekanan.';
    }

    // Only partner made a decision
    if (myDecision == null && partnerDecision != null) {
      if (partnerDecision.status == AppConstants.decisionStop) {
        return 'Partner Anda telah memutuskan untuk berhenti. Hormati keputusan mereka dan luangkan waktu untuk refleksi. Pertimbangkan untuk berkomunikasi dengan baik tentang keputusan ini.';
      }
      return 'Partner sudah membuat keputusan. Luangkan waktu untuk refleksi dan buat keputusan Anda sendiri.';
    }

    // Both made decisions - analyze combination
    final myStatus = myDecision!.status;
    final partnerStatus = partnerDecision!.status;

    // Both continue
    if (myStatus == AppConstants.decisionContinue &&
        partnerStatus == AppConstants.decisionContinue) {
      return 'Kedua pihak telah memutuskan untuk melanjutkan. Pertimbangkan untuk membahas langkah selanjutnya dalam proses taaruf dan rencana ke depan.';
    }

    // Both stop
    if (myStatus == AppConstants.decisionStop &&
        partnerStatus == AppConstants.decisionStop) {
      return 'Kedua pihak telah memutuskan untuk menghentikan proses. Pastikan komunikasi penutupan dilakukan dengan baik dan saling menghormati.';
    }

    // Both in progress
    if (myStatus == AppConstants.decisionInProgress &&
        partnerStatus == AppConstants.decisionInProgress) {
      return 'Proses taaruf masih berlangsung. Lanjutkan diskusi dan refleksi untuk mencapai keputusan yang tepat.';
    }

    // One continues, one stops
    if ((myStatus == AppConstants.decisionContinue &&
            partnerStatus == AppConstants.decisionStop) ||
        (myStatus == AppConstants.decisionStop &&
            partnerStatus == AppConstants.decisionContinue)) {
      return 'Terdapat perbedaan dalam keputusan. Penting untuk berkomunikasi dengan terbuka dan saling menghormati pilihan masing-masing. Pertimbangkan untuk melakukan percakapan yang jujur tentang perasaan dan harapan masing-masing.';
    }

    // One stops, one in progress
    if ((myStatus == AppConstants.decisionStop &&
            partnerStatus == AppConstants.decisionInProgress) ||
        (myStatus == AppConstants.decisionInProgress &&
            partnerStatus == AppConstants.decisionStop)) {
      if (myStatus == AppConstants.decisionStop) {
        return 'Komunikasikan keputusan Anda dengan jelas dan berikan ruang untuk partner memproses. Hormati waktu yang mereka butuhkan.';
      } else {
        return 'Partner Anda telah memutuskan untuk berhenti. Hormati keputusan mereka dan luangkan waktu untuk refleksi sebelum membuat keputusan Anda.';
      }
    }

    // One continues, one in progress
    if ((myStatus == AppConstants.decisionContinue &&
            partnerStatus == AppConstants.decisionInProgress) ||
        (myStatus == AppConstants.decisionInProgress &&
            partnerStatus == AppConstants.decisionContinue)) {
      return 'Lanjutkan diskusi terbuka tentang harapan dan perasaan masing-masing untuk mencapai kejelasan bersama.';
    }

    return 'Komunikasi terbuka dan saling menghormati adalah kunci dalam situasi ini.';
  }

  /// Get a simplified status combination string
  static String getStatusCombination(
    Decision? myDecision,
    Decision? partnerDecision,
  ) {
    final myStatus = myDecision?.status ?? 'none';
    final partnerStatus = partnerDecision?.status ?? 'none';

    if (myStatus == 'none' && partnerStatus == 'none') {
      return 'none-none';
    }
    if (myStatus == 'none') {
      return 'none-$partnerStatus';
    }
    if (partnerStatus == 'none') {
      return '$myStatus-none';
    }

    return '$myStatus-$partnerStatus';
  }

  /// Get the status label in Indonesian
  static String getStatusLabel(String status) {
    switch (status) {
      case AppConstants.decisionInProgress:
        return 'Dalam Proses';
      case AppConstants.decisionContinue:
        return 'Lanjut';
      case AppConstants.decisionStop:
        return 'Berhenti';
      default:
        return 'Tidak Diketahui';
    }
  }

  /// Get the color for a specific decision status
  static Color getStatusColor(String status) {
    switch (status) {
      case AppConstants.decisionInProgress:
        return Colors.orange;
      case AppConstants.decisionContinue:
        return Colors.green;
      case AppConstants.decisionStop:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

