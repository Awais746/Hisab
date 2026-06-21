import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/local_data_source.dart';
import '../models/category_model.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final LocalDataSource localDataSource;

  CategoryRepositoryImpl(this.localDataSource);

  @override
  Future<Either<Failure, int>> addCategory(CategoryEntity category) async {
    try {
      final categoryModel = CategoryModel(
        id: category.id,
        name: category.name,
        icon: category.icon,
        color: category.color,
        type: category.type,
        isActive: category.isActive,
      );
      final id = await localDataSource.addCategory(categoryModel);
      return Right(id);
    } catch (e) {
      return Left(DatabaseFailure('Failed to add category: $e'));
    }
  }

  @override
  Future<Either<Failure, List<CategoryEntity>>> getCategories() async {
    try {
      final models = await localDataSource.getCategories();
      final entities = models
          .map(
            (model) => CategoryEntity(
              id: model.id,
              name: model.name,
              icon: model.icon,
              color: model.color,
              type: model.type,
              isActive: model.isActive,
            ),
          )
          .toList();
      return Right(entities);
    } catch (e) {
      return Left(DatabaseFailure('Failed to get categories: $e'));
    }
  }

  @override
  Future<Either<Failure, int>> updateCategory(CategoryEntity category) async {
    try {
      final categoryModel = CategoryModel(
        id: category.id,
        name: category.name,
        icon: category.icon,
        color: category.color,
        type: category.type,
        isActive: category.isActive,
      );
      final id = await localDataSource.updateCategory(categoryModel);
      return Right(id);
    } catch (e) {
      return Left(DatabaseFailure('Failed to update category: $e'));
    }
  }

  @override
  Future<Either<Failure, int>> deleteCategory(int id) async {
    try {
      final result = await localDataSource.deleteCategory(id);
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure('Failed to delete category: $e'));
    }
  }
}
