enum NewsCategory {
  markets('Markets'),
  companies('Companies'),
  economy('Economy'),
  people('People'),
  tech('Tech');

  const NewsCategory(this.label);
  final String label;

  static NewsCategory fromLabel(String label) {
    return NewsCategory.values.firstWhere(
      (value) => value.label.toLowerCase() == label.toLowerCase(),
      orElse: () => NewsCategory.markets,
    );
  }
}

const kAppCategories = NewsCategory.values;
