// FILE INI DIHASILKAN dari data yang sama dengan tool/seed/data/*.json.
// Dipakai sebagai cadangan (fallback) bila koleksi Firestore belum diisi
// atau perangkat sedang offline sebelum data pernah dimuat.
import '../models/gamification_models.dart';

/// Tantangan bawaan (Anggota 4).
const List<Challenge> defaultChallenges = [
  Challenge(
    id: 'tiga_hari_rendah',
    title: 'Tiga Hari Rendah Emisi',
    description: 'Catat aktivitas 3 hari berturut-turut dengan emisi harian minimal 10% di bawah target harianmu.',
    durationDays: 3,
    targetReductionPct: 10,
    points: 40,
  ),
  Challenge(
    id: 'lima_hari_sesuai_target',
    title: 'Lima Hari Sesuai Target',
    description: 'Catat aktivitas 5 hari berturut-turut dan jaga emisi harian tidak melebihi target harianmu.',
    durationDays: 5,
    targetReductionPct: 0,
    points: 50,
  ),
  Challenge(
    id: 'seminggu_hemat',
    title: 'Seminggu Hemat Karbon',
    description: 'Catat aktivitas 7 hari berturut-turut dengan emisi harian minimal 20% di bawah target harianmu.',
    durationDays: 7,
    targetReductionPct: 20,
    points: 100,
  ),
  Challenge(
    id: 'dua_minggu_hijau',
    title: 'Dua Minggu Gaya Hidup Hijau',
    description: 'Catat aktivitas 14 hari berturut-turut dengan emisi harian minimal 30% di bawah target harianmu.',
    durationDays: 14,
    targetReductionPct: 30,
    points: 250,
  ),
];

/// Badge bawaan (Anggota 4).
const List<BadgeDef> defaultBadges = [
  BadgeDef(
    id: 'langkah_pertama',
    name: 'Langkah Pertama',
    criteria: 'first_activity',
    icon: '🌱',
    description: 'Mencatat aktivitas pertama.',
  ),
  BadgeDef(
    id: 'pencatat_rajin',
    name: 'Pencatat Rajin',
    criteria: 'activities_10',
    icon: '📒',
    description: 'Mencatat 10 aktivitas.',
  ),
  BadgeDef(
    id: 'hari_hemat',
    name: 'Hari Hemat',
    criteria: 'under_target_day',
    icon: '💚',
    description: 'Satu hari dengan emisi di bawah target.',
  ),
  BadgeDef(
    id: 'konsisten_7',
    name: 'Konsisten 7 Hari',
    criteria: 'streak_7',
    icon: '🔥',
    description: 'Mencatat aktivitas 7 hari berturut-turut.',
  ),
  BadgeDef(
    id: 'penakluk_tantangan',
    name: 'Penakluk Tantangan',
    criteria: 'challenge_1',
    icon: '🏆',
    description: 'Menyelesaikan satu tantangan.',
  ),
  BadgeDef(
    id: 'kolektor_poin',
    name: 'Kolektor Poin',
    criteria: 'points_300',
    icon: '⭐',
    description: 'Mengumpulkan 300 poin.',
  ),
];
