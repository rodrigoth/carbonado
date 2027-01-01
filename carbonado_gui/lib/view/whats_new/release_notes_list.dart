import 'package:carbonado_gui/dto/release_notes.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';

// ---------------------------------------------------------------------------
// Changes of each version, newest first
// ---------------------------------------------------------------------------

List<ReleaseNotes> releaseNotesList(AppLocalizations loc) => [
  ReleaseNotes(
    version: '1.9.0',
    changes: [loc.whatsNew_v190ArchiveAccount, loc.whatsNew_v190DiscardChanges],
    hasNewDatabase: true,
  ),
  ReleaseNotes(version: '1.8.2', changes: [loc.whatsNew_v182Stores]),
  ReleaseNotes(
    version: '1.8.1',
    changes: [loc.whatsNew_v181MoneyColumns, loc.whatsNew_v181Fees, loc.whatsNew_v181SkippedLines],
    hasNewDatabase: true,
  ),
  ReleaseNotes(
    version: '1.8.0',
    changes: [
      loc.whatsNew_v180AssetClasses,
      loc.whatsNew_v180Dashboard,
      loc.whatsNew_v180ImportDetection,
      loc.whatsNew_v180ImportPreview,
      loc.whatsNew_v180Reconcile,
    ],
    hasNewDatabase: true,
  ),
];
