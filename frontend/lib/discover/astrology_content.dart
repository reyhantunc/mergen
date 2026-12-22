/// Mergen'in özgün eğlence yazıları; gök olaylarından türetilmiş tahmin değildir.
/// Taşlar bu sayfanın dekoratif eşleştirmeleridir, evrensel karşılıklar değildir.
class SignEditorial {
  const SignEditorial(
    this.name,
    this.element,
    this.modality,
    this.stone,
    this.stoneNote,
    this.daily,
  );
  final String name, element, modality, stone, stoneNote, daily;
}

const signEditorials = <SignEditorial>[
  SignEditorial(
    'Koç',
    'Ateş',
    'Öncü',
    'Karnelyan',
    'Turuncu tonlarını başlangıç ve cesaret temasına eşleştirdik.',
    '''Bugünün Koç yorumunda öne çıkan konu, ilk adımı atma isteği ile karşındakine alan bırakmak arasındaki denge. Bir konuşmaya hemen çözüm getirmen kolay olabilir; yine de önce sorunun nasıl yaşandığını dinlemek daha sıcak bir temas kurmana yardımcı olabilir. İş ya da üretim tarafında bütün dosyaları aynı anda açmak yerine tek bir başlangıcı görünür kılmak üzerine düşünebilirsin. Tamamlanmamış bir iş, hemen başarısızlık anlamına gelmez; bazen iyi bir başlangıcın devamı için sakin bir ikinci oturum gerekir. Kişisel zamanında rekabetin olmadığı bir uğraşa yer açmak, günün hızından farklı bir ritim denemek olabilir. İçinden geçen ilk cümle ile gerçekten söylemek istediğin cümle aynı mı? Bu küçük aralık, cesaretini azaltmadan ifade biçimini yumuşatabileceğin bir alan bırakıyor.''',
  ),
  SignEditorial(
    'Boğa',
    'Toprak',
    'Sabit',
    'Pembe kuvars',
    'Yumuşak rengini rahatlık ve tanıdık dokular temasına eşleştirdik.',
    '''Boğa için bugünün odağı, alışılmış rahatlığın içinde gerçekten sana iyi gelen ile yalnızca alıştığın için sürdürdüğün şeyi ayırmak. Güne aynı düzenle başlamak hoş olabilir; fakat bir küçük değişikliğe yer vermek bütün düzenini kaybetmen anlamına gelmez. Yakın ilişkilerde sevgiyi yalnızca yapılacak işleri üstlenerek değil, neye ihtiyaç duyduğunu açıkça söyleyerek de ifade edebilirsin. Çalışırken yavaş ilerlediğini düşünürsen ortaya çıkan işin niteliğine de bak: görünmeyen hazırlık, sonucun bir parçasıdır. Buna karşılık bir ayrıntıyı sürekli düzeltmek, asıl işi teslim etmeyi geciktiriyor olabilir. Kişisel zamanını başkasının programındaki boşluğa göre değil, kendi isteğine göre ayırmayı düşün. Bugünün sorusu, huzuru korumak için her şeyi aynı tutmanın gerçekten gerekli olup olmadığı. Tanıdık bir ortamda bile yeni bir konuşma biçimi denenebilir.''',
  ),
  SignEditorial(
    'İkizler',
    'Hava',
    'Değişken',
    'Akik',
    'Katmanlı desenlerini birden çok bakış açısı temasına eşleştirdik.',
    '''İkizler yorumunda bugün merakın açtığı pencereler kadar, hangisinden bakmak istediğine karar vermek de önem kazanıyor. Bir mesajdan diğerine geçerken pek çok şey öğrenebilirsin; ancak bir konuşmayı sonuna kadar takip etmek farklı bir yakınlık yaratabilir. Birinin anlattığını kendi örneğinle hemen tamamlamadan önce biraz beklemeyi deneyebilirsin. İş ya da öğrenme tarafında yeni fikirleri kaydetmek ile hepsini bugün uygulamaya çalışmak ayrı işler. Önce birini seçmek, diğerlerinden vazgeçmek zorunda olduğun anlamına gelmiyor. Kişisel zamanında ekransız bir aralık bırakmak, zihnindeki seslerin hangisinin sana ait olduğunu fark etmek için bir fırsat olabilir. Bugünü tek bir tanımla kapatman gerekmiyor. Değişen fikrini açıkça anlatmak, karşı tarafın da seni daha rahat izlemesini sağlayabilir; tutarlılık bazen düşüncenin nasıl değiştiğini dürüstçe göstermektir.''',
  ),
  SignEditorial(
    'Yengeç',
    'Su',
    'Öncü',
    'Ay taşı',
    'Sedefli görünümünü hatıra ve ev hissi temasına eşleştirdik.',
    '''Yengeç için bugün tanıdık bir ses, yer ya da alışkanlık geçmişteki bir duyguyu hatırlatabilir. Bu çağrışımı bugünün gerçeğiyle hemen aynı saymak yerine aralarında biraz mesafe bırakabilirsin. Yakın birinden ilgi bekliyorsan onun bunu kendiliğinden anlamasını beklemek yerine küçük ve açık bir cümle kurmak daha anlaşılır olabilir. Çalışma tarafında çevrendekilerin ihtiyacını gözetmen kıymetli; kendi işinin zamanını da aynı özenle korumayı düşün. Herkesi rahat ettirmeye çalışırken kendi isteğin görünmez kalmasın. Kişisel alanda ev hissinin yalnızca bir mekân olmadığını, bazen güvendiğin bir sohbet ya da sana ait bir alışkanlık olduğunu fark edebilirsin. Bugünün sorusu, bir duyguyu sahiplenmek ile onun adına hemen karar vermek arasındaki fark. Hassasiyetini saklamadan, cevap vermek için kendine süre tanıman mümkün.''',
  ),
  SignEditorial(
    'Aslan',
    'Ateş',
    'Sabit',
    'Kaplan gözü',
    'Altın kahve çizgilerini görünürlük ve ifade temasına eşleştirdik.',
    '''Aslan yorumunda bugün görünür olmak ile gerçekten anlaşılmak arasındaki fark üzerinde durabilirsin. Bir fikrini anlatırken en etkileyici cümleyi bulmaktan önce neyi paylaşmak istediğini bilmek işini kolaylaştırabilir. İlişkilerde ilgi görmek hoş olsa da karşı tarafın küçük katkısını fark etmek sohbeti tek kişilik bir sahneden çıkarır. Çalışma ya da üretim alanında yaptığın işin değerini yalnızca gelen tepkilerle ölçmemeyi düşün. Henüz kimsenin görmediği bir hazırlık da emek sayılır. Bir sunum veya ortak iş varsa sorumluluğu paylaşmak, senin katkını küçültmek zorunda değil. Kişisel zamanında bir şeyde iyi görünmek zorunda olmadığın bir alan bırakabilirsin. Bugünün sorusu, takdir gelmediğinde de sürdürmek istediğin uğraşın hangisi olduğu. İçtenlik bazen güçlü görünmekten değil, neyi henüz bilmediğini rahatça söyleyebilmekten doğar.''',
  ),
  SignEditorial(
    'Başak',
    'Toprak',
    'Değişken',
    'Yeşim',
    'Sakin yeşil tonlarını düzen ve küçük ayrıntılar temasına eşleştirdik.',
    '''Başak için bugünün düşünme alanı, faydalı bir düzenleme ile bitmeyen düzeltme arasındaki çizgi. Bir işin eksiklerini hızla fark edebilirsin; önce zaten çalışan kısmını görmek, devam etmek için daha dengeli bir zemin sunabilir. Yakın birine yardım ederken öneri isteyip istemediğini sormak, iyi niyetinin eleştiri gibi duyulmasını önleyebilir. Üretim tarafında tamamlanma ölçütünü baştan belirlemek üzerine düşünebilirsin: hangi noktada bu iş yeterince açık ve kullanılabilir olacak? Her ayrıntının aynı önemde olmadığını kabul etmek özensizlik değildir. Kişisel zamanını da tamamlanması gereken bir görev listesine çevirmek zorunda değilsin. Bir molanın verimli olması gerekmiyor. Bugünün sorusu, kendine kullandığın dilin sevdiğin birine kullanacağın dil kadar nazik olup olmadığı. Küçük bir hata, bütün emeğinin adını değiştirmesin.''',
  ),
  SignEditorial(
    'Terazi',
    'Hava',
    'Öncü',
    'Lapis lazuli',
    'Koyu mavisini karşılıklı konuşma ve denge temasına eşleştirdik.',
    '''Terazi yorumunda bugün uyum ararken kendi tercihini görünür kılmak üzerine düşünebilirsin. İki tarafı anlamak değerli; ama her kararın herkesi aynı ölçüde memnun etmesi gerekmeyebilir. Bir buluşma ya da ortak iş konuşuluyorsa önce kendi uygunluğunu söylemek, sonradan sessiz bir kırgınlık biriktirmekten daha açık bir başlangıç olabilir. Çalışırken seçenekleri karşılaştırmaya ayırdığın zamanın bir sınırı olsun isteyebilirsin. Yeterli bilgiyle verilmiş küçük bir karar, kusursuz seçenek arayışından daha ilerletici olabilir. Yakın ilişkilerde nezaket ile belirsizliği birbirine karıştırmamaya dikkat edebilirsin; nazik bir hayır da ilişkiye saygıdır. Kişisel zamanında başkasının beğenisinden bağımsız bir seçim yapma alanı bırak. Bugünün sorusu, huzurun her anlaşmazlığı önlemek mi yoksa anlaşmazlık varken de konuşabilmek mi olduğu. Kendi sesin, ortak resmin dışında değil içinde yer alabilir.''',
  ),
  SignEditorial(
    'Akrep',
    'Su',
    'Sabit',
    'Obsidyen',
    'Koyu ve parlak yüzeyini derinlik ve mahremiyet temasına eşleştirdik.',
    '''Akrep için bugünün odağı, bir meselenin derinine bakarken bütün boşlukları tahminlerle doldurmamak. Bir mesaj kısa geldiyse bunun tek bir açıklaması olmayabilir; doğrudan sormak, sessizce anlam aramaktan daha az yorucu bir yol olabilir. Yakınlık kurarken her ayrıntıyı hemen paylaşmak zorunda değilsin, fakat sınırını anlaşılır biçimde söylemek karşındakinin de yerini bilmesini sağlar. İş tarafında yoğunlaştığın bir araştırma ya da dosya varsa ne zaman ara vereceğini önceden belirlemek üzerine düşünebilirsin. Bir konuyu önemsemek, onu günün tamamına yaymayı gerektirmez. Kişisel zamanında yalnız kalma isteğini bir ceza ya da geri çekilme mesajı gibi sunmadan anlatabilirsin. Bugünün sorusu, kontrol edemediğin bir ayrıntıyı şimdilik açık bırakmanın nasıl hissettirdiği. Güven, bazen her şeyi bilmekten değil bilinmeyenle açıkça konuşabilmekten oluşur.''',
  ),
  SignEditorial(
    'Yay',
    'Ateş',
    'Değişken',
    'Sodalit',
    'Mavi beyaz desenlerini ufuk ve öğrenme temasına eşleştirdik.',
    '''Yay yorumunda bugün yeni bir ihtimalin heyecanı ile elindeki işin gerektirdiği dikkat yan yana duruyor. İlgi duyduğun bir konuya dalmak keyifli olabilir; yine de yeni olanın her zaman daha uygun olan anlamına gelmediğini hatırlayabilirsin. Sohbetlerde açık sözlülüğüne biraz merak eklemek, karşındakini düzeltmeden anlamana alan açar. Bir görüşünü paylaşırken onun hangi deneyimden doğduğunu söylemek, büyük genellemelerden daha sıcak duyulabilir. Çalışma tarafında uzak hedefi bugünkü küçük sorumlulukla ilişkilendirmeyi düşün. Ufka bakarken önündeki basamağı görmek yolculuğu küçültmez. Kişisel zamanında plan yapmadığın bir aralık bırakmak mümkün; boşluk mutlaka yeni bir etkinlikle dolmak zorunda değil. Bugünün sorusu, özgürlük isteğinin nereye gitmek istediğini mi yoksa neden uzaklaşmak istediğini mi anlattığı. Bu iki cevap aynı olmayabilir ve ikisini de acele etmeden dinleyebilirsin.''',
  ),
  SignEditorial(
    'Oğlak',
    'Toprak',
    'Öncü',
    'Dumanlı kuvars',
    'Gri kahve tonlarını yapı ve adım adım ilerleme temasına eşleştirdik.',
    '''Oğlak için bugün sorumlulukları taşımak kadar onları nasıl paylaştırdığın da düşünmeye değer. Bir işi sen yapınca daha hızlı bitecek olabilir; fakat her seferinde üstlenmek uzun vadede tek seçenek haline gelmesin. Yakın ilişkilerde ilgini yalnızca çözüm üreterek değil, karşındakinin yanında durarak da gösterebilirsin. Her sohbetin sonunda bir eylem planı olması gerekmiyor. Çalışma tarafında ilerlemeyi yalnızca tamamlanan büyük başlıklarla ölçmek yerine korunan düzeni ve öğrenilen ayrıntıları da hesaba katmayı düşün. Beklemek bazen çalışmanın görünmeyen parçasıdır. Kişisel zamanında dinlenmeyi hak etmek için önce bütün işleri bitirmen gerektiği fikrini sorgulayabilirsin. Bugünün sorusu, kendi koyduğun ölçütlerin hâlâ bugünkü hayatına uyup uymadığı. Bir planı güncellemek vazgeçmek değildir; yolun koşullarını görerek yönünü daha bilinçli korumanın bir biçimi olabilir.''',
  ),
  SignEditorial(
    'Kova',
    'Hava',
    'Sabit',
    'Florit',
    'Bir arada görülen farklı renklerini özgünlük ve ortak fikir temasına eşleştirdik.',
    '''Kova yorumunda bugün alışılmış bir yönteme başka açıdan bakmak isteyebilirsin. Farklı bir fikir ortaya koymak kadar, onu başkalarının deneyebileceği kadar açık anlatmak da önem taşıyor. Ortak bir konuşmada herkesin aynı hızla düşünmesini beklememek, fikrinin daha iyi anlaşılmasına alan açabilir. Yakın ilişkilerde büyük ilkeleri tartışırken karşındaki kişinin o anki küçük ihtiyacını gözden kaçırmamayı düşün. Bazen haklı bir açıklamadan önce sade bir ilgi cümlesi duymak isteriz. Üretim tarafında yeni bir sistem kurmadan önce mevcut sistemin hangi parçasının gerçekten aksadığını belirlemek işini sadeleştirebilir. Kişisel zamanında bir gruba ait olmak ile kendi başına kalmak arasında tek bir seçim yapmak zorunda değilsin. Bugünün sorusu, farklı kalma isteğinin seni besleyen bir tercih mi yoksa yakınlıktan koruyan bir mesafe mi olduğu. Cevap her ortamda değişebilir.''',
  ),
  SignEditorial(
    'Balık',
    'Su',
    'Değişken',
    'Ametist',
    'Mor tonlarını düş ve iç dünya temasına eşleştirdik.',
    '''Balık için bugün duygulara kulak vermek ile başkalarının duygularını kendi sorumluluğun saymak arasındaki fark öne çıkıyor. Birinin sıkıntısını dinlemek değerli; onu hemen hafifletmek zorunda olduğunu düşünmek ise senin sınırlarını belirsizleştirebilir. Yakın bir konuşmada ne kadar zamanın ve dikkatin olduğunu açıkça söylemek ilgisizlik değildir. Çalışma ya da üretim tarafında sezgisel bir fikri görünür bir küçük taslağa dönüştürmek üzerine düşünebilirsin. İlk denemenin hayalindeki kadar geniş olmaması, fikrin değerini azaltmaz. Kişisel zamanında sessizliğe yer ayırmak istiyorsan bunu herkesten habersiz kaybolmak yerine anlaşılır biçimde paylaşabilirsin. Bugünün sorusu, bir hissin senden ne istediğini hemen bilmek zorunda olup olmadığın. Bazı duygular yalnızca fark edilmeye ihtiyaç duyar; onları hemen bir karara çevirmeden de gününe devam etmek mümkün olabilir.''',
  ),
];

