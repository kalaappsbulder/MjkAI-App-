import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class MjkAiBackend {
  MjkAiBackend._();
  static final MjkAiBackend instance = MjkAiBackend._();
  static const String baseUrl = 'https://mjkai-brain-production.up.railway.app';

  Future<Map<String, String>> _headers() async {
    final token = Supabase.instance.client.auth.currentSession?.accessToken;
    if (token == null || token.isEmpty) throw StateError('Please sign in to your MJKAI account.');
    return {'authorization': 'Bearer $token', 'content-type': 'application/json', 'accept': 'application/json'};
  }

  Future<Map<String, dynamic>> _request(String method, String path, {Map<String, dynamic>? body, Duration timeout = const Duration(seconds: 30)}) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = await _headers();
    late http.Response response;
    switch (method) {
      case 'GET': response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 20)); break;
      case 'POST': response = await http.post(uri, headers: headers, body: jsonEncode(body ?? {})).timeout(timeout); break;
      case 'PATCH': response = await http.patch(uri, headers: headers, body: jsonEncode(body ?? {})).timeout(const Duration(seconds: 20)); break;
      case 'DELETE': response = await http.delete(uri, headers: headers).timeout(const Duration(seconds: 20)); break;
      default: throw UnsupportedError('Unsupported HTTP method: $method');
    }
    final decoded = response.body.isEmpty ? <String, dynamic>{} : jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(decoded['error'] ?? 'MJKAI backend request failed (${response.statusCode})');
    }
    return decoded;
  }

  Future<List<Map<String, dynamic>>> getJobs({String? projectId}) async {
    final suffix = projectId == null ? '' : '?project_id=${Uri.encodeQueryComponent(projectId)}';
    final result = await _request('GET', '/api/jobs$suffix');
    return (result['jobs'] as List? ?? const []).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> createJob(String prompt, {String? projectId}) async {
    final result = await _request('POST', '/api/jobs', body: {
      'prompt': prompt,
      if (projectId != null) 'project_id': projectId,
    });
    return (result['job'] as Map).cast<String, dynamic>();
  }

  Future<void> deleteJob(String id) async {
    await _request('DELETE', '/api/jobs/' + Uri.encodeComponent(id));
  }

  Future<Map<String, dynamic>> getJob(String id) async {
    final result = await _request('GET', '/api/jobs/$id');
    return (result['job'] as Map).cast<String, dynamic>();
  }

  Future<Map<String, dynamic>> waitForJob(String id, {Duration timeout = const Duration(minutes: 12), void Function(Map<String, dynamic>)? onUpdate}) async {
    final deadline = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(deadline)) {
      final job = await getJob(id);
      onUpdate?.call(job);
      final status = (job['status'] as String? ?? '').toLowerCase();
      if (status == 'completed') return job;
      if (status == 'failed' || status == 'cancelled') {
        throw Exception(job['error'] ?? 'MJKAI task $status');
      }
      await Future<void>.delayed(const Duration(seconds: 3));
    }
    throw TimeoutException('MJKAI is still working. Check Tasks & Automation for the latest status.');
  }

  Stream<String> sendChatMessageStream(
    String prompt, {
    List<Map<String, String>> history = const [],
  }) async* {
    final client = http.Client();
    try {
      final headers = await _headers();
      headers['accept'] = 'text/event-stream';
      final request = http.Request('POST', Uri.parse('$baseUrl/api/chat'))
        ..headers.addAll(headers)
        ..body = jsonEncode({'prompt': prompt, 'history': history});
      final response = await client.send(request).timeout(const Duration(seconds: 300));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final body = await response.stream.bytesToString();
        String message = 'MJKAI backend request failed (${response.statusCode})';
        try {
          final decoded = jsonDecode(body) as Map<String, dynamic>;
          message = decoded['error']?.toString() ?? message;
        } catch (_) {
          if (body.isNotEmpty) message = body;
        }
        throw Exception(message);
      }

      yield* parseMjkAiChatResponse(
        response.stream,
        contentType: response.headers['content-type'] ?? '',
      );
    } finally {
      client.close();
    }
  }

  Future<String> sendChatMessage(String prompt, {List<Map<String, String>> history = const []}) async {
    final result = await _request('POST', '/api/chat', timeout: const Duration(seconds: 150), body: {
      'prompt': prompt,
      'history': history,
    });
    final reply = result['reply'];
    if (reply is! String || reply.trim().isEmpty) {
      throw StateError('MjkAI returned an empty response.');
    }
    return reply.trim();
  }


  Future<List<Map<String, dynamic>>> getIntegrationApps({String query = '', String category = 'All'}) async {
    final params = <String, String>{'limit': '100'};
    if (query.trim().isNotEmpty) params['q'] = query.trim();
    if (category != 'All') params['category'] = category;
    final result = await _request('GET', '/api/integrations/apps?' + Uri(queryParameters: params).query + '');
    return (result['apps'] as List? ?? const []).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> getConnectedAccounts() async {
    final result = await _request('GET', '/api/integrations/accounts');
    return (result['accounts'] as List? ?? const []).cast<Map<String, dynamic>>();
  }

  Future<String> createIntegrationConnectUrl(String appSlug) async {
    final result = await _request('POST', '/api/integrations/connect', body: {'app_slug': appSlug});
    final url = result['url'];
    if (url is! String || !url.startsWith('https://')) {
      throw StateError('The integration provider did not return a valid secure connection link.');
    }
    return url;
  }

  Future<void> disconnectIntegration(String accountId) async {
    await _request('DELETE', '/api/integrations/accounts/' + Uri.encodeComponent(accountId) + '');
  }

  Future<List<Map<String, dynamic>>> getNotifications() async {
    final result = await _request('GET', '/api/notifications');
    return (result['notifications'] as List? ?? const []).cast<Map<String, dynamic>>();
  }
}

