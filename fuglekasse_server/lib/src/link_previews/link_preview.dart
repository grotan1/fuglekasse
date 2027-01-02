import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../birdhouses/birdhouse_access.dart';
import '../birdhouses/newest_snapshot.dart';
import '../generated/protocol.dart';
import '../pictures/picture_address.dart';
import '../pictures/picture_store.dart';
import '../settings/settings_store.dart';
import 'link_preview_texts.dart';

/// What Messenger, Facebook and others show about a link to Fuglekasse.
class LinkPreview {
  const LinkPreview({
    required this.title,
    required this.description,
    required this.pictureUrl,
    this.url,
  });

  /// For the page of the box with this [slug], or the start page without it.
  ///
  /// A private box gets the same as one that does not exist, also when the admin
  /// asks, since a preview is made to be shown to others.
  static Future<LinkPreview> find(Session session, String? slug) async {
    final texts = LinkPreviewTexts.of(
      (await loadSettings(session)).alertLanguage,
    );
    final box = slug == null
        ? null
        : await BirdhouseAccess.findVisible(session, slug);
    if (box == null || box.visibility != BirdhouseVisibility.public) {
      return LinkPreview(
        title: _siteName,
        description: texts.boxes,
        pictureUrl: _ownPicture(session),
      );
    }

    final newest = await newestSnapshot(session, box.id!);
    final description = box.description?.trim() ?? '';
    return LinkPreview(
      title: box.name,
      description: description.isEmpty ? texts.oneBox : description,
      // Some apps do not show large files.
      pictureUrl: newest == null
          ? _ownPicture(session)
          : pictureAddress(session, box, newest, PictureSize.medium),
      url: webAddress(session, '/box/${box.slug}'),
    );
  }

  static const _siteName = 'Fuglekasse';

  /// The picture in fuglekasse_web/web, for when there is none from a box.
  static String _ownPicture(Session session) =>
      webAddress(session, '/preview.png');

  final String title;
  final String description;
  final String pictureUrl;

  /// The address of the page, if it is known to exist.
  final String? url;

  /// The web page [html] with this preview in it.
  String addTo(String html) {
    // No <title>. The app adds its own, and the browser would go on showing this.
    final tags = [
      _tag('name', 'description', description),
      _tag('property', 'og:site_name', _siteName),
      _tag('property', 'og:type', 'website'),
      _tag('property', 'og:title', title),
      _tag('property', 'og:description', description),
      _tag('property', 'og:image', pictureUrl),
      if (url case final url?) _tag('property', 'og:url', url),
      _tag('name', 'twitter:card', 'summary_large_image'),
    ];
    final end = html.indexOf('</head>');
    return end < 0
        ? html
        : html.replaceRange(end, end, '  ${tags.join('\n  ')}\n');
  }

  static String _tag(String kind, String name, String content) =>
      '<meta $kind="$name" content="${_attribute.convert(content)}">';

  /// The admin can write anything in the name and the description of a box.
  static const _attribute = HtmlEscape(HtmlEscapeMode.attribute);
}