const dailyLenses = [
  'Günün sonunda kendine şu soruyu bırakabilirsin: bugün hangi an beni kendi isteğime biraz daha yaklaştırdı? Cevabın büyük bir başarı olması gerekmiyor. Söylenmiş açık bir cümle, ertelenmemiş kısa bir mola veya tamamlanmış küçük bir bölüm de yeterli bir iz bırakabilir. Yarın aynı tempoda olmak zorunda değilsin; bugünkü deneyimini bir hüküm değil, kendini anlamaya yardımcı bir not olarak düşünebilirsin.',
  'Akşama doğru gününü başkalarının temposuyla karşılaştırmadan gözden geçirmeyi düşünebilirsin. Ne yaptığın kadar, neye isteyerek zaman ayırdığın da önemli bir ayrıntı olabilir. Bir konuşmada anlaşılmadığını hissettiysen onu hemen ilişkinin tamamına yaymak yerine hangi cümlenin eksik kaldığına bakabilirsin. Bugünü eksiksiz kapatmak zorunda değilsin; devam edebileceğin bir yer bırakmak da günlük hayatın doğal bir parçası.',
];

enum ReadingPeriod { daily, weekly, monthly }

DateTime turkeyDay(DateTime instant) {
  final local = instant.toUtc().add(const Duration(hours: 3));
  return DateTime.utc(local.year, local.month, local.day);
}

String astroDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';

class EditorialPeriod {
  EditorialPeriod(DateTime instant, ReadingPeriod period) {
    final day = turkeyDay(instant);
    switch (period) {
      case ReadingPeriod.daily:
        start = end = day;
      case ReadingPeriod.weekly:
        start = day.subtract(Duration(days: day.weekday - 1));
        end = start.add(const Duration(days: 6));
      case ReadingPeriod.monthly:
        start = DateTime.utc(day.year, day.month);
        end = DateTime.utc(day.year, day.month + 1, 0);
    }
  }
  late final DateTime start, end;
  String get label => start == end
      ? astroDate(start)
      : '${astroDate(start)} – ${astroDate(end)}';
}

String periodEditorial(int sign, DateTime instant, ReadingPeriod period) {
  if (period == ReadingPeriod.daily) return dailyEditorial(sign, instant);
  final scope = EditorialPeriod(instant, period);
  final index = scope.start.difference(DateTime.utc(1970)).inDays + sign;
  final text = period == ReadingPeriod.weekly
      ? weeklyEditorials[sign]
      : monthlyEditorials[sign];
  final lenses = period == ReadingPeriod.weekly ? weeklyLenses : monthlyLenses;
  return '$text\n\n${lenses[index % lenses.length]}';
}

const weeklyEditorials = [
  '''Koç için bu haftanın ana çizgisi, başlangıç enerjisini birkaç güne yayabilecek bir tempo kurmak. Haftanın başında hevesle kabul ettiğin işler ile gerçekten zaman ayırabileceklerin arasında bir ayrım yapabilirsin. Ortak bir işte herkesin senden aynı hızda davranmasını beklemek yerine görevlerin sırasını birlikte belirlemek daha anlaşılır bir zemin oluşturabilir. Hafta ortasında bir konuşmayı yeniden ele alman gerekirse bunu geri adım saymak zorunda değilsin; ilk anda görünmeyen bir ayrıntı sonradan önem kazanabilir. İlişkilerde kendi isteğini açık söylerken karşı tarafın düşünme süresine de yer bırakmayı düşünebilirsin. Haftanın sonuna kişisel bir alan ayırmak, bütün boşlukları yeni hedeflerle doldurmamak anlamına gelebilir. Asıl mesele hızını kaybetmek değil, hızının yönünü kendin seçebilmek.''',
  '''Boğa için bu hafta düzenin neyi kolaylaştırdığını, neyi yalnızca alışkanlık yüzünden sürdürdüğünü incelemek anlamlı olabilir. Haftanın ilk günlerinde işlerini tanıdık bir sıraya koymak rahatlatıcı bir çerçeve sunabilir; ama başkasının önerdiği farklı bir yöntem de denenmeye değer olabilir. Birlikte yaşadığın ya da çalıştığın insanlarla sorumlulukların görünmeyen kısmını konuşmayı düşünebilirsin. Sessizce yapılan işler bazen kendiliğinden oluyormuş gibi kabul edilir. Hafta ortasında bir tercih değişirse bütün planı bozulmuş saymak yerine hangi kısmın hâlâ işe yaradığını gözden geçirebilirsin. İlişkilerde yakınlığı yalnızca aynı şeyleri yapmakla değil, birbirinin değişen isteğine kulak vermekle de kurmak mümkün. Hafta sonunda kendine ayırdığın zamanı telafi işiyle doldurmak yerine gerçekten seçtiğin bir ritme bırakmak isteyebilirsin.''',
  '''İkizler için haftanın konusu, çok sayıdaki bağlantı arasından devam ettirmek istediklerini seçmek. İlk günlerde yeni bir sohbet, öğrenme başlığı ya da ortak fikir ilgini çekebilir; hepsine aynı anda söz vermeden önce haftanın boşluklarına bakabilirsin. Çalışma tarafında kısa bir özet bırakmak, bir gün sonra aynı konuya dönmeni kolaylaştırabilir. Hafta ortasında yanlış anlaşılmış bir mesaj varsa daha çok mesaj göndermek yerine daha açık bir konuşma seçeneğini düşünebilirsin. Yakın ilişkilerde eğlenceli sohbet ile gerçekten dinlenmiş hissetmek her zaman aynı şey olmayabilir. Birinin anlattığı ayrıntıyı sonradan hatırlamak, uzun bir açıklamadan daha sıcak bir temas kurabilir. Haftanın sonunda zihnini yeni bilgiyle doldurmak yerine sindirmeye alan açmak, merakını azaltmadan seçici olmanın bir yolu olabilir.''',
  '''Yengeç için bu hafta ait hissettiğin yerlerle kendi sınırların arasında daha açık bir ilişki kurmak öne çıkıyor. Haftanın başında aile, arkadaşlık veya ortak yaşam içindeki küçük beklentileri konuşmak üzerine düşünebilirsin. Herkesin ne istediğini sezmek zorunda değilsin; açık sorular bazen duygusal yükü hafifletir. Çalışma tarafında başkalarının acil işlerine ayırdığın zamanın kendi planını nasıl etkilediğini fark etmek yararlı olabilir. Hafta ortasında geçmiş bir konuşma aklına gelirse bugünkü kişiyi eski bir anın devamı gibi değerlendirmeden dinlemeyi deneyebilirsin. Yakınlık, her an ulaşılabilir olmakla ölçülmek zorunda değil. Hafta sonuna seni yalnızca sorumluluklarınla tanımlamayan bir zaman ayırmayı düşün. Kendi ihtiyacını söylemen, bağlılığını azaltmaz; ilişkinin daha karşılıklı kurulması için bir başlangıç olabilir.''',
  '''Aslan için haftanın odağı, tek başına parlamak yerine paylaşılan bir işin içinde kendi katkını görünür kılmak. İlk günlerde fikrini anlatırken bitmiş bir sonuç göstermek zorunda olmadığını hatırlayabilirsin. Henüz gelişen bir düşünceyi paylaşmak başkalarının katkısına da kapı açabilir. Hafta ortasında iş bölümü konuşuluyorsa hem üstlenmek istediklerini hem de sana uymayan kısmı açıkça ifade etmeyi düşün. İlişkilerde beklediğin takdiri doğrudan istemek ile sessizce gelmesini beklemek farklı deneyimler yaratabilir. Bir yakınını desteklerken onun kendi yöntemini denemesine alan bırakabilirsin. Haftanın sonunda görünür bir sonuç üretmeyen kişisel bir zaman da değer taşıyabilir. Kendini yalnızca ne kadar ilgi gördüğünle değil, hangi uğraşta daha içten hissettiğinle değerlendirmeyi deneyebilirsin.''',
  '''Başak için bu hafta tek tek işleri düzeltmekten çok, onları üreten düzenin sana uyup uymadığını görmek önemli olabilir. İlk günlerde yapılacaklar listesini uzatmak yerine gerçekten gerekli başlıkları ayırmayı düşünebilirsin. Bir görevin sahibi belirsizse onu sessizce üstlenmek yerine beklentiyi konuşmak daha sürdürülebilir bir paylaşım yaratabilir. Hafta ortasında geri bildirim verirken önce karşı tarafın neyi amaçladığını sormak, ayrıntıların bağlamını görmene yardımcı olabilir. İlişkilerde ilgini faydalı olmaya bağlamadan da gösterebilirsin; bazen dinlemek yeterli bir katkıdır. Haftanın sonuna geldiğinde tamamlanmayan her şeyi yeni haftaya bir kusur listesi gibi taşımamayı düşün. Kişisel zamanın bakım ve düzenleme işleri arasında kayboluyorsa kendine ayrılmış boş bir aralığı da planın gerçek bir parçası sayabilirsin.''',
  '''Terazi için bu hafta ortak kararların içinde kendi ağırlığını fark etmek üzerine kurulu. Haftanın başında bir plan konuşulurken önce herkesin isteğini toplamaya çalışabilirsin; kendi tercihini en sona bırakmamayı da düşün. Çalışma tarafında seçenekleri karşılaştırmak yararlı, fakat kararın ne zaman verileceğini bilmek belirsizliği azaltabilir. Hafta ortasında küçük bir anlaşmazlık çıkarsa onu ilişkinin uyumunu bozan bir hata gibi görmek zorunda değilsin. Farklı isteklerin açıkça konuşulması, uzlaşmanın gerçekten gönüllü olup olmadığını gösterir. Yakın birine ayırdığın zaman ile kendine ayırdığın zamanı aynı ciddiyetle koruyabilirsin. Hafta sonunda programı herkese göre değiştirmek yerine bir bölümünü olduğu gibi bırakmayı deneyebilirsin. Denge bazen eşit sayıda iş yapmak değil, yükün nasıl hissedildiğini karşılıklı olarak anlayabilmektir.''',
  '''Akrep için bu hafta dikkatini tek bir meseleye yoğunlaştırırken hayatın kalanını arka plana atmamak üzerine düşünebilirsin. İlk günlerde bir konunun nedenini anlamak isteyebilirsin; hangi bilgiye gerçekten sahip olduğunu, hangi kısmı yorumladığını ayırmak açıklık sağlayabilir. İş tarafında derin çalışacağın zaman ile ulaşılabilir olacağın zamanı belirtmek ortak ritmi kolaylaştırabilir. Hafta ortasında bir yakınlığın sınırları konuşuluyorsa her şeyi bir anda açmak yerine güven duyduğun ölçüde ilerleyebilirsin. Karşı tarafın da aynı hızda paylaşması gerekmiyor. Bir sessizliği hemen uzaklaşma işareti saymadan önce sorabileceğin basit bir soru olabilir. Hafta sonunda bütün haftayı çözümlemeye çalışmak yerine zihnini meşgul eden başlığa bilinçli bir ara vermek, önemini inkâr etmek değil ona ayırdığın yeri seçmek olabilir.''',
  '''Yay için bu hafta geniş plan ile günlük devamlılık arasında bir köprü kurmak öne çıkıyor. İlk günlerde yeni bir öğrenme ya da deneyim fikri aklına gelirse onu hemen büyük bir projeye dönüştürmeden önce neyi merak ettiğini netleştirebilirsin. Çalışma tarafında heyecan vermeyen küçük bir aşama, ileride istediğin hareket alanının altyapısı olabilir. Hafta ortasında bir tartışmada görüşünü savunurken başka deneyimlere de yer açmak, kendi fikrini zayıflatmak zorunda değil. Yakın ilişkilerde özgürlük ihtiyacını plansızlık olarak değil, anlaşılır bir tercih olarak anlatmayı düşünebilirsin. Ortak bir programa verdiğin söz ile kendi boş zamanın arasında açık bir sınır kurulabilir. Hafta sonunda yeni bir yere gitmek kadar, bulunduğun yeri farklı gözle tanımak da ufkunu genişleten bir deneyim olabilir.''',
  '''Oğlak için bu hafta başarıyı tek bir sonuç yerine sorumlulukların dağılımı üzerinden düşünmek anlamlı olabilir. İlk günlerde hangi görevin gerçekten sana ait olduğunu, hangisini alışkanlıkla taşıdığını ayırabilirsin. Çalışma tarafında yardım istemek veya bir aşamayı devretmek üzerine açık bir konuşma yapmak, işin niteliğini korumanın başka bir yolu olabilir. Hafta ortasında planın yavaşlaması halinde kendini daha sert bir takvime sokmadan önce bağımlılıkları gözden geçirmeyi düşün. İlişkilerde güven vermek kadar belirsizliğini paylaşmak da yakınlık kurar. Her soruya hazır cevabın olmak zorunda değil. Hafta sonuna yalnızca eksikleri kapatacak bir zaman gibi bakmamak isteyebilirsin. Yaptıklarını değerlendirmek için bir ölçüt seçerken, o ölçütün yaşamak istediğin hayatı mı yoksa yalnızca daha çok iş yapmayı mı desteklediğini sorabilirsin.''',
  '''Kova için bu hafta fikirlerin başkalarının gündelik deneyimiyle nasıl buluştuğunu görmek ön planda. İlk günlerde ortak bir yöntemi değiştirmek istiyorsan önce insanların mevcut düzende neyi korumak istediğini dinleyebilirsin. Çalışma tarafında küçük bir deneme, büyük bir sistem önerisinden daha anlaşılır bir başlangıç olabilir. Hafta ortasında bir grupta görüş ayrılığı yaşanırsa farklı düşünmeyi kişisel uzaklığa çevirmeden konuşmak üzerine düşünebilirsin. Yakın ilişkilerde yalnız kalma ihtiyacını anlatırken ne zaman yeniden bir araya gelmek istediğini de söylemek karşı taraf için açıklık yaratabilir. Bağımsızlık ile karşılıklılık birbirini dışlamak zorunda değil. Hafta sonunda herkese faydalı olmasını beklemediğin kişisel bir ilgiye zaman ayırmak, kendi sesini ortak gündemin dışında da duymanı sağlayan sade bir alan olabilir.''',
  '''Balık için bu hafta sezdiğin ihtiyaçlar ile açıkça konuşulmuş sorumlulukları birbirinden ayırmak önemli olabilir. İlk günlerde birinin senden ne beklediğini tahmin etmek yerine sormayı düşünebilirsin. Yakın ilişkilerde anlayış göstermek, her durumda kendi planından vazgeçmek anlamına gelmiyor. Çalışma tarafında dağınık bir fikri birkaç küçük aşamaya bölmek, hayal ettiğin bütüne yaklaşmayı kolaylaştırabilir. Hafta ortasında dikkatin bölünürse kendine daha fazla baskı yapmak yerine hangi koşulda rahat çalıştığını gözden geçirebilirsin. Bir konuşmadan sonra başkasının duygusunu uzun süre taşımak zorunda değilsin. Haftanın sonunda sessiz bir zaman arıyorsan bunu önceden paylaşman mümkün. Kendine ait ritmi korumak ile insanlara yakın olmak arasında kurulacak denge tek seferlik bir karar değil, zaman içinde yeniden konuşulabilen bir düzen olabilir.''',
];

