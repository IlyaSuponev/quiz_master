import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:quiz_master/data/storage/video_file_storage.dart';
import 'package:quiz_master/domain/models/game_session.dart';
import 'package:quiz_master/domain/models/presentation_style.dart';
import 'package:quiz_master/domain/models/question.dart';
import 'package:quiz_master/domain/models/topic.dart';

typedef GameSessionReader = Future<GameSession?> Function();
typedef PresentationMediaResolver = Future<File> Function(
  QuestionMediaType type,
  String fileId,
);

class LocalPresentationServer {
  LocalPresentationServer({
    required this.readSession,
    required this.presentationStyle,
    required this.brightness,
    this.languageCode = 'en',
    PresentationMediaResolver? resolveMedia,
  }) : resolveMedia = resolveMedia ?? _resolveStoredMedia;

  final GameSessionReader readSession;
  final PresentationStyle presentationStyle;
  final Brightness brightness;
  final String languageCode;
  final PresentationMediaResolver resolveMedia;

  HttpServer? _server;
  late final String _token = _createToken();

  int? get port => _server?.port;
  String get token => _token;
  bool get isRunning => _server != null;

  Future<void> start({int port = 0}) async {
    if (_server != null) return;
    final server = await HttpServer.bind(
      InternetAddress.anyIPv4,
      port,
      shared: false,
    );
    _server = server;
    unawaited(server.forEach(_handleRequest));
  }

  List<String> urlsForAddresses(Iterable<String> addresses) {
    final currentPort = port;
    if (currentPort == null) return const [];
    return addresses
        .map((address) => 'http://$address:$currentPort/$_token/')
        .toList(growable: false);
  }

  static Future<List<String>> localIpv4Addresses() async {
    final interfaces = await NetworkInterface.list(
      includeLoopback: false,
      type: InternetAddressType.IPv4,
    );
    final addresses = <String>{};
    for (final interface in interfaces) {
      if (isVirtualNetworkInterface(interface.name)) continue;
      for (final address in interface.addresses) {
        if (!_isPrivateIpv4(address)) continue;
        addresses.add(address.address);
      }
    }
    return addresses.toList()..sort();
  }

  static bool isVirtualNetworkInterface(String name) {
    final normalized = name.toLowerCase();
    return normalized == 'docker0' ||
        normalized.startsWith('docker') ||
        normalized.startsWith('br-') ||
        RegExp(r'^br\d').hasMatch(normalized) ||
        normalized.startsWith('bridge') ||
        normalized.startsWith('veth') ||
        normalized.startsWith('virbr') ||
        normalized.startsWith('podman') ||
        normalized.startsWith('cni') ||
        normalized.startsWith('flannel') ||
        normalized.startsWith('tun') ||
        normalized.startsWith('tap') ||
        normalized.startsWith('utun') ||
        normalized.startsWith('wg') ||
        normalized.startsWith('tailscale') ||
        normalized.startsWith('zt') ||
        normalized.startsWith('vboxnet') ||
        normalized.startsWith('vmnet') ||
        normalized.startsWith('vethernet') ||
        normalized.startsWith('lxcbr') ||
        normalized.startsWith('ifb') ||
        normalized.startsWith('dummy');
  }

  Future<void> close() async {
    final server = _server;
    _server = null;
    await server?.close(force: true);
  }

