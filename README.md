# 모에박스 JSP 쇼핑몰

JSP가 MySQL에서 읽은 상품으로 페이지를 렌더링한다. 검색과 카테고리 필터, 장바구니 패널, 로그인 창은 브라우저의 JavaScript로 동작한다. CSS·이미지·JavaScript가 모두 WAR에 포함된다.

## Eclipse에서 실행

1. JDK 17 이상, Eclipse Enterprise Java and Web Developers, Tomcat 9, MySQL 8을 준비한다.
2. MySQL에서 프로젝트의 `schema.sql`을 새 과제용 DB에 한 번 실행한다.
3. Eclipse의 **File → Import → Maven → Existing Maven Projects**에서 이 프로젝트의 `pom.xml`이 있는 폴더를 선택한다.
4. **Servers → New Server**에서 Apache Tomcat v9.0을 추가하고 `moebox-api` 프로젝트를 선택한다. Tomcat의 **Modules** 탭에서 경로가 `/moebox-api`인지 확인한다.
5. Tomcat 서버 편집기의 **Open launch configuration → Environment**에 아래 값을 추가한다.

   | 이름 | 값 |
   | --- | --- |
   | `MOEBOX_DB_URL` | `jdbc:mysql://localhost:3306/moebox` |
   | `MOEBOX_DB_USER` | MySQL 사용자명 |
   | `MOEBOX_DB_PASSWORD` | 위 계정의 비밀번호 |
   | `MOEBOX_ADMIN_KEY` | 상품 관리 화면에서 입력할 키 |

6. Tomcat을 시작하고 `http://localhost:8080/moebox-api/`를 연다. Tomcat에서 다른 포트를 지정했다면 해당 포트를 사용한다.

## 시연

마이페이지에서 닉네임을 설정하려면 MySQL에서 `migrations/023-profile-nickname.sql`을 실행한다.

브라우저 로그인 유지를 사용하려면 MySQL에서 `migrations/022-remember-login.sql`을 실행한다.

모의 주문 내역과 배송 예정일을 저장하려면 MySQL에서 `migrations/021-demo-orders.sql`을 실행한다.

My Box에서 계정별 소장품 사진을 등록하려면 MySQL에서 `migrations/020-my-box.sql`을 실행한다.

상품 사진이 포함된 오리지널 굿즈 6종을 추가하려면 MySQL에서
`migrations/003-original-goods.sql`을 실행한다. 새 DB에서는 먼저 `schema.sql`을 실행한다.
도키도키굿즈 참고 상품은 `migrations/004-sakamoto-catalog-sample.sql`로 추가한다.
이어서 `migrations/005-new-arrivals.sql`을 실행하면 상품 관리에서 신상품 표시를 설정할 수 있다.
피규어 카탈로그는 `migrations/006-figure-catalog.sql`로 추가한다.
계정별 찜 목록을 사용하려면 `migrations/007-product-favorites.sql`을 실행한다.
추가 피규어 두 종과 이누야사 상품명 변경은 `migrations/008-figure-catalog-additions.sql`로 적용한다.
베타 피규어는 `migrations/009-beta-figure.sql`로 추가한다.

- 화면 하단에서 **상품 관리**를 열고 관리자 키를 입력한다. 상품을 등록·조회·수정·삭제하면 고객용 상품 목록에도 반영된다.
- 로그인 창에서 회원가입하거나 로그인한다. 고객 계정은 MySQL에 저장된다.
- 장바구니에 상품을 담고 수량을 변경한다. 장바구니는 브라우저의 Tomcat 세션에 연결된다.

배너의 쿠폰 문구와 하단 일부 링크는 기존 디자인 시안의 요소다.


## 커뮤니티

기존 모에박스 DB를 사용한다면 MySQL에서 `migrations/001-community.sql`을 실행한다. 새 DB에서는 `schema.sql`이 커뮤니티 테이블도 만든다.

쇼핑몰 메뉴의 **커뮤니티**에서 자유게시판과 상품 후기를 볼 수 있다. 로그인하면 글, 상품별 별점 후기, 댓글을 등록할 수 있다. 수정과 삭제는 작성자에게만 표시된다.

### JSP 화면 파일

각 화면의 JSP 파일에서 화면 구성과 표시할 데이터를 확인할 수 있다.

### 메뉴별 실행 주소

`index.jsp`는 `home.jsp`로 연결하고 `new.jsp`, `best.jsp`, `categories.jsp`, `collection.jsp`, `events.jsp`, `community.jsp`는 각각 별도 화면이다. 로그인·회원가입·장바구니·상품 관리는 각각 `login.jsp`, `signup.jsp`, `cart.jsp`, `admin.jsp`에서 열린다.

상단 메뉴 마크업은 각 화면 JSP에 있다. 전체 메뉴를 바꿀 때는 각 화면에 같은 변경을 반영한다. 상품 목록의 베스트 및 한정판은 기존 시안의 추천 상품으로 구성된다.

화면별 스타일은 `src/main/webapp/assets/pages/`에서 JSP와 같은 이름의 CSS를 수정한다. 공통 메뉴는 `site.css`, 공통 상품 카드 스타일은 `catalog.css`에 있다.

### 게시글 첨부와 정렬

기존 DB에는 `migrations/002-community-images.sql`을 추가로 적용한다.
자유게시판의 작성·수정 화면에서 JPG, PNG, GIF를 한 장당 최대 4MB, 게시글당 최대 5장까지 첨부할 수 있다.
최근 추가한 이미지가 1번이다. 인기순은 댓글 수가 많을수록 먼저 표시하며 동률이면 최근 글이 앞선다.

JDBC 연결 코드는 `src/main/webapp/WEB-INF/db.jsp`에 있다.
`MOEBOX_DB_URL`을 생략하면 `jdbc:mysql://localhost:3306/moebox`를 사용한다.
MySQL 계정과 비밀번호는 Eclipse의 Tomcat 실행 환경 변수에 설정한다.
