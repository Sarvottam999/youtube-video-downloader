import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'downloads_page.dart';
import 'package:html/parser.dart' show parse; // Add this line
import 'package:dio/io.dart'; // Add this line

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Video Downloader',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A73E8),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const VideoDownloaderScreen(),
    );
  }
}

class VideoDownloaderScreen extends StatefulWidget {
  const VideoDownloaderScreen({super.key});

  @override
  State<VideoDownloaderScreen> createState() => _VideoDownloaderScreenState();
}

class _VideoDownloaderScreenState extends State<VideoDownloaderScreen> {
  final TextEditingController _urlController = TextEditingController();
  bool _isLoading = false;
  List<VideoFormat> _formats = [];
  String? _errorMessage;
  String? _videoTitle;
  String? _thumbnailUrl;
  Map<String, double> _downloadProgress = {};
  Map<String, bool> _isDownloading = {};
Map<String, CancelToken> _cancelTokens = {}; // Add this line
  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _fetchVideoFormats() async {
    if (_urlController.text.trim().isEmpty) {
      setState(() {
        _errorMessage = 'Please enter a valid URL';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _formats = [];
    });

    try {
      final response = await http.post(
        Uri.parse('https://turboscribe.ai/_htmx/NCN20gAEkZMBzQPXkQc'),
        headers: {
          'accept': '*/*',
          'accept-language': 'en-GB,en-US;q=0.9,en;q=0.8,hi;q=0.7',
          'content-type': 'application/json',
          'cookie': 'webp=1795095514224; avif=1795095514224; session-secret=e864248d457c63ddad39997f201e373ee587; i18n-activated-languages=en; snowflake=qENJbIg7HcvIe1oXwo2WXw%3D%3D; lev=1; window-width=1920; window-height=927; screen-width=1920; screen-height=1080; device-pixel-ratio=1; time-zone=Asia%2FCalcutta; js=1; device-token=jvrYYqz0abFwkDvSjoYEOpLG; fingerprint=302uCdQPCZAKbpyu40GAjO4U7_PO2YiRZpM-zGOzTm7QpXlxAASRnQOTCM4Acmd8zhPAAACTCM4CcSjFzmUgAACTCM4DOJKHzl6gAACTCM4DT1dCzjUgAACTCM4AcCQKzkzgAACTCM4AnZA9znlAAACTCM4AdZOJzhOAAACTCM4CFnaKznjgAACTCM4DaqIJzlMAAACTCM4Dctn-zk8AAACTCM4DOZyRzkugAACTCM4AjySCzlnAAAA; _rdt_uuid=1760535519302.1a28f748-0c8a-4de8-be77-41db13b655bc; _gcl_au=1.1.789088594.1760535519; _ga=GA1.1.793305024.1760535519; _uetsid=423c8b30a9cc11f092fff53a1fbf2df6; _uetvid=423cfcf0a9cc11f0a0a2b73f9703c459; _fbp=fb.1.1760535520420.19846406107577778; FPID=FPID2.2.wWuLlJjyzzyuq10PiIMVWz34GbfB3LwiS9rPtnH10%2Fo%3D.1760535519; FPLC=306%2BDPQMBrmhuqDe%2FRA7mEoXQ9xvvHUIpfHPcg5%2FU%2BP2y69XfUiYoO28DRwA4JUZCx%2F4cNF4Uv3cldF1XDX0xzt%2B1luIlJZBhaluQ0sT9m52KgxnA4J3RhiNl%2F6WDQ%3D%3D; FPAU=1.1.789088594.1760535519; _ga_LCTR22QQ87=GS2.1.s1760535519\$o1\$g1\$t1760535582\$j60\$l0\$h1618694080; hwm-OYlFSyWvT4AXwuv-CHx-RKC94YJxVmPe9fKsS3SYclU=1760537275409460121.0000000000',
          'origin': 'https://turboscribe.ai',
          'priority': 'u=1, i',
          'referer': 'https://turboscribe.ai/downloader/youtube/video',
          'sec-ch-ua': '"Google Chrome";v="129", "Not=A?Brand";v="8", "Chromium";v="129"',
          'sec-ch-ua-mobile': '?0',
          'sec-ch-ua-platform': '"Linux"',
          'sec-fetch-dest': 'empty',
          'sec-fetch-mode': 'cors',
          'sec-fetch-site': 'same-origin',
          'user-agent': 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/129.0.0.0 Safari/537.36',
          'x-lev-xhr': '',
          'x-turbolinks-loaded': '',
        },
        body: jsonEncode({
          'url': _urlController.text.trim(),
        }),
      );
      
      if (response.statusCode == 200) {
        _parseResponse(response.body);
      } else {
        print("## response.body==> ${response.statusCode} ${response.body}");
        setState(() {
          _errorMessage = 'Failed to fetch video. Please check the URL.';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'An error occurred. Please try again.';
        _isLoading = false;
      });
    }
  }

  void _parseResponse(String html) {
    final formats = <VideoFormat>[];
    
    // Extract title
    final titleMatch = RegExp(r'<h1[^>]*class="[^"]*text-3xl[^"]*"[^>]*>([^<]+)</h1>').firstMatch(html);
    _videoTitle = titleMatch?.group(1)?.trim();
    
    // Extract thumbnail
    final thumbMatch = RegExp(r'<img src="([^"]+)"').firstMatch(html);
    _thumbnailUrl = thumbMatch?.group(1);
    
    // Extract video formats
    final formatMatches = RegExp(r'<div class="flex flex-col space-y-2">.*?<div>([^<]+)</div>.*?<span>([^<]+)</span>.*?<span>([^<]+)</span>.*?<span>([^<]+)</span>.*?href="([^"]+)"', multiLine: true, dotAll: true).allMatches(html);
    
    for (final match in formatMatches) {
    // Decode HTML entities from the URL
String rawUrl = match.group(5) ?? '';
String decodedUrl = rawUrl
    .replaceAll('&amp;', '&')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'");

formats.add(VideoFormat(
  name: match.group(1) ?? '',
  quality: match.group(2) ?? '',
  size: match.group(3) ?? '',
  language: match.group(4) ?? '',
  downloadUrl: decodedUrl,
));
    }

    setState(() {
      _formats = formats;
      _isLoading = false;
    });
  }

 Future<void> _downloadFile(VideoFormat format, int index) async {
  setState(() {
    _isDownloading[format.downloadUrl] = true;
    _downloadProgress[format.downloadUrl] = 0.0;
  });

  try {
    print('##\n========== DOWNLOAD DEBUG START ==========');
    print('## Original URL: ${format.downloadUrl}');
    print('## Format Quality: ${format.quality}');
    print('## Format Size: ${format.size}');
    
  final dio = Dio(
  BaseOptions(
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(hours: 1),
    sendTimeout: const Duration(minutes: 5),
    receiveDataWhenStatusError: true,
  ),
);

// Configure HTTP client adapter for better performance
(dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
  final client = HttpClient();
  client.connectionTimeout = const Duration(seconds: 30);
  client.idleTimeout = const Duration(seconds: 120);
  return client;
};

final cancelToken = CancelToken();
setState(() {
  _cancelTokens[format.downloadUrl] = cancelToken;
});


// Only add interceptors in debug mode
if (true) { // Change to 'false' to disable logging once working
  dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        print('##\n📤 REQUEST:');
        print('## URL: ${options.uri}');
        print('## Method: ${options.method}');
        print('## Headers: ${options.headers}');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        print('##\n📥 RESPONSE:');
        print('## Status Code: ${response.statusCode}');
        print('## Status Message: ${response.statusMessage}');
        print('## Headers: ${response.headers}');
        print('## Redirect: ${response.isRedirect}');
        if (response.redirects.isNotEmpty) {
          print('## Redirects:');
          for (var redirect in response.redirects) {
            print('##   - ${redirect.statusCode} -> ${redirect.location}');
          }
        }
        return handler.next(response);
      },
      onError: (error, handler) {
        print('##\n❌ ERROR:');
        print('## Type: ${error.type}');
        print('## Message: ${error.message}');
        print('## Response: ${error.response}');
        return handler.next(error);
      },
    ));
}
    
    // Get the downloads directory
    Directory? directory;
    if (Platform.isAndroid) {
      directory = Directory('/storage/emulated/0/Download');
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }
    } else {
      directory = await getApplicationDocumentsDirectory();
    }