const weeklyLenses = [
  'Bu haftayı tek bir iyi ya da kötü etiketiyle değerlendirmek yerine farklı günlerin farklı ihtiyaçlar taşıyabileceğini düşünebilirsin. İlk gün belirlediğin önceliği hafta ortasında yeniden gözden geçirmek tutarsızlık değildir. Son günlerde kendine şu iki soruyu bırak: hangi konuşma daha açık hale geldi, hangi iş gereğinden fazla yer kapladı? Bir sonraki haftaya taşımak istediğin küçük bir alışkanlığı seçmek yeterli olabilir. Her başlığı aynı anda değiştirmek veya bütün ilişkileri aynı hızda ilerletmek zorunda değilsin.',
  'Haftanın değerlendirmesini yalnızca biten işlerin sayısıyla yapmak yerine neye isteyerek katıldığını da hatırlayabilirsin. Bir başlığı ertelemek bazen başka birine gerçek zaman ayırmak anlamına gelir. Ortak planların varsa son günleri beklemeden kısa bir durum konuşması yapmak belirsizliği azaltabilir. Kendinle ilgili notun ise şu olabilir: bu düzenin hangi kısmını sürdürmek, hangi kısmını hafifletmek istiyorum? Cevabın küçük kalması sorun değil; bir haftanın deneyimi bütün hayatın için kesin bir karar vermeni gerektirmiyor.',
];

