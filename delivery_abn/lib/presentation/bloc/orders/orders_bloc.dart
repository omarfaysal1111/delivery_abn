import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/order.dart';
import '../../../domain/usecases/orders/get_orders_usecase.dart';
import '../../../domain/usecases/orders/start_trip_usecase.dart';
import '../../../domain/usecases/orders/confirm_arrival_usecase.dart';

part 'orders_event.dart';
part 'orders_state.dart';

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  final GetOrdersUseCase getOrdersUseCase;
  final StartTripUseCase startTripUseCase;
  final ConfirmArrivalUseCase confirmArrivalUseCase;

  OrdersBloc({
    required this.getOrdersUseCase,
    required this.startTripUseCase,
    required this.confirmArrivalUseCase,
  }) : super(OrdersInitial()) {
    on<LoadOrdersEvent>(_onLoadOrders);
    on<StartTripEvent>(_onStartTrip);
    on<ConfirmArrivalEvent>(_onConfirmArrival);
  }

  Future<void> _onLoadOrders(LoadOrdersEvent event, Emitter<OrdersState> emit) async {
    emit(OrdersLoading());
    
    final result = await getOrdersUseCase(status: event.status);
    
    result.when(
      success: (orders) {
        // Filter: Only show orders that have been assigned to a delivery worker
        // Orders assigned to city but not yet assigned to worker have deliveryDate == null
        // These should only appear in Regional Manager's orders, not Delivery Worker's
        final assignedOrders = orders.where((order) => order.deliveryDate != null).toList();
        emit(OrdersLoaded(assignedOrders));
      },
      error: (failure) => emit(OrdersError(failure.message)),
    );
  }

  Future<void> _onStartTrip(StartTripEvent event, Emitter<OrdersState> emit) async {
    final previousState = state;
    emit(OrdersLoading());
    
    final result = await startTripUseCase(event.orderId);
    
    result.when(
      success: (order) {
        if (previousState is OrdersLoaded) {
          final currentOrders = (previousState as OrdersLoaded).orders;
          final updatedOrders = currentOrders.map((o) => 
            o.id == order.id ? order : o
          ).toList();
          emit(OrdersLoaded(updatedOrders));
        } else {
          emit(TripStarted(order));
        }
      },
      error: (failure) => emit(OrdersError(failure.message)),
    );
  }

  Future<void> _onConfirmArrival(ConfirmArrivalEvent event, Emitter<OrdersState> emit) async {
    final previousState = state;
    emit(OrdersLoading());
    
    final result = await confirmArrivalUseCase(event.orderId, event.photoPath);
    
    result.when(
      success: (order) {
        if (previousState is OrdersLoaded) {
          final currentOrders = (previousState as OrdersLoaded).orders;
          final updatedOrders = currentOrders.map((o) => 
            o.id == order.id ? order : o
          ).toList();
          emit(OrdersLoaded(updatedOrders));
        } else {
          emit(ArrivalConfirmed(order));
        }
      },
      error: (failure) => emit(OrdersError(failure.message)),
    );
  }
}

