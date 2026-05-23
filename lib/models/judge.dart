enum Judge {
  yet(0),
  correct(1),
  wrong(2);

  final int id;
  const Judge(this.id);

  // Javaの idToJudge に相当するメソッド
  static Judge fromId(int id) {
    return Judge.values.firstWhere(
          (j) => j.id == id,
      orElse: () => Judge.yet,
    );
  }
}