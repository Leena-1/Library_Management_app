class ApiService {
  // Android Emulator  → http://10.0.2.2:5000/api
  // Physical Device   → http://<YOUR_LAN_IP>:5000/api
  // iOS Simulator     → http://127.0.0.1:5000/api
  static const String baseUrl = "http://10.0.2.2:5000/api";

  static Map<String, String> headers({String? token}) {
    final h = <String, String>{"Content-Type": "application/json"};
    if (token != null && token.isNotEmpty) {
      h["Authorization"] = "Bearer $token";
    }
    return h;
  }
}
