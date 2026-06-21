import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/category.dart';
import '../repositories/category_repository.dart';

class AddCategory {
  final CategoryRepository repository;
  AddCategory(this.repository);

  Future<Either<Failure, int>> call(CategoryEntity category) async {
    return await repository.addCategory(category);
  }
}

class GetCategories {
  final CategoryRepository repository;
  GetCategories(this.repository);

  Future<Either<Failure, List<CategoryEntity>>> call() async {
    return await repository.getCategories();
  }
}

class UpdateCategory {
  final CategoryRepository repository;
  UpdateCategory(this.repository);

  Future<Either<Failure, int>> call(CategoryEntity category) async {
    return await repository.updateCategory(category);
  }
}

class DeleteCategory {
  final CategoryRepository repository;
  DeleteCategory(this.repository);

  Future<Either<Failure, int>> call(int id) async {
    return await repository.deleteCategory(id);
  }
}
