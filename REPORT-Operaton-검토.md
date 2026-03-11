# PolyON-BPMN — Operaton(=Camunda 7 후속) 원본 검토 리포트

**프로젝트 폴더**: `/Users/cmars/@Dev/PolyON-Module/PolyON-BPMN`

- **업스트림**: [operaton/operaton](https://github.com/operaton/operaton)
- **타깃 저장소**: `https://github.com/jupiter-ai-agent/PolyON-BPMN.git`

---

## 1. Operaton 개요 (업스트림 기준)

- **정의**: JVM에서 동작하는 **BPMN 2.0 프로세스 엔진**.
- **배경**: Camunda 7(2025-10 EoL) 후속. **Camunda 7.24와 호환**.
- **구성요소**
  - **Engine**(BPMN/DMN)
  - **REST API**
  - **Webapps**: Cockpit/Tasklist/Admin
- **기술 스택**: Java 17+ (17/21/25 테스트), Maven 멀티모듈, Webapps는 Angular 1.8.2.

근거: 업스트림 README/AGENTS.

---

## 2. 배포 모델(PolyON 관점 핵심)

Operaton은 “한 가지 고정된 서버 제품”이라기보다, **엔진을 어디에 올리느냐**가 핵심입니다.

### 2.1 Application-managed (권장: PolyON 모듈화에 유리)

- Spring / Spring Boot / Quarkus / Jakarta EE 등 애플리케이션 안에 엔진을 포함.
- 장점
  - **설정/SSO/보안 정책을 앱 레벨에서 강하게 제어 가능**
  - PolyON PRC(DB/SMTP/Auth 등)를 **환경변수 → application.yaml**로 자연스럽게 매핑 가능
- 단점
  - PolyON-BPMN 자체가 **Spring Boot 기반 런타임 앱**(래퍼+앱)이 되어야 함

근거: [Process Engine Bootstrapping](https://docs.operaton.org/docs/documentation/user-guide/process-engine/process-engine-bootstrapping).

### 2.2 Shared/container-managed (Tomcat/WildFly 등)

- 컨테이너가 엔진을 관리하고, `bpm-platform.xml` 등으로 구성.
- 장점: 전통적인 WAS 배포에 적합.
- 단점: PolyON 운영에서는 **단일 모듈로 단순화하기 어려움**(WAS 설정/보안/SSO가 복잡해짐).

---

## 3. DB/스키마/운영

- 다중 DB 지원(H2, PostgreSQL, MySQL/MariaDB, Oracle, SQL Server, DB2 등).
- Spring Boot Starter에서 `operaton.bpm.database.schema-update` 등으로 스키마 업데이트 전략을 제어.
- PolyON에서는 **PostgreSQL을 표준 DB**로 가정하는 것이 자연스럽고, PRC `database` claim으로 충분.

---

## 4. SSO(OIDC) 가능성 및 리스크

### 4.1 중요한 발견

Spring Boot 통합 설정에 OAuth2 Identity Provider 관련 설정이 존재합니다.

- `operaton.bpm.oauth2.identity-provider.enabled`
- `operaton.bpm.oauth2.sso-logout.enabled`

또한 Spring Security 표준 설정(`spring.security.oauth2.client.*`)을 함께 구성하는 흐름이 문서로 안내됩니다.

근거:
- [Spring Boot Integration / Configuration](https://docs.operaton.org/docs/documentation/user-guide/spring-boot-integration/configuration)
- [Activate OAuth2](https://docs.operaton.org/docs/documentation/user-guide/spring-boot-integration/spring-security)

### 4.2 리스크(실무 관점)

- 문서가 “work in progress” 성격이 있어, **Keycloak 연동에 필요한 필수 키(issuer, registration/provider, user-name-attribute 등)** 를 확정해야 함.
- Webapps 경로(`/operaton`)를 Ingress 하위 경로로 운영할 때 쿠키(SameSite/Secure)·CSRF(target-origin)도 함께 맞춰야 함.

---

## 5. PolyON-BPMN 모듈 설계 제안(리포트 결론)

### 5.1 저장소 운영 방식

- **업스트림 소스 미포함** (AppEngine/Auto/Canvas/Channel과 동일한 래퍼 방식)
- 이 저장소는 래퍼만 보관
  - `Dockerfile`, `entrypoint.sh`
  - `polyon-module/module.yaml`
  - `README.md`
  - `REPORT-Operaton-검토.md`

### 5.2 PRC 매핑(초안)

- **database**: PostgreSQL (필수)
- **auth**: Keycloak OIDC (권장)
- **smtp**: (선택) 메일 기능을 쓸 경우
- **objectStorage**: (선택) 커스텀 앱/첨부 정책에 따라 검토

### 5.3 구현 방향(2가지)

- **방향 A(권장)**: Spring Boot Starter 기반으로 PolyON-BPMN 런타임 앱을 만들고(Operaton 의존성 포함) OIDC/보안을 앱 레벨에서 통제
- **방향 B**: Tomcat 기반 distro/이미지에 설정만 주입 (빠르지만 OIDC/Ingress 경로 튜닝이 까다로울 수 있음)

---

## 6. 다음 확인(후속)

1. Keycloak 기준으로 필요한 `spring.security.oauth2.client.registration/provider` 키 확정
2. `/operaton` 기준 Ingress 운영 시 쿠키/CSRF 설정 정리
3. Health endpoint(Actuator/Operaton health indicator) 확인 → `module.yaml` health 설계

