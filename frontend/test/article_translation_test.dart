import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mergen_frontend/api.dart';
import 'package:mergen_frontend/article_detail.dart';
import 'package:mergen_frontend/article_translation.dart';
import 'api_test.dart' show fictionalArticle;

Map<String,dynamic> english({String status='ready'}) => {
  ...fictionalArticle,
  'sourceName':'CISA KEV',
  'title':'Microsoft Windows 11 CVE-2026-12345',
  'summary':'English source summary.',
  'originalLanguage':'en',
  'translation':{'status':status,'language':'tr','title':status=='ready'?'Microsoft Windows 11 CVE-2026-12345 güvenlik açığı':null,'summary':status=='ready'?'Türkçe kaynak özeti.':null,'engine':'local-test'},
};
void main(){
  testWidgets('detail shows translated and original title and summary in two columns',(t) async {
    t.view.physicalSize=const Size(1440,1000);t.view.devicePixelRatio=1;
    addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(MaterialApp(home:ArticleDetailPage(article:Article.fromJson(english()))));
    expect(find.text('Microsoft Windows 11 CVE-2026-12345 güvenlik açığı'),findsOneWidget);
    expect(find.text('Microsoft Windows 11 CVE-2026-12345'),findsOneWidget);
    expect(find.text('English source summary.'),findsOneWidget);
    expect(find.text('Türkçe kaynak özeti.'),findsOneWidget);
    expect(find.text('Türkçe · Otomatik çeviri'),findsOneWidget);
    expect(t.getTopLeft(find.text('English source summary.')).dx,
      isNot(t.getTopLeft(find.text('Türkçe kaynak özeti.')).dx));
    expect(t.takeException(),isNull);
  });

  testWidgets('missing translated summary never claims publisher omitted original',(t) async {
    final json=english();
    (json['translation'] as Map<String,dynamic>)['summary']=null;
    await t.pumpWidget(MaterialApp(home:Scaffold(body:ArticleBilingualPreview(article:Article.fromJson(json),showSummary:true))));
    expect(find.text('Türkçe kısa açıklama henüz hazır değil. Özgün açıklama yanında korunuyor.'),findsOneWidget);
    expect(find.text('English source summary.'),findsOneWidget);
  });

  for(final status in ['pending','error','unavailable']) {
    testWidgets('$status preserves original without fabricated translated content',(t) async {
      await t.pumpWidget(MaterialApp(home:Scaffold(body:ArticleBilingualPreview(article:Article.fromJson(english(status:status)),showSummary:true))));
      expect(find.text('English source summary.'),findsOneWidget);
      expect(find.text('Microsoft Windows 11 CVE-2026-12345'),findsOneWidget);
      expect(find.text('Türkçe kaynak özeti.'),findsNothing);
      expect(find.text('Türkçe · Otomatik çeviri'),findsOneWidget);
      expect(find.byType(Switch),findsNothing);
      expect(t.takeException(),isNull);
    });
  }
  testWidgets('narrow large text keeps both languages visible without overflow',(t) async {
    t.view.physicalSize=const Size(360,900);t.view.devicePixelRatio=1;
    addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(MaterialApp(builder:(context,child)=>MediaQuery(data:MediaQuery.of(context).copyWith(textScaler:TextScaler.linear(2)),child:child!),home:ArticleDetailPage(article:Article.fromJson(english()))));
    expect(find.text('English source summary.'),findsOneWidget);
    expect(find.text('Türkçe kaynak özeti.'),findsOneWidget);
    expect(t.takeException(),isNull);
  });
  test('legacy English payload inferred while original IDs and metadata stay exact',(){
    final json=english()..remove('originalLanguage')..remove('translation');
    final a=Article.fromJson(json);
    expect(a.isEnglish,isTrue);expect(a.translationReady,isFalse);
    expect(a.id,json['id']);expect(a.title,json['title']);
    expect(a.summary,json['summary']);expect(a.cveId,json['cveId']);
    expect(a.url.toString(),json['url']);
  });
}