const monthlyEditorials = [
  '''Koç için bu ayın teması, girişimlerin arkasında kalacak bir devamlılık kurmak. Ayın başında yeni bir hedef seçerken yalnızca başlangıç heyecanını değil, tekrar gerektiren kısmını da hesaba katabilirsin. Çalışma ya da üretim tarafında ilk aşamayı bitirmek ile sürdürülebilir bir düzen kurmak farklı beklentiler ister. Ayın ortasına doğru bir yöntemi değiştirmek gerekirse bunu cesaretinin azalması gibi görmeden hangi bilginin değiştiğine bakabilirsin. İlişkilerde hızlı yakınlık kurmak kadar, karşı tarafın gündelik ritmini öğrenmek de önem kazanabilir. Kendi isteğini dile getirirken ortak zamanın nasıl paylaşılacağını konuşmak daha sağlam bir çerçeve sunabilir. Kişisel alanda her boşluğu bir meydan okumaya çevirmek zorunda olmadığını hatırlayabilirsin. Ayın son bölümünde devam ettirmek istediğin tek bir işe bak: bu uğraş seni yalnızca sonuca mı, sürecine de mi çekiyor? Bazen yeni bir başlangıç aramadan mevcut bir işe ikinci kez hevesle dönebilmek, hareket isteğine daha geniş bir anlam kazandırır.''',
  '''Boğa için bu ayın odağı, sana güven veren düzeni korurken onun değişmesine de izin vermek. Ayın başında gündelik alışkanlıklarını gözden geçirirken neyin gerçekten dinlendirdiğini, neyin yalnızca tanıdık olduğunu ayırabilirsin. Çalışma tarafında her adımı aynı yöntemle sürdürmek yerine bir bölümde başka bir yol denemek bütün yapıyı bozmak zorunda değil. Ayın ortasında ortak sorumluluklar üzerine konuşmak, emeğin görünmeyen kısmını daha anlaşılır hale getirebilir. Yakın ilişkilerde istikrarın hep aynı davranışı tekrarlamak olmadığını; bazen değişen bir ihtiyaca cevap vermek olduğunu düşünebilirsin. Kişisel zamanını yalnızca işlerden kalan aralıklara yerleştirmek yerine baştan ona da yer ayırmak isteyebilirsin. Ayın son bölümünde biriktirdiğin planlardan hangisinin hâlâ sana ait olduğuna bak. Bir şeyi uzun süredir sürdürmüş olmak tek başına sürdürme zorunluluğu yaratmaz. Yeni bir tercihi küçük ölçekte denemek, alıştığın zeminden kopmadan kendine daha uygun bir ritim bulmanın yollarından biri olabilir.''',
  '''İkizler için bu ay farklı ilgilerin arasında bir bağ kurmak üzerine düşünmek anlamlı olabilir. Ayın başında birden çok fikir seni çağırıyorsa hepsini aynı takvime yerleştirmek yerine hangisinin araştırma, hangisinin uygulama aşamasında olduğunu ayırabilirsin. Çalışma ya da öğrenme tarafında notlarını geri dönebileceğin bir biçimde tutmak, yarım kalan başlıkların tekrar yük gibi görünmesini önleyebilir. Ayın ortasında bir görüşünün değiştiğini fark edersen bunu saklamak yerine nasıl değiştiğini anlatmayı düşünebilirsin. Yakın ilişkilerde sürekli yeni konu açmak kadar aynı konuyu derinleştirmek de bağ kurmanın bir yolu olabilir. Kişisel zamanında her sessizliği bilgiyle doldurmak zorunda değilsin; düşüncenin kendi hızında toparlanacağı boşluklar bırakabilirsin. Ayın son bölümünde hangi merakın sende kalıcı bir iz bıraktığına bak. Daha az konuya dönmek daha az meraklı olmak anlamına gelmez. Bir meseleyi başka birinin deneyimi üzerinden yeniden dinlemek, zaten bildiğini sandığın yerde de yeni bir pencere açabilir.''',
  '''Yengeç için bu ayın teması, yakınlık kurduğun alanlarda kendine de yer açmak. Ayın başında aile, arkadaşlık ya da ortak yaşam içindeki beklentiler değişiyorsa her şeyi sezgisel olarak dengelemek yerine açık konuşmaları tercih edebilirsin. Çalışma tarafında başkalarının işini kolaylaştırırken kendi önceliklerinin ne zaman ele alınacağını da belirlemek üzerine düşünebilirsin. Ayın ortasında geçmişten gelen bir alışkanlığın artık bugünkü ihtiyacını karşılamadığını fark etmek mümkün; buna bağlılığının yanlış olduğu anlamını vermek zorunda değilsin. İlişkilerde hatıraları paylaşmak kadar yeni deneyimler için küçük alanlar açmak da yakınlığı canlı tutabilir. Kişisel zamanını kimseye açıklayamadığın bir kaçış değil, anlaşılır bir tercih haline getirmek isteyebilirsin. Ayın son bölümünde kendine şu soruyu sor: ait hissetmek için ne kadar uyum sağlıyorum, ne kadar kendim olarak kalabiliyorum? Cevabın tek bir sınır çizgisi olmayabilir. Farklı insanlarla farklı mesafeler kurmak, hepsine aynı biçimde yetişmeye çalışmaktan daha dürüst bir ilişki düzeni oluşturabilir.''',
  '''Aslan için bu ay görünür bir hedefin arkasındaki kişisel isteği yeniden tanımak üzerine kurulu. Ayın başında bir çalışma ya da üretim planı yaparken onu kimin göreceğinden önce senin neden yapmak istediğini yazılı ya da zihinsel olarak netleştirebilirsin. Ayın ortasında ortak bir işte roller değişirse katkının yalnızca en önde olmakla ölçülmediğini hatırlayabilirsin. Başkasının iyi fikrine yer vermek kendi ifadenin değerini azaltmak zorunda değil. Yakın ilişkilerde takdir beklentini anlaşılır biçimde konuşmak, görülmediğini hissettiğin yerde sessiz bir sınav hazırlamaktan daha açık olabilir. Kişisel zamanında sonuç göstermediğin bir uğraşa izin vermek isteyebilirsin; her deneyim paylaşılabilir bir hikâyeye dönüşmek zorunda değil. Ayın son bölümünde hangi durumlarda daha içten, hangi durumlarda daha gösterişli davrandığına bak. Bu ikisi bazen birlikte olabilir, bazen ayrışabilir. Kendi değerini yalnızca dışarıdan gelen tepkiyle tarif etmeden başkalarıyla bağ kurmanın yollarını aramak, ifade alanını daha esnek hale getirebilir.''',
  '''Başak için bu ayın ana sorusu, kurduğun düzenin hayatını destekleyip desteklemediği. Ayın başında bir liste hazırlıyorsan yapılacaklar kadar yapılmasına gerek olmayanları da ayırmayı düşünebilirsin. Çalışma tarafında küçük iyileştirmeler değerli olsa da her sorunun bireysel çabayla çözülemeyebileceğini fark etmek önemli olabilir. Ayın ortasında ortak işlerin kurallarını konuşmak, sürekli son düzeltmeyi yapan kişi haline gelmeni önleyebilir. Yakın ilişkilerde sevgiyi faydalı olmakla eşitlemeden, yalnızca birlikte bulunmanın da bir karşılığı olduğunu hatırlayabilirsin. Birinin kendi yöntemini denemesine izin vermek, onu önemsemediğin anlamına gelmez. Kişisel zamanını geliştirilmesi gereken yeni bir alan gibi görmek yerine olduğu haliyle yaşamaya yer ayırabilirsin. Ayın son bölümünde kendine koyduğun ölçütlerden hangisinin esneyebileceğini gözden geçir. Daha az başlıkla ilerlemek özensizlik değil, gerçekten önem verdiğin şeye dikkatini ayırma biçimi olabilir. Bitmiş bir işte küçük bir kusur görmek ile bütün emeği kusurlu saymak arasındaki farkı korumayı düşünebilirsin.''',
  '''Terazi için bu ay ortaklıkların içindeki karşılıklılığı yeniden okumak anlamlı olabilir. Ayın başında bir karar gündeme gelirse herkesin beklentisini uzlaştırmadan önce kendi isteğini de açıkça tanımlamayı düşünebilirsin. Çalışma tarafında görevlerin kâğıt üzerinde eşit görünmesi ile günlük yükün eşit hissedilmesi farklı olabilir. Ayın ortasında bu ayrımı konuşmak, daha sonra birikecek belirsizlikleri azaltabilir. Yakın ilişkilerde uyumun her zaman aynı fikirde olmak anlamına gelmediğini hatırlayabilirsin. Nazikçe söylenmiş bir itiraz, gönülsüzce verilen bir onaydan daha güvenilir bir temas kurabilir. Kişisel zamanında bir seçimi yalnızca beğenileceği için değil, gerçekten sana uyduğu için yapma alanı bırakabilirsin. Ayın son bölümünde hangi anlaşmaların hâlâ gönüllü hissettirdiğine bak. Bir düzeni yeniden konuşmak, geçmişte verdiğin değeri silmez. Değişen ihtiyacını anlatmak ve karşı tarafınkini duymak, dengenin sabit bir nokta değil sürekli bakım isteyen bir ilişki biçimi olduğunu görmene yardımcı olabilir.''',
  '''Akrep için bu ayın odağı, derinleşmek istediğin konulara sınırları belli bir yer ayırmak. Ayın başında bir çalışma ya da araştırma seni içine çekiyorsa hangi sorunun peşinde olduğunu belirlemek gereksiz ayrıntılarda kaybolmanı önleyebilir. Ayın ortasında öğrendiklerin ilk düşünceni değiştirirse bunu kontrol kaybı gibi görmek yerine bilginin gelişmesi olarak değerlendirebilirsin. Yakın ilişkilerde mahremiyetin ile açıklık ihtiyacın arasında tek bir doğru oran olmak zorunda değil. Ne paylaşmak istediğini ve hangi konuda zamana ihtiyaç duyduğunu söylemek, sessizce sınanmış bir güvenden daha anlaşılır bir başlangıç olabilir. Kişisel zamanında bütün yaşadıklarını çözümlemeye ara vermek isteyebilirsin. Bir meseleyi şimdilik açık bırakmak onu önemsiz saymak değildir. Ayın son bölümünde hangi bağların seni sürekli tetikte tuttuğuna, hangilerinde daha rahat konuşabildiğine bak. Bu gözlem hemen kesin bir karar istemez. Kendi sınırlarını ve beklentilerini anlaşılır hale getirmek, yakınlığın yoğunluğunu değil niteliğini düşünmek için bir alan açabilir.''',
  '''Yay için bu ayın teması, uzak bir ufku bugünkü hayatınla ilişkilendirmek. Ayın başında yeni bir hedef ya da öğrenme konusu seçerken onun neden çekici geldiğini sorgulayabilirsin. Gerçekten merak ettiğin şey ile mevcut rutinden uzaklaşma isteğin aynı noktaya işaret etmeyebilir. Çalışma tarafında hedefin heyecanını küçük tekrarlarla desteklemek, özgürlük alanını daraltmak yerine onun altyapısını kurabilir. Ayın ortasında fikir alışverişlerinde kendi deneyiminin herkes için aynı anlamı taşımadığını hatırlamak sohbeti zenginleştirebilir. Yakın ilişkilerde birlikte plan yapmak ile her an birlikte olmak farklı şeyler; hareket alanını açık konuşarak paylaşabilirsin. Kişisel zamanında her boşluğu yeni bir deneyimle doldurmamak isteyebilirsin. Ayın son bölümünde hangi merakın devamını getirmek istediğine, hangi planın yalnızca güzel bir ihtimal olarak kalabileceğine bak. Her fikri gerçekleştirmek zorunda olmadan da dünyaya açık kalmak mümkün. Bir yerde biraz daha uzun durmak bazen daha uzağa gitmek kadar yeni bir şey öğretebilir.''',
  '''Oğlak için bu ayın odağı, hedeflerin ile taşıdığın sorumlulukların birbirine ne kadar uyduğunu görmek. Ayın başında bir plan kurarken yalnızca sonuca değil, o sonuca ulaşmak için nasıl bir gündelik hayat yaşayacağına da bakabilirsin. Çalışma tarafında her aşamayı kendin kontrol etmek yerine ortak ölçütler belirlemek sorumluluğu daha anlaşılır paylaşmanın bir yolu olabilir. Ayın ortasında geciken bir başlığı ele alırken dış koşullar ile kendi tercihlerini birbirinden ayırmayı düşünebilirsin. Yakın ilişkilerde güvenilir olmak her zaman güçlü görünmek anlamına gelmiyor; kararsızlığını veya yorgunluğunu anlaşılır biçimde paylaşmak da güven kurabilir. Kişisel zamanını bütün işlerin bittiği belirsiz bir geleceğe ertelememek isteyebilirsin. Ayın son bölümünde ilerlemeyi hangi ölçütle değerlendirdiğine bak. Daha çok şey yapmak ile sana uygun bir düzen kurmak aynı sonuç olmayabilir. Artık işe yaramayan bir hedefi güncellemek, geçmiş emeğini inkâr etmek değil bugünün koşullarını ciddiye almak olarak da düşünülebilir.''',
  '''Kova için bu ayın ana çizgisi, özgün fikirlerin gündelik ilişkilerle nasıl buluştuğunu görmek. Ayın başında bir sistemi değiştirmek istiyorsan önce o sistemin kimler için ne işe yaradığını anlamak üzerine düşünebilirsin. Çalışma tarafında küçük, gözlenebilir bir deneme büyük bir öneriyi başkaları için daha erişilebilir hale getirebilir. Ayın ortasında ortak bir grupta farklı düşünceler ortaya çıkarsa fikir ayrılığını kişilerin değerine ilişkin bir hükme dönüştürmemeyi deneyebilirsin. Yakın ilişkilerde bağımsızlık ihtiyacını anlatırken bağ kurma isteğini de görünür kılmak, mesafenin nasıl anlaşılacağını değiştirebilir. Kişisel zamanında herkese faydalı bir sonuç üretmeyen ilgilerine yer ayırabilirsin; sırf sana ilginç gelmesi de yeterli bir neden olabilir. Ayın son bölümünde hangi topluluklarda kendi sesini rahatça kullanabildiğine bak. Ait olmak için tamamen benzemek veya farklı olmak için sürekli karşı çıkmak zorunda değilsin. Başkalarıyla ortak bir zemin kurarken kendi yaklaşımını korumanın daha sade yollarını arayabilirsin.''',
  '''Balık için bu ayın teması, iç dünyandaki genişliği gündelik hayatta taşınabilir bir biçime dönüştürmek. Ayın başında çok sayıda duygu veya fikir aynı anda beliriyorsa hepsine hemen anlam vermek zorunda olmadığını hatırlayabilirsin. Çalışma tarafında bir hayali küçük aşamalara ayırmak onun değerini azaltmaz; aksine nereden başlayacağını görünür kılabilir. Ayın ortasında bir başkasının ihtiyacı senin planınla çakışırsa öncelikleri açıkça konuşmayı düşünebilirsin. Yakınlık, her durumda kendinden vazgeçmekle ölçülmek zorunda değil. Birinin duygusunu anlaman, onun bütün yükünü üstlenmen gerektiği anlamına gelmiyor. Kişisel zamanında sessizliği yalnızca yorulduğunda sığındığın bir alan değil, düzenli olarak seçebildiğin bir zaman haline getirmek isteyebilirsin. Ayın son bölümünde hangi uğraşların seni dağıttığına, hangilerinin daha bütün hissettirdiğine bak. Bu ayrım kesin bir etiket istemez. Bir alışkanlığı küçük ölçekte değiştirmek, hayal gücünü korurken günün sınırlarını daha anlaşılır kurmanın yollarından biri olabilir.''',
];

