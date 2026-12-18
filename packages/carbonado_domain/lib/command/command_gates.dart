// ---------------------------------------------------------------------------
// Access gates
// ---------------------------------------------------------------------------

abstract interface class CommandAccess {
  bool hasOption(String optionId);
  bool get hasOpenConfig;
}

enum CommandGateCheck {
  allowed,
  missingOption,
  noConfig;

  bool get isHidden => this == missingOption || this == noConfig;
}

final class CommandGates {
  final Set<String> optionIds;
  final List<Set<String>> anyOptionGroups;
  final bool requiresOpenConfig;

  const CommandGates({
    this.optionIds = const <String>{},
    this.anyOptionGroups = const <Set<String>>[],
    this.requiresOpenConfig = false,
  });

  static const CommandGates none = CommandGates();

  CommandGates add(CommandGates other) => CommandGates(
    optionIds: {...optionIds, ...other.optionIds},
    anyOptionGroups: [...anyOptionGroups, ...other.anyOptionGroups],
    requiresOpenConfig: requiresOpenConfig || other.requiresOpenConfig,
  );

  CommandGateCheck check(CommandAccess access) {
    for (final optionId in optionIds) {
      if (!access.hasOption(optionId)) return CommandGateCheck.missingOption;
    }
    for (final group in anyOptionGroups) {
      if (!group.any(access.hasOption)) return CommandGateCheck.missingOption;
    }
    if (requiresOpenConfig && !access.hasOpenConfig) return CommandGateCheck.noConfig;
    return CommandGateCheck.allowed;
  }
}