    if (directory == null) {
      throw Exception('Could not access storage directory');
    }

    // Create filename
    final extension = format.quality.contains('Audio') ? 'mp3' : 'mp4';
    final sanitizedTitle = _videoTitle?.replaceAll(RegExp(r'[^\w\s-]'), '').replaceAll(' ', '_') ?? 'video';
    final fileName = '${sanitizedTitle}_${format.quality.replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.$extension';
    final filePath = '${directory.path}/$fileName';

    print('##\n📁 FILE INFO:');
    print('## Directory: ${directory.path}');
    print('## Filename: $fileName');
    print('## Full Path: $filePath');

    // Download with progress
   await dio.download(
  format.downloadUrl,
  filePath,
  cancelToken: cancelToken,
  options: Options(
    headers: {
      'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36',
      'Accept': '*/*',
      'Accept-Language': 'en-US,en;q=0.9',
      'Referer': 'https://turboscribe.ai/',
    },
    followRedirects: true,
    maxRedirects: 5,
    validateStatus: (status) => status! < 500,
    receiveTimeout: const Duration(hours: 1),
    responseType: ResponseType.stream, // Add this
  ),
  deleteOnError: true, // Add this
  onReceiveProgress: (received, total) {
    if (total != -1) {
      final percentComplete = (received / total * 100).toStringAsFixed(1);
      // Log every 5% to reduce console spam
     if (received % (total ~/ 20) < 10000 || received == total) {
  final mb = (received / 1024 / 1024).toStringAsFixed(2);
  final totalMb = (total / 1024 / 1024).toStringAsFixed(2);
  print('##📊 Progress: $percentComplete% ($mb MB / $totalMb MB)');
}
    // Only update UI every 1% to avoid excessive rebuilds
final newProgress = received / total;
final oldProgress = _downloadProgress[format.downloadUrl] ?? 0.0;
if ((newProgress - oldProgress) >= 0.01 || received == total) {
  setState(() {
    _downloadProgress[format.downloadUrl] = newProgress;
  });
}
    }
  },
);

