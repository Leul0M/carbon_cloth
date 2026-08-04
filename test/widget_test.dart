import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:e_com/main.dart';
import 'package:e_com/controllers/app_controller.dart';
import 'package:e_com/models/user.dart';

void main() {
  setUp(() {
    // Register the AppController for each test
    final controller = Get.put<AppController>(AppController(), permanent: true);
    // Pre-authenticate the user so the smoke test loads the home and profile tabs properly
    controller.isLoggedIn.value = true;
    controller.currentUser.value = User(
      id: 'mock_test_id',
      username: 'alexr',
      email: 'Sustainability Advocate', // Mocks subtitle expectations
      firstName: 'Alex',
      lastName: 'Riveria',
      token: 'mock_token',
    );
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('Carbon Cloth app smoke test', (WidgetTester tester) async {
    // Run test within HTTP overrides zone to intercept NetworkImage loads
    await HttpOverrides.runZoned(() async {
      // Build our app using GetMaterialApp (provided by MyApp)
      await tester.pumpWidget(const MyApp());

      // Pump to allow initial frame and async tasks to complete
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Verify that the Home catalog starts up correctly.
      expect(find.text('SUSTAINABLE LIVING'), findsOneWidget);
      expect(find.text('Welcome'), findsOneWidget);

      // Tap on the Profile bottom navigation tab
      final profileTab = find.text('Profile');
      expect(profileTab, findsOneWidget);
      await tester.tap(profileTab);

      // Pump one frame to trigger navigation change
      await tester.pump();
      // Pump a transition delay to allow the tab to select and load content
      await tester.pump(const Duration(milliseconds: 200));

      // Verify that the Profile Screen loaded showing user details
      expect(find.text('Alex Riveria'), findsOneWidget);
      expect(find.text('Sustainability Advocate'), findsOneWidget);
      expect(find.text('APP PREFERENCES'), findsOneWidget);
    }, createHttpClient: (SecurityContext? context) => _MockHttpClient());
  });
}

class _MockHttpClient implements HttpClient {
  @override
  bool autoUncompress = true;
  @override
  Duration? connectionTimeout;
  @override
  Duration idleTimeout = const Duration(seconds: 15);
  @override
  get maxConnectionsPerHost => null;
  @override
  set maxConnectionsPerHost(int? value) {}

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _MockHttpClientRequest();
  
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async => _MockHttpClientRequest();

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return null;
  }
}

class _MockHttpClientRequest implements HttpClientRequest {
  @override
  final HttpHeaders headers = _MockHttpHeaders();

  @override
  Future<HttpClientResponse> close() async => _MockHttpClientResponse();

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return null;
  }
}

class _MockHttpHeaders implements HttpHeaders {
  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {}
  
  @override
  dynamic noSuchMethod(Invocation invocation) {
    return null;
  }
}

class _MockHttpClientResponse implements HttpClientResponse {
  @override
  int get statusCode => 200;

  @override
  int get contentLength => _transparentImage.length;

  @override
  HttpClientResponseCompressionState get compressionState => HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(void Function(List<int> event)? onData, {Function? onError, void Function()? onDone, bool? cancelOnError}) {
    return Stream<List<int>>.fromIterable([_transparentImage]).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return null;
  }
}

// 1x1 transparent GIF image bytes
final Uint8List _transparentImage = Uint8List.fromList([
  0x47, 0x49, 0x46, 0x38, 0x39, 0x61, 0x01, 0x00, 0x01, 0x00, 0x80, 0x00,
  0x00, 0x00, 0x00, 0x00, 0xFF, 0xFF, 0xFF, 0x21, 0xF9, 0x04, 0x01, 0x00,
  0x00, 0x00, 0x00, 0x2C, 0x00, 0x00, 0x00, 0x00, 0x01, 0x00, 0x01, 0x00,
  0x00, 0x02, 0x02, 0x44, 0x01, 0x00, 0x3B
]);
