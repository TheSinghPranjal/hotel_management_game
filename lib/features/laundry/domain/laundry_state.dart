import '../../../core/engine/enums.dart';
import '../../../core/utilities/json.dart';

class LaundryState {
  const LaundryState({
    this.dirtyTowels = 0,
    this.dirtySheets = 0,
    this.sortedTowels = 0,
    this.sortedSheets = 0,
    this.stage = LaundryStage.idle,
    this.batchTowels = 0,
    this.batchSheets = 0,
    this.foldedTowels = 0,
    this.foldedSheets = 0,
  });

  /// In the dirty laundry bag.
  final int dirtyTowels;
  final int dirtySheets;

  /// Sorted into the towel / sheet baskets, ready for the washer.
  final int sortedTowels;
  final int sortedSheets;
  final LaundryStage stage;

  /// Inside the machines (washer → dryer), then on the folding table unfolded.
  final int batchTowels;
  final int batchSheets;

  /// Folded and waiting to be put on the shelves.
  final int foldedTowels;
  final int foldedSheets;

  bool get hasDirty => dirtyTowels + dirtySheets > 0;
  bool get hasSorted => sortedTowels + sortedSheets > 0;
  int get unfoldedLeft =>
      stage == LaundryStage.dried ? batchTowels + batchSheets : 0;

  LaundryState copyWith({
    int? dirtyTowels,
    int? dirtySheets,
    int? sortedTowels,
    int? sortedSheets,
    LaundryStage? stage,
    int? batchTowels,
    int? batchSheets,
    int? foldedTowels,
    int? foldedSheets,
  }) => LaundryState(
    dirtyTowels: dirtyTowels ?? this.dirtyTowels,
    dirtySheets: dirtySheets ?? this.dirtySheets,
    sortedTowels: sortedTowels ?? this.sortedTowels,
    sortedSheets: sortedSheets ?? this.sortedSheets,
    stage: stage ?? this.stage,
    batchTowels: batchTowels ?? this.batchTowels,
    batchSheets: batchSheets ?? this.batchSheets,
    foldedTowels: foldedTowels ?? this.foldedTowels,
    foldedSheets: foldedSheets ?? this.foldedSheets,
  );

  Map<String, dynamic> toJson() => {
    'dirtyTowels': dirtyTowels,
    'dirtySheets': dirtySheets,
    'sortedTowels': sortedTowels,
    'sortedSheets': sortedSheets,
    'stage': stage.name,
    'batchTowels': batchTowels,
    'batchSheets': batchSheets,
    'foldedTowels': foldedTowels,
    'foldedSheets': foldedSheets,
  };

  factory LaundryState.fromJson(Map<String, dynamic> j) => LaundryState(
    dirtyTowels: intOf(j['dirtyTowels']),
    dirtySheets: intOf(j['dirtySheets']),
    sortedTowels: intOf(j['sortedTowels']),
    sortedSheets: intOf(j['sortedSheets']),
    stage: enumByName(LaundryStage.values, j['stage'], LaundryStage.idle),
    batchTowels: intOf(j['batchTowels']),
    batchSheets: intOf(j['batchSheets']),
    foldedTowels: intOf(j['foldedTowels']),
    foldedSheets: intOf(j['foldedSheets']),
  );
}