  Future<void> _handleRequest(HttpRequest request) async {
    final response = request.response;
    response.headers
      ..set('X-Content-Type-Options', 'nosniff')
      ..set(HttpHeaders.cacheControlHeader, 'no-store');
    final remoteAddress = request.connectionInfo?.remoteAddress;
    if (remoteAddress == null || !_isLocalPeer(remoteAddress)) {
      response.statusCode = HttpStatus.notFound;
      await response.close();
      return;
    }
    if (request.method != 'GET' && request.method != 'HEAD') {
      response.statusCode = HttpStatus.methodNotAllowed;
      await response.close();
      return;
    }

    final segments = request.uri.pathSegments;
    if (segments.isEmpty || segments.first != _token) {
      response.statusCode = HttpStatus.notFound;
      await response.close();
      return;
    }

    try {
      if (segments.length == 1 ||
          (segments.length == 2 && segments[1].isEmpty)) {
        response.headers.contentType = ContentType.html;
        response.write(_siteHtml);
        await response.close();
        return;
      }
      if (segments.length == 3 &&
          segments[1] == 'api' &&
          segments[2] == 'state') {
        final payload = jsonEncode(_serializeSession(await readSession()));
        final bytes = utf8.encode(payload);
        final etag = '"${sha256.convert(bytes)}"';
        response.headers
          ..contentType = ContentType.json
          ..set(HttpHeaders.etagHeader, etag);
        if (request.headers.value(HttpHeaders.ifNoneMatchHeader) == etag) {
          response.statusCode = HttpStatus.notModified;
        } else {
          response.contentLength = bytes.length;
          if (request.method != 'HEAD') response.add(bytes);
        }
        await response.close();
        return;
      }
      if (segments.length == 4 && segments[1] == 'media') {
        final type = switch (segments[2]) {
          'audio' => QuestionMediaType.audio,
          'video' => QuestionMediaType.video,
          _ => null,
        };
        if (type == null) {
          response.statusCode = HttpStatus.notFound;
          await response.close();
          return;
        }
        final file = await resolveMedia(type, segments[3]);
        await _serveMedia(request, file, type);
        return;
      }
      response.statusCode = HttpStatus.notFound;
      await response.close();
    } on FileSystemException {
      try {
        response.statusCode = HttpStatus.notFound;
      } catch (_) {}
      await response.close();
    } on FormatException {
      try {
        response.statusCode = HttpStatus.notFound;
      } catch (_) {}
      await response.close();
    } catch (_) {
      try {
        response.statusCode = HttpStatus.internalServerError;
      } catch (_) {}
      await response.close();
    }
  }

  Future<void> _serveMedia(
    HttpRequest request,
    File file,
    QuestionMediaType type,
  ) async {
    final response = request.response;
    if (!await file.exists()) {
      response.statusCode = HttpStatus.notFound;
      await response.close();
      return;
    }
    final length = await file.length();
    final range = request.headers.value(HttpHeaders.rangeHeader);
    var start = 0;
    var end = length - 1;
    if (range != null) {
      final match = RegExp(r'^bytes=(\d*)-(\d*)$').firstMatch(range);
      if (match == null || (match[1]!.isEmpty && match[2]!.isEmpty)) {
        response.statusCode = HttpStatus.requestedRangeNotSatisfiable;
        response.headers.set(HttpHeaders.contentRangeHeader, 'bytes */$length');
        await response.close();
        return;
      }
      if (match[1]!.isEmpty) {
        final suffixLength = int.tryParse(match[2]!);
        if (suffixLength == null || suffixLength <= 0) {
          response.statusCode = HttpStatus.requestedRangeNotSatisfiable;
          response.headers.set(
            HttpHeaders.contentRangeHeader,
            'bytes */$length',
          );
          await response.close();
          return;
        }
        start = max(0, length - suffixLength);
      } else {
        start = int.parse(match[1]!);
        if (match[2]!.isNotEmpty) end = int.parse(match[2]!);
      }
      if (start >= length || end < start) {
        response.statusCode = HttpStatus.requestedRangeNotSatisfiable;
        response.headers.set(HttpHeaders.contentRangeHeader, 'bytes */$length');
        await response.close();
        return;
      }
      end = min(end, length - 1);
      response.statusCode = HttpStatus.partialContent;
      response.headers.set(
        HttpHeaders.contentRangeHeader,
        'bytes $start-$end/$length',
      );
    }
    response.headers
      ..set(HttpHeaders.acceptRangesHeader, 'bytes')
      ..contentType = ContentType.parse(_mediaContentType(file.path, type))
      ..contentLength = end - start + 1;
    if (request.method == 'HEAD') {
      await response.close();
      return;
    }
    await file.openRead(start, end + 1).pipe(response);
  }

