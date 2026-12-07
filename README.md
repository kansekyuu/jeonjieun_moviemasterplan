# 12/15 촬영 마스터플랜

GitHub Pages에 올리는 팀 촬영 일정 페이지예요. 체크, 추가한 일정, 자료실 파일은 Supabase(무료)에 저장되고 팀원 모두에게 실시간으로 반영돼요.

```
index.html          페이지 본체 (기본 일정, 체크리스트, 스태프는 여기서 수정)
config.js           Supabase 주소와 키 (4단계에서 채움)
supabase/setup.sql  Supabase에 한 번 실행할 설정
```

---

## 1. Supabase 프로젝트 만들기

1. https://supabase.com 에 가입하고 로그인해요. GitHub 계정으로 가입하면 편해요.
2. **New project**를 눌러요.
   - Name: 아무거나 (예: `masterplan`)
   - Database Password: 자동 생성된 걸 그대로 쓰고, 따로 적어 두세요.
   - Region: **Northeast Asia (Seoul)**
3. 프로젝트가 만들어질 때까지 1~2분 기다려요.

## 2. 설정 SQL 실행하기

1. 왼쪽 메뉴에서 **SQL Editor**를 누른 뒤 **New query**를 눌러요.
2. `supabase/setup.sql` 내용을 전부 복사해서 붙여넣어요.
3. 맨 위의 `'여기에-팀-코드'`를 팀원끼리 쓸 코드로 바꿔요. 예: `'seom1215'`
4. **Run**을 눌러요. `Success. No rows returned`가 나오면 끝이에요.

## 3. 익명 로그인 켜기

팀원이 회원가입 없이 **이름 + 팀 코드**만으로 참여하게 하려면 이 설정이 필요해요.

1. 왼쪽 메뉴에서 **Authentication**을 누르고, 그 안의 **Sign In / Providers**로 가요.
2. **Allow anonymous sign-ins**를 켜고 저장해요.

## 4. config.js에 주소와 키 넣기

1. 왼쪽 아래 **Project Settings**를 누르고 **API**(또는 **Data API**, **API Keys**)로 가요.
2. 두 가지를 복사해요.
   - **Project URL**: `https://xxxx.supabase.co`
   - **anon public** 키: `eyJ...`로 시작하는 긴 문자열
3. `config.js`에 붙여넣어요.

```js
window.MP_CONFIG = {
  SUPABASE_URL: "https://xxxx.supabase.co",
  SUPABASE_ANON_KEY: "eyJ..."
};
```

> anon public 키는 GitHub에 공개돼도 괜찮아요. 데이터는 팀 코드를 입력한 사람만 읽고 쓸 수 있게 2단계에서 막아 뒀어요.
> **service_role 키는 절대 넣지 마세요.**

## 5. GitHub에 올리고 Pages 켜기

1. GitHub에서 새 저장소를 만들어요. Public이어야 무료로 Pages를 쓸 수 있어요.
2. 이 폴더의 파일을 폴더 구조 그대로 올려요. 웹에서 **Add file → Upload files**로 드래그해도 돼요.
3. 저장소의 **Settings → Pages**로 가서 아래처럼 설정하고 저장해요.
   - Source: **Deploy from a branch**
   - Branch: **main** / **/(root)**
4. 1~2분 뒤 `https://<아이디>.github.io/<저장소이름>/` 주소로 열려요.

## 6. 팀원에게 공유하기

주소와 팀 코드를 단톡방에 올리면 돼요. 팀원은 처음 체크하거나 일정·파일을 추가할 때 **이름 + 팀 코드**를 한 번만 입력하면 그 기기에서 계속 참여 상태가 유지돼요.

---

## 자주 하는 수정

| 하고 싶은 것 | 방법 |
|---|---|
| 기본 일정 바꾸기 | `index.html`의 `const BASE=[...]` 수정 |
| 팀원이 추가한 항목 정리 | 페이지에서 항목 옆 × 를 두 번 누르면 삭제돼요. 기본 항목은 `index.html`에서만 바뀌어요. |
| 체크리스트 기본 항목 바꾸기 | `const MS=[...]` 수정. 각 카드의 `k` 번호는 바꾸지 마세요. 새 카드는 안 쓴 번호(9, 10…)를 붙여요. |
| 스태프 바꾸기 | `<h2>스태프</h2>` 아래 HTML 수정 |
| 팀 코드 바꾸기 | SQL Editor에서 `update public.team_settings set team_code='새코드';` 실행. 이미 참여한 사람은 그대로 유지돼요. |
| 누구를 빼기 | Table Editor → `members`에서 해당 줄 삭제 |

## 알아둘 점

- **무료 플랜 한도**: 저장 공간 1GB, 파일당 50MB까지예요. 영상은 용량을 줄여서 올려 주세요.
- **자동 일시정지**: 무료 프로젝트는 일주일 넘게 아무도 접속하지 않으면 멈춰요. 대시보드에서 **Restore**를 누르면 다시 켜져요.
- **미리보기 범위**: PDF·이미지·영상·텍스트는 페이지에서 바로 보이고, 한글·엑셀·워드는 내려받아서 열어요.
- **팀 코드 보안**: 팀 코드는 출입 비밀번호 정도의 보안이에요. 코드를 아는 사람은 누구나 참여할 수 있으니 팀 밖에는 공유하지 마세요.
