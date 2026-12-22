part of 'game_state.dart';

enum AutoPause {
  important(
    'Peristiwa penting',
    'Intrik baru, skandal, tenggat janji faksi, hasil pencalonan, perubahan jabatan, rezim dan suksesi.',
  ),
  dilemmas(
    'Hanya dilema',
    'Waktu terus berjalan saat ada kabar politik. Pantau arahan dan tenggat di peta.',
  ),
  all(
    'Semua kabar politik',
    'Termasuk undangan, tawaran, kongres dan laporan tahunan lain.',
  );

  const AutoPause(this.label, this.description);
  final String label, description;

  bool stopsAt(PauseReason alert) => switch (this) {
    important => alert.important,
    dilemmas => false,
    all => alert.automatic,
  };
}

enum PauseReason {
  start('Kampanye siap'),
  restored('Simpanan dimuat'),
  manual('Waktu dihentikan'),
  panel('Membaca laporan'),
  succession('Pergantian generasi', important: true),
  intrigue('Intrik baru terungkap', important: true),
  scandal('Skandal di pers', important: true),
  deadline('Janji faksi jatuh tempo', important: true),
  regime('Pemerintahan berubah', important: true),
  election('Hasil pencalonan', important: true),
  office('Jabatan berubah', important: true),
  leadership('Ketua partai berganti', important: true),
  motion('Hasil mosi kabinet', important: true),
  report('Perkara intrik selesai'),
  congress('Hasil kongres partai'),
  invitation('Undangan faksi'),
  pledge('Janji faksi berakhir'),
  mandate('Hasil mandat'),
  crown('Pergantian takhta'),
  offer('Tawaran pengurus'),
  ambition('Ambisi tercapai');

  const PauseReason(this.label, {this.important = false});
  final bool important;
  final String label;

  bool get automatic => switch (this) {
    start || restored || manual || panel => false,
    _ => true,
  };
}

/// A compulsory dilemma is independent of political alerts. If both arrive
/// on one tick, resolving the dilemma must not discard the pending alert.
extension PoliticalAlerts on GameState {
  PauseReason? annualAlert(
    Commonwealth before,
    Commonwealth after,
    Constituency oldDistrict,
  ) {
    final d = district;
    if (after.life.actor != before.life.actor) return PauseReason.succession;
    if (after.party.plotting && !before.party.plotting) {
      return PauseReason.intrigue;
    }
    if (after.scandal && !before.scandal) return PauseReason.scandal;
    if (after.life.network.deadline == after.year &&
        after.life.network.patron != null) {
      return PauseReason.deadline;
    }
    if (d.regime != oldDistrict.regime) return PauseReason.regime;
    if (after.party.lastMotion != before.party.lastMotion) {
      return PauseReason.motion;
    }
    if (d.due(after.year) && before.life.running) return PauseReason.election;
    if (after.life.office != before.life.office) return PauseReason.office;
    if (after.chairsParty != before.chairsParty) return PauseReason.leadership;
    if (after.party.report != before.party.report) return PauseReason.report;
    if (after.party.lastCongress != before.party.lastCongress) {
      return PauseReason.congress;
    }
    if (after.life.network.invitation != null) return PauseReason.invitation;
    if (before.life.network.patron != null &&
        after.life.network.patron == null) {
      return PauseReason.pledge;
    }
    if (d.due(after.year)) return PauseReason.mandate;
    if (d.government?.generation != oldDistrict.government?.generation) {
      return PauseReason.crown;
    }
    if (after.sponsor != null && !after.life.pledged) return PauseReason.offer;
    if (after.life.achieved(after.life.ambition) !=
        before.life.achieved(before.life.ambition)) {
      return PauseReason.ambition;
    }
    return null;
  }
}