  Map<String, Object?> _serializeSession(GameSession? session) {
    if (session == null) return {'session': null};
    final tokenPrefix = '/$_token';
    final activeTopic = session.activeTopic;
    final activeType = session.activeQuestionType;
    final activeQuestion = activeTopic == null
        ? null
        : activeType == ActiveQuestionType.easy
        ? activeTopic.easyQuestion
        : activeType == ActiveQuestionType.hard
        ? activeTopic.hardQuestion
        : null;
    return {
      'session': {
        'status': session.status.name,
        'languageCode': languageCode,
        'quizTitle': session.quiz.title,
        'activeTopicTitle': activeTopic?.title,
        'quizDescription': session.quiz.description,
        'activeTopicId': activeTopic?.id,
        'activeQuestionType': activeType.name,
        'activeQuestion': activeQuestion == null
            ? null
            : _serializeQuestion(activeQuestion, tokenPrefix),
        'topics': session.quiz.topics
            .map((topic) => _serializeTopic(topic, session))
            .toList(),
        'teams': session.teams
            .map((team) => {'name': team.name, 'score': team.score})
            .toList(),
        'winners': session.winners
            .map((team) => {'name': team.name, 'score': team.score})
            .toList(),
        'timer': {
          'deadlineEpochMilliseconds':
              session.questionTimerDeadlineEpochMilliseconds,
          'remainingMilliseconds': session.questionTimerRemainingMilliseconds,
          'durationSeconds': session.questionTimerDurationSeconds,
        },
        'style': _serializeStyle(presentationStyle),
      },
    };
  }

  Map<String, Object?> _serializeTopic(Topic topic, GameSession session) {
    final metadata = session.topicsMetadata[topic] ?? TopicMetadata.init();
    return {
      'id': topic.id,
      'title': topic.title,
      'easyStatus': metadata.easyQuestionMetadata.name,
      'hardStatus': metadata.hardQuestionMetadata.name,
    };
  }

  Map<String, Object?> _serializeQuestion(Question question, String prefix) => {
    'text': question.text,
    'media': _serializeMedia(question.media, prefix),
  };

  Map<String, Object?>? _serializeMedia(QuestionMedia? media, String prefix) {
    if (media == null) return null;
    return switch (media.type) {
      QuestionMediaType.image => {
        'type': media.type.name,
        'dataUrl':
            'data:image/${_imageExtension(media.fileName)};base64,'
            '${base64Encode(media.imageBytes ?? const [])}',
      },
      QuestionMediaType.audio => {
        'type': media.type.name,
        'url': '$prefix/media/audio/${Uri.encodeComponent(media.audioFileId!)}',
        'fileName': media.fileName,
      },
      QuestionMediaType.video => {
        'type': media.type.name,
        'url': '$prefix/media/video/${Uri.encodeComponent(media.videoFileId!)}',
        'fileName': media.fileName,
      },
    };
  }

  Map<String, Object?> _serializeStyle(PresentationStyle style) {
    final scheme = ColorScheme.fromSeed(
      seedColor: Color(style.seedColorValue),
      brightness: brightness,
    );
    final background = _resolveColor(
      style.backgroundColorValue,
      scheme.surface,
    );
    final card = _resolveColor(style.cardColorValue, scheme.primaryContainer);
    final easy = _resolveColor(style.easyStatusColorValue, scheme.primary);
    final hard = _resolveColor(
      style.hardStatusColorValue,
      scheme.errorContainer,
    );
    final completed = _resolveColor(
      style.completedStatusColorValue,
      scheme.surfaceContainerHighest,
    );
    final explicitText = style.textColorValue == null
        ? null
        : Color(style.textColorValue!);
    return {
      'background': _color(background),
      'card': _color(card),
      'cardText': _color(
        _resolveColor(
          style.cardTextColorValue,
          explicitText ?? _foregroundFor(card),
        ),
      ),
      'cardBorder': _color(
        _resolveColor(style.cardBorderColorValue, scheme.outlineVariant),
      ),
      'text': _color(explicitText ?? scheme.onSurface),
      'secondaryText': _color(
        _resolveColor(style.secondaryTextColorValue, scheme.onSurfaceVariant),
      ),
      'accent': _color(_resolveColor(style.accentColorValue, scheme.primary)),
      'easy': _color(easy),
      'easyText': _color(_foregroundFor(easy)),
      'hard': _color(hard),
      'hardText': _color(_foregroundFor(hard)),
      'completed': _color(completed),
      'completedText': _color(_foregroundFor(completed)),
      'fontFamily': switch (style.fontFamily.name) {
        'serif' => 'serif',
        'monospace' => 'monospace',
        _ => 'system-ui, sans-serif',
      },
      'titleScale': style.titleScale,
      'topicTitleScale': style.topicTitleScale,
      'questionScale': style.questionScale,
      'scoreScale': style.scoreScale,
      'radius': style.cardCornerRadius,
    };
  }

