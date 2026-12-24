# 국정실험실 (NationState Simulator) – 버그 수정본

RisuAI용 국정 운영 시뮬레이션 봇 **국정실험실 v6.0**의 비공식 수정본입니다.
**제가 만든 봇이 아닙니다.** 원본의 권리는 아래 원작자분들께 있습니다.

## 출처

아카라이브와 RisuAI(RisuRealm)에서 가져왔습니다.

| 구분 | 링크 |
|---|---|
| 원작 | https://realm.risuai.net/character/abfaeae2-0e88-426b-9640-1a12b6426932 |
| 1차 개조 | https://realm.risuai.net/character/f0d6b985-df85-41ca-8210-c05035f33aa3 |
| 이 저장소의 원본 (v6.0, 제작: coNNected) | https://realm.risuai.net/character/e3bb1ceb-550c-4a25-a621-4145b8c6b83f |
| 아카라이브 관련 글 (사용 가이드에 링크된 글) | https://arca.live/b/characterai/154778400 |
| 아카라이브 v6.0 사용 가이드 (작성자: 삼겹살) | https://arca.live/b/characterai/154858035 |
| 전용 프롬프트 (미포함) | https://realm.risuai.net/character/023a6e2b-9acb-4f98-bfec-ffdf4fbda8c4 |

## 라이선스

원본 카드의 라이선스 항목이 비어 있어 이 저장소도 별도 라이선스를 부여하지 않습니다.
재사용하려면 원작자에게 문의해 주세요. 원작자가 요청하면 내리겠습니다.

## 구성

- `card/original_v6.0.json`: 수정하지 않은 원본 카드 데이터
- `card/fixed_v6.0-fix1.json`: 수정본 카드 데이터
- `src/`: 수정본을 항목별로 나눈 파일 (프롬프트, 로어북, 정규식, Lua, 타이틀 이미지)

## 수정 내용 (v6.0-fix1)

- 한국어 상태창 양식의 오타 수정: `자출` → `지출`
- 재시도 횟수에 소수를 입력하면 정수로 내림
- `generateStatusLogic`이 성공 시 `true`를 반환
- 로어북(Mode 0, Mode 1, tutorial)과 정규식 `status2`의 조건식 `=`를 `==`로 통일
- 정규식 `request2`가 영어 완료 문구도 인식

## 주의

- **수정본은 RisuAI에서 실행해 검증하지 않았습니다.**
- JSON 카드에는 이미지가 들어 있지 않습니다. 타이틀 이미지는 `src/assets/`에 있습니다.
- 봇 실행에는 RisuAI의 Low Level Access 권한이 필요합니다.
