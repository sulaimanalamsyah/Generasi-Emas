import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import '../core/storage.dart';

const _kOfflineIndexKey = 'offline_media_index_v1';

class OfflineMediaEntry {
  final String key;
  final String path;
  final String title;
  final String mediaType; // 'pdf' | 'video'
  final int bytes;
  final String sourceUrl;
  final String savedAt;

  const OfflineMediaEntry({
    required this.key,
    required this.path,
    required this.title,
    required this.mediaType,
    required this.bytes,
    required this.sourceUrl,
    required this.savedAt,
  });

  factory OfflineMediaEntry.fromJson(Map<String, dynamic> j) => OfflineMediaEntry(
        key: (j['key'] ?? '').toString(),
        path: (j['path'] ?? '').toString(),
        title: (j['title'] ?? '').toString(),
        mediaType: (j['mediaType'] ?? 'pdf').toString(),
        bytes: (j['bytes'] is int) ? j['bytes'] as int : int.tryParse('${j['bytes']}') ?? 0,
        sourceUrl: (j['sourceUrl'] ?? '').toString(),
        savedAt: (j['savedAt'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => {
        'key': key,
        'path': path,
        'title': title,
        'mediaType': mediaType,
        'bytes': bytes,
        'sourceUrl': sourceUrl,
        'savedAt': savedAt,
      };
}

/// Manages app-private offline downloads for PDF documents and MP4 videos
/// without requiring external storage permissions on Android 13–15.
class OfflineMediaService {
  OfflineMediaService._();

  static String buildKey({
    required String mediaType,
    String? itemId,
    required String primaryUrl,
  }) {
    final cleanId = (itemId ?? '').trim();
    if (cleanId.isNotEmpty) return '${mediaType}_$cleanId';
    return '${mediaType}_${primaryUrl.trim().hashCode}';
  }

  static Future<Directory> _mediaDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/offline_media');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static Future<Map<String, OfflineMediaEntry>> _readIndex() async {
    final cached = await Prefs.getCachedJson(_kOfflineIndexKey);
    if (cached is! Map) return {};
    final out = <String, OfflineMediaEntry>{};
    cached.forEach((k, v) {
      if (v is Map) {
        out[k.toString()] = OfflineMediaEntry.fromJson(v.cast<String, dynamic>());
      }
    });
    return out;
  }

  static Future<void> _writeIndex(Map<String, OfflineMediaEntry> index) async {
    final raw = index.map((k, v) => MapEntry(k, v.toJson()));
    await Prefs.setCachedJson(_kOfflineIndexKey, raw);
  }

  static Future<OfflineMediaEntry?> getEntry(String key) async {
    final index = await _readIndex();
    final entry = index[key];
    if (entry == null) return null;
    final file = File(entry.path);
    if (!await file.exists()) {
      index.remove(key);
      await _writeIndex(index);
      return null;
    }
    return entry;
  }

  static Future<File?> getLocalFile(String key) async {
    final entry = await getEntry(key);
    if (entry == null) return null;
    return File(entry.path);
  }

  static String _safeFilename(String key, String mediaType) {
    final clean = key.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final ext = mediaType == 'video' ? 'mp4' : 'pdf';
    return '$clean.$ext';
  }

  /// Extracts confirm download link if Google Drive serves a virus-scan HTML warning page.
  static Uri? _extractDriveConfirmUri(String html) {
    final actionMatch = RegExp(r'action="([^"]*drive\.usercontent\.google\.com/download[^"]*)"').firstMatch(html);
    if (actionMatch == null) return null;
    final params = <String, String>{};
    for (final m in RegExp(r'<input[^>]*name="([^"]+)"[^>]*value="([^"]*)"').allMatches(html)) {
      params[m.group(1)!] = m.group(2)!;
    }
    final baseUri = Uri.tryParse(actionMatch.group(1)!);
    if (baseUri == null) return null;
    return baseUri.replace(queryParameters: {...baseUri.queryParameters, ...params});
  }

  static Future<OfflineMediaEntry> downloadMedia({
    required String key,
    required String title,
    required String downloadUrl,
    required String mediaType,
    void Function(double? progress)? onProgress,
  }) async {
    final client = http.Client();
    final dir = await _mediaDir();
    final targetPath = '${dir.path}/${_safeFilename(key, mediaType)}';
    final tempFile = File('$targetPath.part');

    try {
      var uri = Uri.parse(downloadUrl);
      var response = await client.send(http.Request('GET', uri)..followRedirects = true);
      var contentType = (response.headers['content-type'] ?? '').toLowerCase();

      // Handle Google Drive large-file confirmation page once.
      if (contentType.contains('text/html') && downloadUrl.contains('drive.google.com')) {
        final htmlBytes = await response.stream.toBytes();
        final html = utf8.decode(htmlBytes, allowMalformed: true);
        final confirmUri = _extractDriveConfirmUri(html);
        if (confirmUri != null) {
          uri = confirmUri;
          response = await client.send(http.Request('GET', uri)..followRedirects = true);
          contentType = (response.headers['content-type'] ?? '').toLowerCase();
        }
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Gagal mengunduh file (HTTP ${response.statusCode}). Pastikan tautan dapat diakses publik.');
      }
      if (contentType.contains('text/html')) {
        throw Exception('Gagal mengunduh file. Pastikan tautan Google Drive memiliki izin akses publik ("Siapa saja yang memiliki link").');
      }

      final total = response.contentLength ?? 0;
      var received = 0;
      final sink = tempFile.openWrite();
      try {
        await for (final chunk in response.stream) {
          sink.add(chunk);
          received += chunk.length;
          if (onProgress != null) {
            onProgress(total > 0 ? (received / total).clamp(0.0, 1.0) : null);
          }
        }
      } finally {
        await sink.flush();
        await sink.close();
      }

      final finalFile = File(targetPath);
      if (await finalFile.exists()) {
        await finalFile.delete();
      }
      await tempFile.rename(targetPath);

      final entry = OfflineMediaEntry(
        key: key,
        path: targetPath,
        title: title,
        mediaType: mediaType,
        bytes: received,
        sourceUrl: downloadUrl,
        savedAt: DateTime.now().toIso8601String(),
      );
      final index = await _readIndex();
      index[key] = entry;
      await _writeIndex(index);
      return entry;
    } catch (e) {
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
      rethrow;
    } finally {
      client.close();
    }
  }

  static Future<void> deleteDownload(String key) async {
    final index = await _readIndex();
    final entry = index.remove(key);
    if (entry != null) {
      final file = File(entry.path);
      if (await file.exists()) {
        await file.delete();
      }
      await _writeIndex(index);
    }
  }

  static Future<OpenResult> openOfflinePdf(File file) {
    return OpenFilex.open(file.path, type: 'application/pdf');
  }

  static String formatBytes(int bytes) {
    if (bytes <= 0) return '0 KB';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(0)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
