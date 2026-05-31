import 'package:flutter/material.dart';

/// Tixo Design System — Deep Space (viral edition)
///
/// Philosophy: dark indigo-black background lets neon colors explode on screen.
/// Every screenshot looks dramatic, shareable, and unlike any other puzzle game.
///
/// Palette:
///   Background  #120C24  deep indigo-black
///   Card        #1E1535  rich dark purple-blue
///   Cell        #2A1E4A  slightly lighter for empty cells
///   Primary     #FF6B35  brand orange  (matches logo)
///   Accent      #FFD700  electric gold (win highlights, timers)
///   Player X    #FF4560  hot coral-red
///   Player O    #00E5FF  electric cyan
///   Text        #FFF5EC  warm white
abstract class AppColors {
  // ─── Brand Primaries ───────────────────────────────────────────────────────
  static const Color primary = Color(0xFFFF6B35);   // brand orange (logo match)
  static const Color accent  = Color(0xFFFFD700);   // electric gold
  static const Color amber   = Color(0xFFFFD700);   // alias for accent

  // ─── Background & Surface ──────────────────────────────────────────────────
  static const Color bg          = Color(0xFF120C24); // deep indigo-black
  static const Color surface     = Color(0xFF1E1535); // card / modal bg
  static const Color cellEmpty   = Color(0xFF2A1E4A); // empty cell fill
  static const Color cellBorder  = Color(0xFF3D2E6A); // cell border / dividers

  // ─── Player Colours ────────────────────────────────────────────────────────
  static const Color playerX       = Color(0xFFFF4560); // hot coral-red
  static const Color playerXBg     = Color(0xFF3A1220); // dark tint for X bg
  static const Color playerXBorder = Color(0xFFFF4560);

  static const Color playerO       = Color(0xFF00E5FF); // electric cyan
  static const Color playerOBg     = Color(0xFF0A2A38); // dark tint for O bg
  static const Color playerOBorder = Color(0xFF00E5FF);

  // ─── Winning highlight ─────────────────────────────────────────────────────
  static const Color winHighlight = Color(0xFFFFD700); // gold win cells
  static const Color winBg        = Color(0xFF2A2010); // dark gold tint

  // ─── Text ──────────────────────────────────────────────────────────────────
  static const Color textDark   = Color(0xFFFFF5EC); // warm white (primary text)
  static const Color textMid    = Color(0xFFC9A882); // warm mid (secondary text)
  static const Color textLight  = Color(0xFF7A6090); // muted purple-grey
  static const Color textWhite  = Color(0xFFFFFFFF);

  // ─── UI Elements ───────────────────────────────────────────────────────────
  static const Color buttonPrimary   = Color(0xFFFF6B35); // orange CTA
  static const Color buttonSecondary = Color(0xFF2A1E4A); // dark secondary
  static const Color buttonTertiary  = Color(0xFF1E1535); // subtle
  static const Color divider         = Color(0xFF3D2E6A);
  static const Color shadow          = Color(0x55FF6B35); // orange glow shadow

  // ─── Status ────────────────────────────────────────────────────────────────
  static const Color success       = Color(0xFF00E5A0); // neon mint
  static const Color danger        = Color(0xFFFF4560); // hot red
  static const Color timerNormal   = Color(0xFF00E5FF); // cyan
  static const Color timerWarning  = Color(0xFFFF6B35); // orange
  static const Color timerDanger   = Color(0xFFFF4560); // red

  // ─── Tournament Dots ───────────────────────────────────────────────────────
  static const Color dotWon     = Color(0xFFFFD700); // gold win
  static const Color dotLost    = Color(0xFFFF4560); // red loss
  static const Color dotDraw    = Color(0xFF7A6090); // muted draw
  static const Color dotPending = Color(0xFF2A1E4A); // dark pending
}
