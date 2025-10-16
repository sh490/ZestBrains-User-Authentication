import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'network_event.dart';
import 'network_state.dart';

class NetworkBloc extends Bloc<NetworkEvent, NetworkState> {
  final Connectivity connectivity;
  StreamSubscription? _connectivitySubscription;

  NetworkBloc({required this.connectivity}) : super(NetworkInitial()) {
    on<NetworkObserve>(_onNetworkObserve);
    on<NetworkStatusChanged>(_onNetworkStatusChanged);
  }

  void _onNetworkObserve(
      NetworkObserve event,
      Emitter<NetworkState> emit,
      ) {
    _connectivitySubscription?.cancel();
    _connectivitySubscription = connectivity.onConnectivityChanged.listen(
          (result) {
        final isConnected = !result.contains(ConnectivityResult.none);
        add(NetworkStatusChanged(isConnected));
      },
    );
  }

  void _onNetworkStatusChanged(
      NetworkStatusChanged event,
      Emitter<NetworkState> emit,
      ) {
    if (event.isConnected) {
      emit(NetworkConnected());
    } else {
      emit(NetworkDisconnected());
    }
  }

  @override
  Future<void> close() {
    _connectivitySubscription?.cancel();
    return super.close();
  }
}