/// Realistic finger-strength benchmark per climbing grade, expressed as a
/// percentage of bodyweight (the `realistic_benchmark_percent_bodyweight`
/// reference data; sources: Lattice Training / progression estimates).
///
/// Static reference data baked into the app — keyed by scale, then grade.
/// Previously loaded from bundled CSVs, which could silently fail to load and
/// return an empty map (masking a real error as "no data"). Constants remove
/// that failure mode entirely.
const Map<String, Map<String, double>> kBoulderingFingerStrength = {
  'V-scale': {
    'VB': 30, 'V0': 33, 'V1': 37, 'V2': 40, 'V3': 46, 'V4': 49, 'V5': 55,
    'V6': 61, 'V7': 67, 'V8': 73, 'V9': 79, 'V10': 85, 'V11': 91, 'V12': 96,
    'V13': 101, 'V14': 106, 'V15': 110, 'V16': 114, 'V17': 118,
  },
  'Fontainebleau (Font)': {
    '3': 30, '4': 33, '5': 37, '5+': 40, '6A': 46, '6B': 49, '6C': 55,
    '7A': 61, '7A+': 67, '7B': 73, '7B+': 79, '7C': 85, '8A': 91, '8A+': 96,
    '8B': 101, '8B+': 106, '8C': 110, '8C+': 114, '9A': 118,
  },
};

const Map<String, Map<String, double>> kSportClimbingFingerStrength = {
  'YDS (USA)': {
    '5.6': 33, '5.7': 35, '5.8': 35, '5.9': 35, '5.10a': 35, '5.10b': 40,
    '5.10c': 40, '5.10d': 40, '5.11a': 40, '5.11b': 50, '5.11c': 50,
    '5.11d': 58, '5.12a': 58, '5.12b': 58, '5.12c': 58, '5.12d': 66,
    '5.13a': 66, '5.13b': 73, '5.13c': 73, '5.13d': 81, '5.14a': 81,
    '5.14b': 88, '5.14c': 88, '5.14d': 95, '5.15a': 95, '5.15b': 105,
    '5.15c': 105, '5.15d': 115,
  },
  'French (Sport)': {
    '4': 33, '4+': 35, '5a': 35, '5b': 35, '5c': 35, '6a': 40, '6a+': 40,
    '6b': 40, '6b+': 40, '6c': 50, '6c+': 50, '7a': 58, '7a+': 58, '7b': 58,
    '7b+': 58, '7c': 66, '7c+': 66, '8a': 73, '8a+': 73, '8b': 81, '8b+': 81,
    '8c': 88, '8c+': 88, '9a': 95, '9a+': 95, '9b': 105, '9b+': 105, '9c': 115,
  },
  'Ewbank (AUS/NZ)': {
    '12': 33, '13': 35, '14': 35, '15': 35, '16': 35, '17': 40, '18': 40,
    '19': 40, '20': 40, '21': 50, '22': 50, '23': 58, '24': 58, '25': 58,
    '26': 58, '27': 66, '28': 66, '29': 73, '30': 73, '31': 81, '32': 81,
    '33': 88, '34': 88, '35': 95, '36': 95, '37': 105, '38': 105, '39': 115,
  },
};