    // Check file after download
    final file = File(filePath);
    if (await file.exists()) {
      final fileSize = await file.length();
      print('##\n✅ DOWNLOAD COMPLETE:');
      print('## File exists: ${await file.exists()}');
      print('## File size: $fileSize bytes');
      print('## ========== DOWNLOAD DEBUG END ==========\n');
      
      if (fileSize == 0) {
        await file.delete();
        throw Exception('Downloaded file is empty (0 bytes)');
      }
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Downloaded successfully!\n$fileName'),
          backgroundColor: const Color(0xFF1E8E3E),
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'OK',
            textColor: Colors.white,
            onPressed: () {},
          ),
        ),
      );
    }
  } catch (e) {
    print('##\n❌ DOWNLOAD FAILED:');
    print('## Error: $e');
    print('## ========== DOWNLOAD DEBUG END ==========\n');
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Download failed: ${e.toString()}'),
          backgroundColor: const Color(0xFFD93025),
          duration: const Duration(seconds: 5),
        ),
      );
    }
  } finally {
    setState(() {
      _isDownloading[format.downloadUrl] = false;
      _downloadProgress.remove(format.downloadUrl);
          _cancelTokens.remove(format.downloadUrl); // Add this line

    });
  }
}

void _cancelDownload(String downloadUrl) {
  final cancelToken = _cancelTokens[downloadUrl];
  if (cancelToken != null && !cancelToken.isCancelled) {
    cancelToken.cancel('Download cancelled by user');
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Download cancelled'),
        backgroundColor: Color(0xFFEA8600),
        duration: Duration(seconds: 2),
      ),
    );
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
          SliverAppBar(
  floating: true,
  backgroundColor: Colors.white,
  elevation: 0,
  title: Row(
    children: [
      Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF1A73E8),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.download, color: Colors.white, size: 24),
      ),
      const SizedBox(width: 12),
      const Text(
        'Video Downloader',
        style: TextStyle(
          color: Color(0xFF202124),
          fontSize: 22,
          fontWeight: FontWeight.w500,
        ),
      ),
    ],
  ),
  actions: [
    IconButton(
      icon: const Icon(Icons.folder, color: Color(0xFF1A73E8)),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const DownloadsPage()),
        );
      },
    ),
  ],
),
            
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Enter Video URL',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF5F6368),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _urlController,
                              decoration: InputDecoration(
                                hintText: 'https://www.youtube.com/watch?v=...',
                                hintStyle: const TextStyle(color: Color(0xFF9AA0A6)),
                                filled: true,
                                fillColor: const Color(0xFFF1F3F4),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide.none,
                                ),
                                prefixIcon: const Icon(Icons.link, color: Color(0xFF5F6368)),
                                suffixIcon: _urlController.text.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.clear, color: Color(0xFF5F6368)),
                                        onPressed: () {
                                          setState(() {
                                            _urlController.clear();
                                            _formats = [];
                                            _errorMessage = null;
                                          });
                                        },
                                      )
                                    : null,
                              ),
                              onChanged: (_) => setState(() {}),
                              onSubmitted: (_) => _fetchVideoFormats(),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _fetchVideoFormats,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1A73E8),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  elevation: 0,
                                ),
                                child: _isLoading
                                    ? const SizedBox(
                                        height: 24,
                                        width: 24,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text(
                                        'Get Download Links',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEE9E7),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline, color: Color(0xFFD93025)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: const TextStyle(color: Color(0xFFD93025)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (_videoTitle != null) ...[
                      const SizedBox(height: 24),
                      Card(
                        elevation: 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              if (_thumbnailUrl != null)
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    _thumbnailUrl!,
                                    width: 120,
                                    height: 68,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      width: 120,
                                      height: 68,
                                      color: const Color(0xFFF1F3F4),
                                      child: const Icon(Icons.videocam),
                                    ),
                                  ),
                                ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  _videoTitle!,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF202124),
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (_formats.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      const Text(
                        'Available Formats',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF202124),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _formats.length,
                        itemBuilder: (context, index) {
                          final format = _formats[index];
                          final isDownloading = _isDownloading[format.downloadUrl] ?? false;
                          final progress = _downloadProgress[format.downloadUrl];
                          
                          return Card(
                            elevation: 1,
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                ListTile(
                                  contentPadding: const EdgeInsets.all(16),
                                  leading: CircleAvatar(
                                    backgroundColor: const Color(0xFFE8F0FE),
                                    child: Icon(
                                      format.quality.contains('Audio') ? Icons.audiotrack : Icons.video_library,
                                      color: const Color(0xFF1A73E8),
                                    ),
                                  ),
                                  title: Text(
                                    format.quality,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF202124),
                                    ),
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Wrap(
                                      spacing: 8,
                                      runSpacing: 4,
                                      children: [
                                        Chip(
                                          label: Text(format.size),
                                          backgroundColor: const Color(0xFFF1F3F4),
                                          labelStyle: const TextStyle(fontSize: 12),
                                          padding: EdgeInsets.zero,
                                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        if (format.language.isNotEmpty)
                                          Chip(
                                            label: Text(format.language),
                                            backgroundColor: const Color(0xFFF1F3F4),
                                            labelStyle: const TextStyle(fontSize: 12),
                                            padding: EdgeInsets.zero,
                                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          ),
                                      ],
                                    ),
                                  ),
                                trailing: isDownloading
    ? IconButton(
        icon: const Icon(Icons.cancel, color: Color(0xFFD93025)),
        onPressed: () => _cancelDownload(format.downloadUrl),
        tooltip: 'Cancel download',
      )
    : ElevatedButton.icon(
                                          onPressed: () => _downloadFile(format, index),
                                          icon: const Icon(Icons.download, size: 18),
                                          label: const Text('Download'),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(0xFF1A73E8),
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                          ),
                                        ),
                                ),
                                if (progress != null)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        LinearProgressIndicator(
                                          value: progress,
                                          backgroundColor: const Color(0xFFF1F3F4),
                                          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF1A73E8)),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${(progress * 100).toStringAsFixed(1)}%',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF5F6368),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VideoFormat {
  final String name;
  final String quality;
  final String size;
  final String language;
  final String downloadUrl;

  VideoFormat({
    required this.name,
    required this.quality,
    required this.size,
    required this.language,
    required this.downloadUrl,
  });
}