import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

/// Waits for the next bloc state after dispatching a refresh event.
Future<void> refreshBloc<T>(
  BlocBase<T> bloc,
  void Function() dispatch, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  dispatch();
  try {
    await bloc.stream.skip(1).first.timeout(timeout);
  } on TimeoutException {
    // Allow pull-to-refresh to finish even if the bloc is slow.
  }
}
