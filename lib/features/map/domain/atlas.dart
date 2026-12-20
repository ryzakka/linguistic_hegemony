import 'dart:convert';
import 'atlas_data.g.dart';

/// One selectable jurisdiction. An internal division (e.g. Bengal) follows
/// its parent through independence, unlike a separate overseas possession.
class Territory {
  final String id, profile, name, note, freeName;
  final double weight;
  final String? controller, divisionOf;
  final List<double> anchor;
  final List<String> neighbors;
  final List<List<List<double>>> polygons;

  Territory(this.id, Map<String, dynamic> row)
    : profile = row['profile'],
      name = row['title'],
      freeName = row['free'],
      note = row['note'],
      weight = (row['weight'] as num).toDouble(),
      controller = row['regime'] == '-' || row['regime'].startsWith('=')
          ? null
          : row['regime'],
      divisionOf = row['regime'].startsWith('=')
          ? row['regime'].substring(1)
          : null,
      anchor = List<double>.from(row['point']),
      neighbors = List<String>.from(row['neighbors']),
      polygons = [
        for (final ring in row['rings'])
          [
            for (int i = 0; i < ring.length; i += 2)
              <double>[ring[i] / 10000, ring[i + 1] / 10000],
          ],
      ];
}

final Map<String, Territory> atlas1900 =
    (jsonDecode(atlasData) as Map<String, dynamic>).map(
      (k, v) => MapEntry(k, Territory(k, v)),
    );
