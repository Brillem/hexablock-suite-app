import 'progress_entry.dart';

/// Strategy that translates a final result into progress.
///
/// A null entry means there is no progress to store.
abstract interface class IProgressModel<TResult> {
  ProgressEntry? translate(TResult result);
}
