/// Minimal contract shared by repositories with identifier-based local CRUD.
abstract interface class BaseRepository<T> {
  Future<int> insert(T model);
  Future<int> update(T model);
  Future<int> delete(int id);
}
