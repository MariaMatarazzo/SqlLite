class sqlDb{
  static  Future<void> createTables(sql.Database database) async {
    await database.execute("""CREATE TABLE itens"(
    id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
    title TEXT,
    description TEXT,
    create TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
    )
    """);
  }
}