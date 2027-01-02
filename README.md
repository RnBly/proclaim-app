# Proclaim - 성경 읽기 및 묵상 앱

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![GitHub Pages](https://img.shields.io/badge/GitHub%20Pages-222222?style=for-the-badge&logo=github&logoColor=white)

**매일의 말씀 읽기와 묵상을 돕는 성경 앱**

[🌐 라이브 데모](https://rnbly.github.io/proclaim-app/) | [📖 문서](#-주요-기능) | [🚀 시작하기](#-시작하기)

</div>

---

## 📖 소개

Proclaim은 성경읽기표를 기반으로 한 체계적인 성경 읽기와 개인 묵상 기록을 지원하는 Flutter 웹 앱입니다.

### ✨ 주요 특징

- 📖 **말씀 묵상**: 큐티인 본문을 날짜에 맞춰 표시
- 📅 **말씀 통독**: 맥체인 성경읽기표의 하루 네 본문을 한 페이지에서 이어 읽기
- 💬 **오늘의 본문 공유**: 카카오톡에 붙여넣을 본문 안내를 한 번에 복사
- 🌙 **한 달 통독**: 30일 시편·구약·신약 통독과 진도 표시
- 🌐 **다국어 지원**: 한글 개역개정, 영문 ESV, 일본어 口語訳, 역본 대조
- ✍️ **묵상 기록**: 구절별 하이라이트 및 개인 묵상 작성
- 📱 **홈 화면 추가**: 휴대폰 홈 화면에 앱 아이콘으로 추가 가능
- 🔐 **소셜 로그인**: Google, 카카오 로그인 지원

---

## 🎯 주요 기능

### 1. 📖 일일 성경 읽기
- 오늘 날짜의 본문을 자동으로 표시하고, 다른 날짜도 선택 가능
- 1페이지 **말씀 묵상(큐티인)**, 2페이지 **말씀 통독(맥체인)**
- 위쪽 탭을 누르거나 좌우로 밀어 페이지 전환
- 맥체인은 읽기표 순서대로 네 본문을 이어서 표시
- 본문 이름과 구절은 선택한 역본에 맞춰 표시
- 구절 선택 및 복사

### 2. 💬 오늘의 본문 공유
홈 화면 위쪽의 날짜를 누르고 **본문 목록 복사**를 누르면, 고른 날짜의 안내문이 복사됩니다. 안내문은 `[1월 1일 (금) 오늘의 말씀]`으로 시작합니다.
큐티인·맥체인 본문 목록과 사이트 주소가 함께 들어갑니다.

### 3. 🌙 한 달 통독
- 1일~30일 통독 계획
- 시편 / 구·신약 페이지 분리
- 읽은 진도를 퍼센트와 달력으로 확인

### 4. 📚 성경 본문 모드
- 창세기 1장부터 시작
- 장별 전체 본문 읽기
- 책/장 자유 선택
- 좌우 스와이프로 장 이동

### 5. ✍️ 묵상 기능
- 구절별 색상 하이라이트 (5가지 색상)
- 개인 묵상 기록, 수정 및 삭제
- 하이라이트된 구절 길게 눌러 묵상 확인

### 6. ⚙️ 사용자 설정
- 번역 선택: **기준 역본**과 함께 볼 **비교 역본**을 따로 선택 (비교 역본은 없음 가능)
- 책 이름/본문 글씨 크기 조절
- **저장**과 **로그아웃** 버튼은 창 아래에 고정되어 항상 보임

---

## 🛠️ 기술 스택

### Frontend
- **Flutter Web** - UI 프레임워크
- **SharedPreferences** - 로컬 설정 저장

### Backend & Data
- **Firebase Authentication** - 사용자 인증
- **Cloud Firestore** - 묵상 데이터 저장
- **Google Sheets** - 읽기 계획 데이터 (공개 시트를 CSV로 읽음, API 키 불필요)
- **GitHub Pages** - 정적 호스팅

### Development
- **GitHub Actions** - CI/CD 자동 배포
- **Android Studio** - 개발 환경

---

## 📂 프로젝트 구조

```
proclaim-app/
├── lib/
│   ├── main.dart                 # 앱 진입점
│   ├── screens/                  # 화면
│   │   ├── home_screen.dart      # 메인 화면 (큐티인·맥체인)
│   │   ├── monthly_reading_screen.dart  # 한 달 통독
│   │   ├── bible_reader_screen.dart     # 성경 본문 모드
│   │   └── login_screen.dart     # 로그인 화면
│   ├── widgets/                  # 재사용 위젯
│   │   ├── bible_page.dart       # 성경 본문 페이지 표시
│   │   ├── reading_tab_bar.dart  # 말씀 묵상 / 말씀 통독 탭
│   │   ├── social_login_button.dart     # 카카오·구글 공식 규정 로그인 버튼
│   │   ├── settings_dialog.dart  # 설정 (글씨 크기/역본/로그아웃)
│   │   ├── reading_mode_dialog.dart     # 읽기 모드 선택 (성경 본문/한 달 통독)
│   │   ├── reading_calendar_dialog.dart # 한 달 통독 진도 달력
│   │   ├── date_picker_dialog.dart      # 날짜 선택
│   │   ├── bible_selection_dialog.dart  # 성경 책/장 선택
│   │   ├── translation_dialog.dart      # 번역 선택 (기준 역본/비교 역본)
│   │   ├── copy_dialog.dart      # 구절을 복사할 역본 선택
│   │   ├── verse_selection_dialog.dart  # 묵상할 구절 선택
│   │   ├── color_selection_dialog.dart  # 하이라이트 색상 선택
│   │   ├── highlight_options_dialog.dart   # 하이라이트한 구절 메뉴
│   │   ├── meditation_action_buttons.dart  # 묵상 작업 버튼
│   │   ├── meditation_writing_dialog.dart  # 묵상 작성
│   │   └── meditation_view_dialog.dart     # 묵상 조회
│   ├── services/                 # 비즈니스 로직
│   │   ├── bible_service.dart    # 성경 본문·읽기표 불러오기
│   │   ├── reading_plan.dart     # 본문 표기 해석, 본문 안내문 작성
│   │   ├── verse_copy.dart       # 선택한 구절을 복사용 글로 정리
│   │   ├── auth_service.dart     # 인증 관리
│   │   ├── meditation_service.dart  # 묵상 관리
│   │   └── preferences_service.dart # 설정 관리
│   ├── models/                   # 데이터 모델
│   │   ├── bible_book.dart
│   │   ├── bible_reading.dart
│   │   ├── bible_version.dart    # 역본 목록, 번역 선택
│   │   └── meditation.dart
│   └── config/                   # 설정 파일
│       ├── app_colors.dart       # 로그인·시작 화면 색상
│       ├── meditation_colors.dart   # 하이라이트 색상
│       ├── firebase_config.dart  # Firebase 웹 앱 설정
│       ├── kakao_config.dart     # 카카오 앱 설정
│       └── secrets.dart          # 시트 ID·주소 (Git 제외, 배포 때 자동 생성)
├── assets/                       # 리소스
│   ├── bible.json                # 한글 성경 (개역개정)
│   ├── bible_esv.json            # 영문 성경 (ESV)
│   ├── bible_ja.json             # 일본어 성경 (口語訳, 고른 사람만 내려받음)
│   ├── qtin_plan.csv             # 큐티인 본문 (시트를 못 읽을 때 사용)
│   ├── mcheyne_plan.csv          # 맥체인 읽기표 (시트를 못 읽을 때 사용)
│   ├── fonts/                    # 구글 로그인 버튼 글꼴
│   └── images/                   # 앱 로고, 구글 로고
├── test/
│   ├── reading_plan_test.dart    # 읽기표·안내문 테스트
│   └── bible_version_test.dart   # 역본·번역 선택·복사 테스트
├── web/                          # 웹 설정
│   ├── index.html
│   ├── icons/                    # 앱 아이콘
│   └── manifest.json             # 홈 화면 추가 설정
└── .github/
    └── workflows/
        └── deploy.yml            # 자동 배포 설정
```

---

## 🚀 시작하기

### 📋 사전 요구사항

- Flutter SDK (3.0.0 이상)
- Dart SDK
- Android Studio / VS Code
- Firebase 프로젝트
- 카카오 개발자 앱

### 🔧 설치 및 실행

1. **저장소 클론**
```bash
git clone https://github.com/RnBly/proclaim-app.git
cd proclaim-app
```

2. **의존성 설치**
```bash
flutter pub get
```

3. **환경 설정**

`lib/config/secrets.dart` 파일 생성:
```dart
class Secrets {
  static const String SPREADSHEET_ID = 'YOUR_SPREADSHEET_ID';

  static const String MONTHLY_READING_SHEET = '1month';
  static const String MONTHLY_PSALMS_SHEET = '1month_ps';

  static const String BIBLE_JSON_URL =
      'https://raw.githubusercontent.com/RnBly/proclaim-app/main/assets/bible.json';
  static const String BIBLE_ESV_JSON_URL =
      'https://raw.githubusercontent.com/RnBly/proclaim-app/main/assets/bible_esv.json';

  static String getSheetCsvUrl(String sheetName) {
    return 'https://docs.google.com/spreadsheets/d/$SPREADSHEET_ID/gviz/tq?tqx=out:csv&sheet=$sheetName';
  }
}
```

4. **로컬 실행**
```bash
flutter run -d chrome
```

5. **빌드**
```bash
flutter build web --release --base-href "/proclaim-app/"
```

6. **테스트**
```bash
flutter test test/reading_plan_test.dart test/bible_version_test.dart
```

---

## 🔑 외부 서비스 설정

### Firebase 설정
1. [Firebase Console](https://console.firebase.google.com/)에서 프로젝트 생성
2. Authentication 활성화 (Google, 익명)
   - 카카오 로그인은 Firebase 익명 인증을 함께 사용합니다.
3. Firestore Database 생성
4. 웹 앱 등록 후 구성 정보를 `lib/config/firebase_config.dart`에 입력
5. Authentication → Settings → 승인된 도메인에 배포 도메인 추가

### Google Sheets
1. 스프레드시트에 `QTin`, `MCheyne`, `1month`, `1month_ps` 탭 생성
2. 공유 설정을 "링크가 있는 모든 사용자"로 변경
3. 스프레드시트 ID를 `secrets.dart`에 입력

### Kakao 로그인
1. [Kakao Developers](https://developers.kakao.com/)에서 앱 생성
2. JavaScript 키 발급
3. 플랫폼 설정에 웹 사이트 도메인 등록
4. 키를 `lib/config/kakao_config.dart`에 입력

### 로그인 버튼 디자인
버튼의 색, 로고, 문구는 각 회사 규정을 따릅니다. 바꾸기 전에 먼저 확인하세요.
- [카카오 로그인 디자인 가이드](https://developers.kakao.com/docs/latest/ko/kakaologin/design-guide)
- [Google 로그인 브랜드 가이드라인](https://developers.google.com/identity/branding-guidelines)

---

## 📊 데이터 구조

### Google Sheets (읽기 계획)

앱은 탭 이름으로 시트를 읽으므로 **탭 이름을 바꾸면 안 됩니다.** 시트를 고치면 다시 배포하지 않아도 앱에 반영됩니다.

| 탭 | 내용 | 형식 |
|---|---|---|
| `QTin` | 큐티인 본문 | `날짜, 본문` |
| `MCheyne` | 맥체인 읽기표 | `날짜, 본문1, 본문2, 본문3, 본문4` |
| `1month` | 한 달 통독 (구약·신약) | |
| `1month_ps` | 한 달 통독 (시편) | |

```
QTin
2027-01-01 | 열왕기상 1:1-10

MCheyne
01-01 | 창세기 1장 | 마태복음 1장 | 에스라 1장 | 사도행전 1장
```

큐티인 본문은 `QTin` 탭에 날짜와 본문을 직접 입력합니다.

### Firestore (묵상 데이터)
```javascript
users/{userId}/meditations/{meditationId}
{
  id: string,
  userId: string,
  verses: [
    { book: string, chapter: number, verse: number, text: string }
  ],
  content: string,
  highlightColor: string,  // yellow, blue, red, green, orange
  createdAt: string,       // ISO 8601
  updatedAt: string        // ISO 8601
}
```

---

## 🚢 배포

### GitHub Pages 자동 배포

`main` 브랜치에 올리면 바로 실제 사이트에 배포됩니다.

```bash
git push origin main
```

GitHub Actions가 `secrets.dart`를 만들고 빌드한 뒤 `gh-pages` 브랜치에 배포합니다.
별도의 Repository Secrets는 필요 없고, 저장소 설정에서 Actions의 쓰기 권한만 켜져 있으면 됩니다.

배포 후 브라우저 캐시 때문에 새 버전이 보이기까지 10분 정도 걸릴 수 있습니다.

---

## 📱 PWA 설치

### iOS (Safari)
1. Safari에서 앱 접속
2. 공유 버튼 탭
3. "홈 화면에 추가" 선택

### Android (Chrome)
1. Chrome에서 앱 접속
2. 메뉴 → "홈 화면에 추가"
3. 설치 확인

> 이미 추가한 바로가기는 아이콘이 바뀌지 않습니다. 삭제한 뒤 다시 추가하세요.

---

## 🎨 커스터마이징

### 색상 변경
- 묵상 하이라이트 색상: `lib/config/meditation_colors.dart`
- 로그인·시작 화면 배경: `lib/config/app_colors.dart`

### 글꼴 크기 기본값
`lib/services/preferences_service.dart`:
```dart
static const double defaultTitleSize = 24.0;
static const double defaultBodySize = 20.0;
```

---

## 🐛 트러블슈팅

### 문제: 성경 본문이 표시되지 않음
**해결**: `assets/bible.json`, `assets/bible_esv.json` 파일 확인

### 문제: Google Sheets 데이터 로드 실패
**해결**: 
1. 스프레드시트 공유 설정 확인 (링크가 있는 모든 사용자)
2. 탭 이름이 `QTin`, `MCheyne`, `1month`, `1month_ps`인지 확인
3. 브라우저 콘솔에서 CORS 오류 확인

### 문제: 새 버전이 보이지 않음
**해결**: 10분 정도 기다린 뒤 새로고침

### 문제: Firebase 인증 오류
**해결**:
1. Firebase Console에서 도메인 승인 목록 확인
2. `localhost`, `127.0.0.1`, 배포 도메인 추가
3. OAuth 리디렉션 URI 확인

---

## 📝 라이선스

이 프로젝트는 개인 사용 및 학습 목적으로 제작되었습니다.

- **성경 텍스트**: 
  - 한글: 대한성서공회 개역개정
  - 영문: ESV (English Standard Version)
  - 일본어: 聖書 口語訳 (日本聖書協会)
- **읽기표**: 맥체인 성경읽기표, 큐티인 본문 일정
- **글꼴**: Google Sans (SIL Open Font License, `assets/fonts/GoogleSans-OFL.txt`)

---

## 🤝 기여

기여를 환영합니다! 

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit your Changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the Branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📧 연락처

프로젝트 관련 문의: [GitHub Issues](https://github.com/RnBly/proclaim-app/issues)

---

## 🙏 감사의 말

- 성경읽기표를 제공해주신 분들께
- Flutter 및 Firebase 커뮤니티
- 성경 번역 제공: 대한성서공회, Crossway (ESV)

---

<div align="center">

**Made with ❤️ for daily Bible reading**

⭐ Star this repo if it helped you!

</div>