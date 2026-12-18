// ---------------------------------------------------------------------------
// Parameter definition
// ---------------------------------------------------------------------------

enum CommandParamType { integer, text, boolean, choice, choiceList, integerList, textList, inputFile, outputFile }

typedef CommandValuesProvider = List<String> Function();

final class CommandParam {
  final String name;
  final String description;
  final CommandParamType type;
  final bool isRequired;
  final List<String> choices;
  final CommandValuesProvider? valuesProvider;

  const CommandParam({
    required this.name,
    required this.description,
    required this.type,
    this.isRequired = true,
    this.choices = const [],
    this.valuesProvider,
  });

  const CommandParam.integer({required String name, required String description, bool isRequired = true})
    : this(name: name, description: description, type: CommandParamType.integer, isRequired: isRequired);

  const CommandParam.text({required String name, required String description, bool isRequired = true})
    : this(name: name, description: description, type: CommandParamType.text, isRequired: isRequired);

  const CommandParam.boolean({required String name, required String description, bool isRequired = true})
    : this(name: name, description: description, type: CommandParamType.boolean, isRequired: isRequired);

  const CommandParam.choice({
    required String name,
    required String description,
    List<String> choices = const [],
    CommandValuesProvider? valuesProvider,
    bool isRequired = true,
  }) : this(
         name: name,
         description: description,
         type: CommandParamType.choice,
         isRequired: isRequired,
         choices: choices,
         valuesProvider: valuesProvider,
       );

  const CommandParam.choiceList({
    required String name,
    required String description,
    List<String> choices = const [],
    CommandValuesProvider? valuesProvider,
    bool isRequired = true,
  }) : this(
         name: name,
         description: description,
         type: CommandParamType.choiceList,
         isRequired: isRequired,
         choices: choices,
         valuesProvider: valuesProvider,
       );

  const CommandParam.integerList({required String name, required String description, bool isRequired = true})
    : this(name: name, description: description, type: CommandParamType.integerList, isRequired: isRequired);

  const CommandParam.textList({required String name, required String description, bool isRequired = true})
    : this(name: name, description: description, type: CommandParamType.textList, isRequired: isRequired);

  const CommandParam.inputFile({required String name, required String description, bool isRequired = true})
    : this(name: name, description: description, type: CommandParamType.inputFile, isRequired: isRequired);

  const CommandParam.outputFile({required String name, required String description, bool isRequired = true})
    : this(name: name, description: description, type: CommandParamType.outputFile, isRequired: isRequired);

  List<String> get validValues => valuesProvider?.call() ?? choices;
}
