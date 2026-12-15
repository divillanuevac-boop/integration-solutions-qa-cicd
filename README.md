# integration-solutions-qa-cicd

Proyecto de calculadora en JavaScript con pruebas unitarias en Jest, empaquetado en Docker y entregado mediante un pipeline CI/CD en GitHub Actions, con análisis de calidad (SonarCloud) y seguridad (GitHub Advanced Security y Trivy).

## Tecnologías

| Área | Herramienta |
|---|---|
| Lenguaje y pruebas | JavaScript, Jest |
| Contenedores | Docker, Docker Hub |
| CI/CD | GitHub Actions |
| Calidad de código | SonarCloud |
| Seguridad | CodeQL, Dependabot, Secret scanning, Trivy |

## Estrategia de branching (GitFlow)

| Rama | Propósito |
|---|---|
| `main` | Código en producción. Solo recibe merges desde `release/*` y `hotfix/*` |
| `develop` | Integración de funcionalidades |
| `feature/*` | Nuevas funcionalidades (`feature/docker`, `feature/ci-pipeline`, `feature/security`, `feature/readme`) |
| `release/*` | Preparación de versiones (`release/1.0.0`) |
| `hotfix/*` | Correcciones urgentes sobre producción |

`main` y `develop` están protegidas: todo cambio entra mediante Pull Request, con los checks `Pruebas unitarias` y `Analisis SonarQube` en verde.

```mermaid
gitGraph
   commit id: "initial import"
   branch develop
   checkout develop
   branch "feature/docker"
   commit id: "Dockerfile"
   checkout develop
   merge "feature/docker"
   branch "feature/ci-pipeline"
   commit id: "pipeline"
   checkout develop
   merge "feature/ci-pipeline"
   branch "feature/security"
   commit id: "CodeQL"
   checkout develop
   merge "feature/security"
   branch "release/1.0.0"
   commit id: "changelog"
   checkout main
   merge "release/1.0.0" tag: "v1.0.0"
   branch "hotfix/fixes"
   commit id: "trivy, image, cross-spawn"
   checkout main
   merge "hotfix/fixes" tag: "v1.0.1"
   checkout develop
   merge main
```

## Pipeline CI/CD

Archivo: `.github/workflows/ci.yml`

| Job | Cuándo corre | Qué hace |
|---|---|---|
| **Pruebas unitarias** | Push y PR | Instala dependencias (`npm ci`), ejecuta Jest y genera cobertura |
| **Analisis SonarQube** | Después de las pruebas | Envía código y cobertura a SonarCloud |
| **Build, escaneo y publicacion** | Solo push a `main` | Construye la imagen Docker, la escanea con Trivy y la publica en Docker Hub |

Los jobs son secuenciales: si fallan las pruebas o el análisis, la imagen no se publica.

## Despliegue continuo seguro

- La publicación solo ocurre desde `main`.
- El job de publicación usa el *environment* `production`, que exige **aprobación manual**.
- La imagen se escanea con **Trivy** y el pipeline se detiene si hay vulnerabilidades críticas con corrección disponible.
- Las credenciales (`DOCKERHUB_USERNAME`, `DOCKERHUB_TOKEN`, `SONAR_TOKEN`) están en GitHub Secrets, nunca en el código.
- El token de Docker Hub tiene solo permisos de lectura y escritura.
- El contenedor se ejecuta con un usuario sin privilegios (`USER node`).

### El escaneo de seguridad en acción

Tras la primera release, el escaneo de Trivy **bloqueó la publicación** de la imagen en dos ocasiones. Cada caso se corrigió con una rama `hotfix/*` y quedó documentado en los commits:

| Hotfix | Problema detectado | Solución |
|---|---|---|
| `hotfix/fix-trivy-action-version` | La versión `0.28.0` de `trivy-action` ya no existe tras el compromiso de sus tags en 2026 | Actualizar a la versión segura `0.35.0` |
| `hotfix/fix-docker-image-vulnerabilities` | 3 vulnerabilidades críticas en el npm incluido en la imagen base `node:20-alpine` | Migrar a `node:24-alpine` y eliminar npm de la imagen final |
| `hotfix/fix-cross-spawn-vulnerability` | `CVE-2026-137199` en la dependencia `cross-spawn` | Actualizar la dependencia y regenerar `package-lock.json` |

## Imagen en Docker Hub

https://hub.docker.com/r/TU_USUARIO_DOCKERHUB/integration-solutions-qa

```bash
docker pull TU_USUARIO_DOCKERHUB/integration-solutions-qa:latest
docker run --rm TU_USUARIO_DOCKERHUB/integration-solutions-qa:latest
```

## Análisis de código y seguridad

- **SonarCloud:** calidad, duplicación y cobertura en cada ejecución, con Quality Gate.
- **CodeQL** en cada push y Pull Request, y semanalmente (`.github/workflows/codeql.yml`).
- **Dependabot** para npm, Docker y GitHub Actions (`.github/dependabot.yml`).
- **Secret scanning** con push protection.
- Política de seguridad en [SECURITY.md](SECURITY.md).

## Versiones

| Versión | Tipo | Descripción |
|---|---|---|
| v1.0.0 | Release | Primera versión con pipeline completo |
| v1.0.1 | Hotfix | Correcciones de seguridad en pipeline, imagen y dependencias |

## Ejecutar en local

```bash
npm install
npm test
npm run test:coverage

docker build -t qa-local .
docker run --rm qa-local
```

## Commits

Se usan mensajes en formato *Conventional Commits* (`feat:`, `fix:`, `ci:`, `build:`, `test:`, `docs:`, `chore:`), de modo que cada paso del trabajo queda documentado en el historial.
