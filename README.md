# 영진전문대학교 홈페이지 (PWA)

비공식 예시 홈페이지입니다. 웹사이트이면서, 휴대폰 홈 화면에 추가하면 앱처럼 쓸 수 있습니다(PWA).
로그인·게시판은 Supabase를 사용합니다. DB 구조는 schema.sql 참고.

## 내 컴퓨터에서 실행 (로컬)

index.html을 더블클릭해도 화면은 열리지만, 앱 기능(서비스 워커)은 웹 서버로 열어야 동작합니다.
프로젝트 폴더에서 아래 중 하나를 실행하세요.

- Python: python3 -m http.server 8000 (Windows는 python -m http.server 8000)
- Node.js: npx serve .

그다음 브라우저에서 http://localhost:8000 을 엽니다.

## iPhone에 앱으로 설치

1. iPhone Safari로 https://dor2717.github.io/yeungjin-homepage/ 를 엽니다. (크롬 등 다른 브라우저가 아닌 Safari)
2. 아래 공유 버튼(네모에서 화살표가 나온 모양)을 누릅니다.
3. 홈 화면에 추가를 누르고 이름을 확인한 뒤 추가합니다.
4. 홈 화면의 영진전문대 아이콘으로 실행합니다. 주소창 없이 전체 화면으로 열립니다.

## 파일

- index.html: 화면, 로그인, 게시판
- manifest.webmanifest: 앱 이름, 아이콘, 색상
- sw.js: 서비스 워커 (화면 껍데기만 캐시, 로그인·게시판 데이터는 항상 서버에서 가져옴)
- icon.svg: 앱 아이콘 (iPhone 홈 화면 아이콘은 index.html 코드가 그려서 연결)
- schema.sql: Supabase 테이블, 보안 정책

## 알아둘 점

- 게시판 글은 인터넷 연결이 있어야 보고 쓸 수 있습니다. 오프라인에서는 기본 화면만 표시됩니다.
- 앱스토어에 올리려면 Apple 개발자 계정과 Mac이 필요하며, 이 방식(PWA)과는 별개입니다.
- 배포 후 앱에 반영이 안 보이면 앱을 완전히 종료했다가 다시 여세요.