/// Accepts both the legacy JSON response and the newer SSE response from /api/chat.
/// This keeps app/backend releases compatible while production is upgraded separately.
Stream<String> parseMjkAiChatResponse(
  Stream<List<int>> bytes, {
  required String contentType,
}) async* {
  if (contentType.toLowerCase().contains('application/json')) {
    final body = await bytes.transform(utf8.decoder).join();
    final decoded = jsonDecode(body) as Map<String, dynamic>;
    final reply = decoded['reply'];
    if (reply is String && reply.trim().isNotEmpty) {
      yield reply.trim();
      return;
    }
    throw StateError(decoded['error']?.toString() ?? 'MjkAI returned an empty response.');
  }
  yield* parseMjkAiChatSse(bytes);
}

/// Decodes the server-sent events used by /api/chat.
/// A successful stream must finish with a "done" event; truncated streams fail.
Stream<String> parseMjkAiChatSse(Stream<List<int>> bytes) async* {
  var event = 'message';
  final dataLines = <String>[];
  var sawDone = false;

  String? consumeFrame() {
    if (dataLines.isEmpty) return null;
    final data = dataLines.join('\n');
    switch (event) {
      case 'delta':
        final decoded = jsonDecode(data) as Map<String, dynamic>;
        final text = decoded['text'];
        return text is String && text.isNotEmpty ? text : null;
      case 'error':
        final decoded = jsonDecode(data) as Map<String, dynamic>;
        throw Exception(decoded['error'] ?? 'MjkAI streaming failed.');
      case 'done':
        sawDone = true;
        return null;
      default:
        return null;
    }
  }

  await for (final line in bytes
      .transform(utf8.decoder)
      .transform(const LineSplitter())) {
    if (line.isEmpty) {
      final text = consumeFrame();
      if (text != null) yield text;
      event = 'message';
      dataLines.clear();
    } else if (line.startsWith(':')) {
      continue;
    } else if (line.startsWith('event:')) {
      event = line.substring(6).trim();
    } else if (line.startsWith('data:')) {
      dataLines.add(line.substring(5).trimLeft());
    }
  }

  final finalText = consumeFrame();
  if (finalText != null) yield finalText;
  if (!sawDone) {
    throw StateError('MjkAI chat stream ended before the completion event.');
  }
}
