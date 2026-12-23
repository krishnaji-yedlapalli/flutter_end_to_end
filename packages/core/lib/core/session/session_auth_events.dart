import 'dart:async';

class SessionExpired {
  const SessionExpired();
}

class SessionAuthEvents {
  final _controller = StreamController<SessionExpired>.broadcast();
  Stream<SessionExpired> get stream => _controller.stream;
  void emitExpired() => _controller.add(const SessionExpired());
  Future<void> dispose() => _controller.close();
}