const monthlyLenses = [
  'Bu ayı tek bir sonuçla kapatmak zorunda değilsin. Başlangıçta önemli görünen bir başlık zamanla yerini başka bir ihtiyaca bırakabilir. Ayın ortasında kısa bir değerlendirme yaparken kendine yüklediğin beklentilerin hâlâ gerçekçi olup olmadığına bakabilirsin. Son günlerde ise sonraki aya taşımak istediğin bir alışkanlığı ve geride bırakmak istediğin bir yükü ayırmayı düşünebilirsin. Bunu kesin bir söz haline getirmek gerekmiyor. Ortak planlarında karşındaki insanların da değişebileceğini hesaba katmak, kendi programına gösterdiğin özeni ilişkilerine de yaymanın bir yolu olabilir. Küçük ve konuşulabilir kararlar, büyük ama belirsiz niyetlerden daha anlaşılır bir başlangıç sunabilir.',
  'Ayın bütün günlerini aynı tempoda yaşamak zorunda olmadığını hatırlayabilirsin. İlk bölümde kurduğun planın orta bölümde değişmesi, bütün ayın boşa geçtiği anlamına gelmez. Son günlerde yalnızca tamamlanan işleri değil, daha açık hale gelen beklentileri de değerlendirmene katabilirsin. Kendine şu soruyu bırak: gelecek ayın düzeninde neye gerçekten yer açmak istiyorum? Cevabın herkesin görebileceği bir başarı olmak zorunda değil. Daha anlaşılır bir sınır, daha gönüllü bir ortaklık veya kişisel zamana ayrılmış küçük bir alan da önemli olabilir. Bu gözlemleri kendine kesin etiketler koymak yerine yeniden bakabileceğin notlar olarak saklayabilirsin.',
];

String dailyEditorial(int sign, DateTime instant) {
  final day = instant.toUtc().add(const Duration(hours: 3));
  final index = DateTime.utc(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime.utc(1970)).inDays;
  return '${signEditorials[sign].daily}\n\n${dailyLenses[(index + sign) % dailyLenses.length]}';
}
