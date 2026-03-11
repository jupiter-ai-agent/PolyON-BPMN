# PolyON-BPMN

**Operaton**을 Spring Boot 기반(Application-managed)으로 구동하는 PolyON 모듈입니다.  
업스트림: [operaton/operaton](https://github.com/operaton/operaton)

## 특징

- **엔진/REST/Webapps**: `operaton-bpm-spring-boot-starter-webapp`, `operaton-bpm-spring-boot-starter-rest`
- **SSO**: Keycloak OIDC (`operaton-bpm-spring-boot-starter-security` + `spring.security.oauth2.client.*`)
- **DB**: PostgreSQL (PRC `database` claim)
- **Webapps 경로**: 기본 `/operaton` (예: `https://bpmn.<baseDomain>/operaton/app/`)

## 로컬 빌드

```bash
cd /Users/cmars/@Dev/PolyON-Module/PolyON-BPMN
docker build -t polyon-bpmn:0.1.0 .
```

## 문서

- 검토 리포트: `REPORT-Operaton-검토.md`
- PolyON 모듈 매니페스트: `polyon-module/module.yaml`

