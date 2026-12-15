# Security Policy

## Reportar una vulnerabilidad
Abre un Security Advisory privado en la pestana Security del repositorio.

## Controles implementados
- CodeQL (GitHub Advanced Security) en cada push y PR
- Dependabot para dependencias, Docker y Actions
- Secret scanning con push protection
- SonarCloud en cada ejecucion del pipeline
- Escaneo de imagen con Trivy antes de publicar
- Publicacion en Docker Hub solo desde main, con aprobacion manual (environment production)
- Credenciales solo en GitHub Secrets
