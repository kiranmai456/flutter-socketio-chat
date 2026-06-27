import 'package:socket_io_client/socket_io_client.dart' as io;
import '../constants/app_constants.dart';

class SocketService {
  late io.Socket socket;

  void connect() {
    socket = io.io(
      AppConstants.socketUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .build(),
    );

    socket.connect();
  }

  void sendMessage(Map<String, dynamic> data) {
    socket.emit(AppConstants.sendMessage, data);
  }

  void listenMessage(Function(dynamic) callback) {
    socket.on(AppConstants.receiveMessage, callback);
  }

  void disconnect() {
    socket.disconnect();
  }
}