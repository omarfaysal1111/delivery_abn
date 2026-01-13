import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/location_repository.dart';
import '../datasources/location_datasource.dart';

class LocationRepositoryImpl implements LocationRepository {
  final LocationDataSource dataSource;

  LocationRepositoryImpl({required this.dataSource});

  @override
  Future<Result<Location>> getCurrentLocation() async {
    try {
      final location = await dataSource.getCurrentLocation();
      return Success(location);
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      return Error(LocationFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> requestLocationPermission() async {
    try {
      final granted = await dataSource.requestPermission();
      if (granted) {
        return const Success(null);
      } else {
        return const Error(LocationFailure('Location permission denied'));
      }
    } on Failure catch (failure) {
      return Error(failure);
    } catch (e) {
      return Error(LocationFailure(e.toString()));
    }
  }

  @override
  Stream<Result<Location>> watchLocation() async* {
    try {
      await for (final location in dataSource.watchLocation()) {
        yield Success(location);
      }
    } on Failure catch (failure) {
      yield Error(failure);
    } catch (e) {
      yield Error(LocationFailure(e.toString()));
    }
  }
}