  static Color _resolveColor(int? override, Color fallback) =>
      override == null ? fallback : Color(override);

  static Color _foregroundFor(Color background) =>
      background.computeLuminance() > 0.179
      ? const Color(0xFF171717)
      : const Color(0xFFFFFFFF);

  static String _color(Color color) =>
      '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  static String _imageExtension(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    return switch (extension) {
      'jpg' || 'jpeg' => 'jpeg',
      'gif' => 'gif',
      'webp' => 'webp',
      _ => 'png',
    };
  }

  static String _mediaContentType(String path, QuestionMediaType type) {
    final extension = path.split('.').last.toLowerCase();
    return switch (extension) {
      'mp4' || 'm4v' => 'video/mp4',
      'webm' => 'video/webm',
      'mov' => 'video/quicktime',
      'mkv' => 'video/x-matroska',
      'avi' => 'video/x-msvideo',
      'mp3' => 'audio/mpeg',
      'm4a' => 'audio/mp4',
      'wav' => 'audio/wav',
      'ogg' || 'oga' || 'opus' => 'audio/ogg',
      'aac' => 'audio/aac',
      'flac' => 'audio/flac',
      _ => type == QuestionMediaType.video ? 'video/mp4' : 'audio/mpeg',
    };
  }

  static bool _isLocalPeer(InternetAddress address) =>
      address.isLoopback || _isPrivateIpv4(address);

  static bool _isPrivateIpv4(InternetAddress address) {
    if (address.type != InternetAddressType.IPv4 ||
        address.isLinkLocal ||
        address.isMulticast) {
      return false;
    }
    final bytes = address.rawAddress;
    return bytes[0] == 10 ||
        (bytes[0] == 172 && bytes[1] >= 16 && bytes[1] <= 31) ||
        (bytes[0] == 192 && bytes[1] == 168);
  }

  static String _createToken() {
    final random = Random.secure();
    return List.generate(
      24,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  static Future<File> _resolveStoredMedia(
    QuestionMediaType type,
    String fileId,
  ) async {
    final path = switch (type) {
      QuestionMediaType.audio => await VideoFileStorage.instance.resolveAudio(
        fileId,
      ),
      QuestionMediaType.video => await VideoFileStorage.instance.resolveVideo(
        fileId,
      ),
      QuestionMediaType.image => throw const FormatException(
        'Image media is embedded in the presentation data',
      ),
    };
    return File(path);
  }
}

const _siteHtml = r'''<!doctype html>
<html lang="ru">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
<meta name="theme-color" content="#121212"><title>QuizMaster</title>
<style>
:root{color-scheme:dark;--bg:#121212;--card:#242424;--card-text:#fff;--border:#555;--text:#fff;--muted:#bdbdbd;--accent:#d0bcff;--easy:#386a20;--easy-text:#fff;--hard:#6750a4;--hard-text:#fff;--completed:#424242;--completed-text:#fff;--radius:16px;--font:system-ui,sans-serif;--title-scale:1;--topic-scale:1;--score-scale:1}
*{box-sizing:border-box}body{margin:0;min-height:100vh;background:var(--bg);color:var(--text);font-family:var(--font)}main{max-width:1440px;min-height:100vh;margin:auto;padding:clamp(16px,4vw,48px);display:flex;flex-direction:column;justify-content:center}.loading,.error{text-align:center;font-size:1.3rem;color:var(--muted)}header{text-align:center;margin-bottom:clamp(18px,4vh,40px)}h1{font-size:calc(clamp(1.6rem,4vw,3rem)*var(--title-scale,1));color:var(--accent);margin:0 0 .4em}header p{color:var(--muted);font-size:clamp(.95rem,2vw,1.2rem);margin:0}.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,240px),320px));justify-content:center;gap:18px;flex:1;align-content:center}.topic{background:var(--card);color:var(--card-text);border:2px solid var(--border);border-radius:var(--radius);padding:clamp(16px,3vw,28px);text-align:center;box-shadow:0 5px 20px #0004;display:flex;flex-direction:column;justify-content:center;min-height:120px}.topic h2{font-size:calc(clamp(1.1rem,2vw,1.45rem)*var(--topic-scale,1));margin:0 0 14px}.chips{display:flex;justify-content:center;gap:10px}.chip{border-radius:999px;padding:6px 12px;background:var(--easy);color:var(--easy-text);font-weight:700}.chip.hard{background:var(--hard);color:var(--hard-text)}.chip.completed{background:var(--completed);color:var(--completed-text)}.scores{margin-top:26px;text-align:center}.scores-title{color:var(--muted);letter-spacing:.1em;font-size:.9rem}.teams{display:flex;flex-wrap:wrap;justify-content:center;gap:12px;margin-top:12px}.team{background:var(--card);border:1px solid var(--border);border-radius:var(--radius);padding:12px 18px;min-width:150px;display:flex;justify-content:space-between;gap:18px}.team strong{color:var(--accent);font-size:calc(1.25rem*var(--score-scale,1))}.question-wrap{text-align:center;width:100%;display:flex;flex-direction:column;align-items:center;gap:clamp(18px,4vh,38px)}.question-label{padding:10px 18px;border-radius:var(--radius);font-weight:700;background:var(--easy);color:var(--easy-text);font-size:clamp(1rem,2vw,1.4rem)}.question-label.hard{background:var(--hard);color:var(--hard-text)}.question{font-size:calc(clamp(1.7rem,5vw,3.8rem)*var(--question-scale,1));font-weight:600;line-height:1.35;white-space:pre-wrap;overflow-wrap:anywhere}.media{max-width:min(100%,900px);max-height:48vh;border-radius:var(--radius)}video,audio{width:min(100%,850px)}.timer{position:fixed;top:14px;right:14px;display:flex;align-items:center;gap:8px;background:var(--card);border:1px solid var(--border);border-radius:var(--radius);padding:10px 16px;color:var(--muted);font-variant-numeric:tabular-nums;line-height:1;white-space:nowrap}.timer strong{display:block;font-size:1.8rem;line-height:1;color:var(--accent)}.winner{text-align:center}.winner h1{font-size:clamp(2rem,7vw,5rem)}.winner-list{font-size:clamp(1.3rem,4vw,2.5rem);display:grid;gap:14px}.winner-list span{color:var(--accent)}@media(max-width:600px){main{justify-content:flex-start;padding:24px 16px}.grid{grid-template-columns:1fr;gap:12px}.topic{min-height:auto}.timer{position:static;align-self:flex-end;margin-bottom:12px}.question-wrap{margin:auto}.scores{margin-top:22px}}
</style></head><body><main id="app"><div class="loading">Загрузка презентации…</div></main>
<script>
const app=document.getElementById('app');let previous='';let currentSession=null;let labels={};let etag='';
const esc=value=>String(value??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
function setStyle(s){const r=document.documentElement.style;r.setProperty('--bg',s.background);r.setProperty('--card',s.card);r.setProperty('--card-text',s.cardText);r.setProperty('--border',s.cardBorder);r.setProperty('--text',s.text);r.setProperty('--muted',s.secondaryText);r.setProperty('--accent',s.accent);r.setProperty('--easy',s.easy);r.setProperty('--easy-text',s.easyText);r.setProperty('--hard',s.hard);r.setProperty('--hard-text',s.hardText);r.setProperty('--completed',s.completed);r.setProperty('--completed-text',s.completedText);r.setProperty('--radius',s.radius+'px');r.setProperty('--font',s.fontFamily);r.setProperty('--question-scale',s.questionScale);r.setProperty('--title-scale',s.titleScale);r.setProperty('--topic-scale',s.topicTitleScale);r.setProperty('--score-scale',s.scoreScale)}
function statusChip(label,status,hard){const done=status==='approved';return `<span class="chip ${done?'completed':hard?'hard':''}">${esc(label)}</span>`}
function mediaMarkup(media){if(!media)return '';if(media.type==='image')return `<img class="media" src="${media.dataUrl}" alt="">`;if(media.type==='video')return `<video class="media" src="${esc(media.url)}" controls playsinline preload="metadata"></video>`;return `<audio src="${esc(media.url)}" controls preload="metadata"></audio>`}
function words(code){return code==='ru'?{loading:'Загрузка презентации…',waiting:'Ожидание данных игры…',offline:'Нет соединения с ведущим. Повторное подключение…',winner:'Победитель',draw:'Ничья',time:'Время',easy:'Простой',hard:'Сложный',scores:'СЧЁТ КОМАНД'}:{loading:'Loading presentation…',waiting:'Waiting for game data…',offline:'Connection to the host lost. Reconnecting…',winner:'Winner',draw:'Draw',time:'Time',easy:'Easy',hard:'Hard',scores:'TEAM SCORES'}}
function render(s){labels=words(s.languageCode);document.documentElement.lang=s.languageCode;setStyle(s.style);if(s.status==='finish'){app.innerHTML=`<section class="winner"><h1>${s.winners.length>1?labels.draw:labels.winner}</h1><div class="winner-list">${s.winners.map(t=>`<div>${esc(t.name)} <span>${t.score}</span></div>`).join('')}</div></section>`;return}
if(s.activeTopicId!==null&&s.activeQuestion){const label=`${s.activeTopicTitle} · ${s.activeQuestionType==='easy'?labels.easy:labels.hard}`;app.innerHTML=`<div class="timer"><span class="timer-label">${esc(labels.time)}</span><strong id="time">--:--</strong></div><section class="question-wrap"><div class="question-label ${s.activeQuestionType==='hard'?'hard':''}">${esc(label)}</div><div class="question">${esc(s.activeQuestion.text)}</div>${mediaMarkup(s.activeQuestion.media)}</section>`;updateTimer(s.timer);return}
app.innerHTML=`<header><h1>${esc(s.quizTitle)}</h1><p>${esc(s.quizDescription)}</p></header><section class="grid">${s.topics.map(t=>`<article class="topic"><h2>${esc(t.title)}</h2><div class="chips">${statusChip(labels.easy,t.easyStatus,false)}${statusChip(labels.hard,t.hardStatus,true)}</div></article>`).join('')}</section>${s.teams.length?`<section class="scores"><div class="scores-title">${labels.scores}</div><div class="teams">${s.teams.map(t=>`<div class="team"><span>${esc(t.name)}</span><strong>${t.score}</strong></div>`).join('')}</div></section>`:''}`}
function updateTimer(t){const node=document.getElementById('time');if(!node)return;let remaining=t.deadlineEpochMilliseconds?Math.max(0,t.deadlineEpochMilliseconds-Date.now()):Math.max(0,t.remainingMilliseconds);const seconds=Math.ceil(remaining/1000);node.textContent=`${Math.floor(seconds/60).toString().padStart(2,'0')}:${(seconds%60).toString().padStart(2,'0')}`}
async function refresh(){try{const response=await fetch('api/state',{headers:etag?{'If-None-Match':etag}:{},cache:'no-store'});if(response.status===304){if(currentSession)updateTimer(currentSession.timer);return}if(!response.ok)throw new Error('Network error');etag=response.headers.get('ETag')||'';const payload=await response.json();if(!payload.session){labels=words('en');app.innerHTML=`<div class="loading">${labels.waiting}</div>`;previous='';currentSession=null;return}currentSession=payload.session;const next=JSON.stringify(currentSession);if(next!==previous){previous=next;render(currentSession)}else updateTimer(currentSession.timer)}catch(_){labels=words(currentSession?.languageCode||'en');app.innerHTML=`<div class="error">${labels.offline}</div>`;previous='';etag=''}finally{setTimeout(refresh,500)}}
refresh();
</script></body></html>''';
