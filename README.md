# Карго апп
 
Гадаадаас ирэх ачааг бүртгэж, явцыг хянах Flutter апп. Хэрэглэгч ачаагаа бүртгүүлж хянана, админ жинлэж, төлөвийг нь урагшлуулна.
 
## Оюутны код ба тариф
 
- Оюутны код: 21b1num0733
- Тариф: 2500 + 100 × 3 = **2800₮/кг**, хамгийн бага үнэ 3000₮
 
## Админы бүртгэл
 
- Утас: `99000000`
- Нууц үг: `Password99`
 
Админ бүртгэлийг Firebase Console дээр урьдчилан үүсгэсэн. Аппаас бүртгүүлсэн хүн үргэлж «Хэрэглэгч» ролетой.
 
## Ажиллуулах
 
```
flutter pub get
flutter test
flutter run
```
 
## APK ба видео
 
- APK: [app-release.apk](https://github.com/Oyuka015/cargo-app/releases/latest)
- Видео: MS Teams
- Build хийх: `flutter build apk --release`
 
## Хавтасны бүтэц
 
```
lib/
├── main.dart, app.dart   # эхлэл, provider, router-ийн холболт
├── core/                 # тариф, үнэ, validator, эрх ба төлөвийн дүрэм, router
├── models/               # AppUser, Parcel, ParcelStatus
├── data/                 # SQLite, Firebase-тэй ажилладаг repository-ууд
├── providers/            # AuthProvider, ParcelProvider
├── screens/              # дэлгэцүүд
└── widgets/              # давтан ашиглах widget-ууд
firestore.rules           # Firebase Security Rules
test/                     # unit ба widget тест
```
 
## Өгөгдөл хадгалалт
 
- **Firestore** нь үндсэн өгөгдөл. Эрхийг `firestore.rules`-ээр хамгаална.
- **SQLite** нь төхөөрөмж дээрх хуулбар. Ачаа ба төлөвийн түүхийг нэг transaction-д бичнэ, интернэтгүй үед эндээс харуулна.
- **Firebase Auth** нууц үгийг hash хэлбэрээр хадгална. Апп нууц үг хадгалахгүй.
 
## Нэмэлт сан ба шалтгаан
 
- `firebase_core`, `firebase_auth`, `cloud_firestore`: даалгаварт шаардсан Firebase, нэвтрэлт
- `sqflite`, `path`: SQLite ба түүний файлын зам
 
## Тест
 
22 unit, 3 widget тест:
 
- `rules_test.dart`: үнэ, validator, төлөвийн дүрэм, эрхийн шалгалт
- `route_guard_test.dart`: router-ийн хамгаалалт, нийт төлбөр, формат
- `parcel_filter_test.dart`: админы хайлт, шүүлт, төлөв бүрийн тоо
- `widget_test.dart`: нэвтрэх форм, хэрэглэгчийн жагсаалт, админы үнийн тооцоо
 
## Дэлгэцийн зураг
 
| Нэвтрэх | Миний ачаа | Ачаа нэмэх |
|---|---|---|
| <img src="screenshots/login.png" width="220"> | <img src="screenshots/list.png" width="220"> | <img src="screenshots/add.png" width="220"> |
 
| Дэлгэрэнгүй, түүх | Админы жагсаалт | Жин ба төлөв |
|---|---|---|
| <img src="screenshots/detail.png" width="220"> | <img src="screenshots/admin.png" width="220"> | <img src="screenshots/weight.png" width="220"> | 

## Лаб, AI ашигласан хэсэг
 
- Лекц болон лабын материалыг ашигласан.
- Claude: repository, provide, Security Rules, тест, README-ийн ноорогт ашигласан.
 
## Хийж амжаагүй зүйл
 
- Ачаа нэмэх, засах, төлөв солих үйлдэл интернэт шаардана (интернэтгүй үед зөвхөн харна)
 