# infra-demo

Plantilla de infraestructura en **Terraform** para desplegar una aplicación web +
API sobre **AWS** (Fargate detrás de un ALB con HTTPS, base de datos PostgreSQL en
RDS, todo dentro de una VPC). Genérica y lista para parametrizar: copia el
`terraform.tfvars.example`, rellena tus valores y aplica.

> ⚠️ **Esto es una base de ejemplo / demo, no una arquitectura de producción.**
> El objetivo es que se entiendan las piezas de AWS y se pueda desplegar rápido.
> Para mantenerlo simple **deliberadamente NO se incluye**:
> - **Autenticación/secretos avanzados**: las credenciales se pasan por variables
>   (`TF_VAR_*`) y van en texto plano en la task de ECS. En producción usa
>   **AWS Secrets Manager** o **SSM Parameter Store** (con `secrets` en la task
>   definition), nunca variables de entorno en claro.
> - **WAF**: no hay **AWS WAF** delante del ALB. En producción conviene asociar un
>   `aws_wafv2_web_acl` al ALB (reglas managed de AWS, rate limiting, etc.).
> - **RDS endurecido**: el módulo `rds` está configurado para *demo* (público,
>   security group allow-all, sin cifrado ni backups). En producción **debe
>   configurarse de forma totalmente distinta** — ver [Notas de producción](#notas-de-seguridad--producción--coste).

## Arquitectura

```
Internet
   │
   ▼
Route53 (alias A) ──► ALB (HTTPS 443, HTTP 80 → 443)
                         │  reglas por host header
            ┌────────────┴────────────┐
            ▼                          ▼
   ECS Fargate (webapp)        ECS Fargate (api)
            │                          │
            └──────────┬───────────────┘
                       ▼
                 RDS PostgreSQL
   (todo dentro de una VPC con subnets públicas/privadas + NAT)
```

## Estructura

```
.
├── main.tf                 # composición de los módulos
├── variables.tf            # variables de entrada (con defaults sensatos)
├── outputs.tf              # outputs útiles tras el apply
├── providers.tf            # provider AWS + required_versions
├── terraform.tfvars.example# plantilla de configuración (cópiala a terraform.tfvars)
├── .github/workflows/
│   └── cicd.yaml          # pipeline CI/CD de ejemplo (build → ECR → ECS)
└── modules/
    ├── vpc/                # VPC, subnets, NAT (terraform-aws-modules/vpc)
    ├── alb/               # ALB + listeners 80/443 + certs + Route53
    ├── ecs/               # cluster, task def, service, SG, target group, autoscaling
    └── rds/               # PostgreSQL (terraform-aws-modules/rds)
```

El módulo `ecs` es reutilizable: se instancia dos veces (webapp y api),
compartiendo el mismo cluster (`create_cluster = false` en la segunda).

## Uso

```bash
# 1. Configura tus valores
cp terraform.tfvars.example terraform.tfvars
$EDITOR terraform.tfvars

# 2. Secretos por variable de entorno (recomendado, no en el tfvars)
export TF_VAR_db_password="..."

# 3. Despliega
terraform init
terraform plan
terraform apply
```

## Requisitos previos

- Terraform >= 1.5.0 y credenciales de AWS configuradas (`aws configure`).
- Certificados **ACM** ya emitidos en la región del despliegue (para el listener 443).
- Una **hosted zone** en Route53 para los registros DNS.
- Imágenes de contenedor publicadas en **ECR** (webapp y api).

## CI/CD: automatización del servicio Node

En `.github/workflows/cicd.yaml` hay un pipeline de **GitHub Actions** de ejemplo
que automatiza el despliegue de un servicio **Node** sobre ECS Fargate. La idea es
que, en lugar de construir y subir imágenes a mano, el flujo quede automatizado.

### Qué hace, paso a paso

1. **Checkout** del repo del servicio (este workflow vive junto al código del
   servicio Node, no junto al Terraform).
2. **Lee la versión** de `package.json` para usarla como tag de la imagen.
3. **Login en AWS** vía OIDC (`role-to-assume`), sin claves estáticas: se asume un
   rol de IAM (`secrets.AWS_ROLE_ARN`). Es la forma recomendada hoy.
4. **Login en ECR** (el registro privado de imágenes Docker de AWS).
5. **Build + tag + push** de la imagen Docker a ECR.
6. **Descarga la task definition** actual del servicio y le **inyecta la nueva
   imagen** (`amazon-ecs-render-task-definition`).
7. **Deploy a ECS** (`amazon-ecs-deploy-task-definition`) con
   `wait-for-service-stability: true`: registra la nueva revisión, ECS hace un
   *rolling update* (levanta tasks nuevas, las pasa el health check del ALB, drena
   las viejas) y el job espera a que el servicio quede estable.

```
git push / dispatch → build imagen → push a ECR → render task def → deploy ECS (rolling) → ALB enruta a las tasks nuevas
```

Encaja directo con la infra de esta plantilla: el `ECR_REPOSITORY`, `ECS_CLUSTER`,
`ECS_SERVICE` y `CONTAINER_NAME` del workflow se corresponden con lo que crea
Terraform (cluster, service y nombre de contenedor del módulo `ecs`).

### Esto es BÁSICO (dev)

El ejemplo está pensado para **desarrollo**: disparo **manual**
(`workflow_dispatch`), pushea siempre el tag **`latest`** además de la versión, y
hace el deploy sin más controles. Es cómodo para iterar rápido, pero **no es lo
que querrías en producción**.

### Qué añadir para PRODUCCIÓN

- **Control de tags y versionado (no `latest`)**: usar tags **inmutables** —
  `vX.Y.Z` + el **git SHA** (p. ej. `myapp-api:1.4.2-a1b2c3d`)— y activar *tag
  immutability* en el repositorio ECR. Así cada deploy es 100% trazable y
  reproducible, y un `latest` mutable no te cambia lo desplegado por sorpresa.
- **Rollbacks**: como cada revisión de la task definition apunta a un tag
  concreto, volver atrás es **redeployar la revisión anterior** (ECS las conserva)
  o el tag anterior. Conviene tenerlo como acción explícita (un workflow de
  rollback o `aws ecs update-service` a la task def previa).
- **Control de migraciones de BD**: las migraciones deben correr de forma
  **controlada y ANTES** de enrutar tráfico a la nueva versión. Lo habitual es un
  job/step dedicado (una *one-off task* de ECS con `aws ecs run-task`, o un step en
  el pipeline) que ejecute las migraciones, con migraciones **idempotentes y
  compatibles hacia atrás** (expand/contract) para no romper las tasks viejas
  durante el rolling update.
- **Más madurez**: disparo por **release/tag** en vez de manual, **environments**
  con aprobaciones manuales para prod, gates de **tests/lint/scan de imagen**, y
  separar `dev` / `staging` / `prod`.

## Las piezas de AWS, explicadas

Mini-guía de los componentes que monta esta plantilla, pensada para alguien que
está aterrizando en AWS.

### Load balancing (ALB)

El **Application Load Balancer (ALB)** es la puerta de entrada pública. Es un
balanceador de capa 7 (HTTP/HTTPS), así que entiende *hosts* y *paths* y puede
enrutar según ellos. En este proyecto (`modules/alb`):

- **Listener 80 → 443**: todo el tráfico HTTP se redirige a HTTPS (301). El TLS
  se termina en el ALB con certificados **ACM** (el primero es el por defecto, el
  resto se sirven por **SNI** según el dominio).
- **Listener 443 + reglas por *host header***: una sola entrada pública sirve
  varios servicios. Las reglas (`aws_lb_listener_rule`) miran el dominio de la
  petición y la mandan al *target group* correcto:
  - `example.com`, `www.example.com` → target group de la **webapp** (prioridad 100)
  - `api.example.com` → target group de la **api** (prioridad 200)
  - si nada coincide, el listener responde un `503` fijo.
- **Target groups**: cada servicio ECS tiene el suyo (`target_type = "ip"`, porque
  Fargate usa `awsvpc` y cada task tiene su propia IP). El ALB hace **health
  checks** (`health_check_path`); si una task no responde sano, deja de enviarle
  tráfico y ECS la reemplaza.
- **Reparto de carga**: el ALB distribuye las peticiones entre todas las tasks
  sanas del target group, repartidas además entre las dos AZ → tolerancia a fallos.

Flujo: `Route53 (alias) → ALB:443 → regla por host → target group → task ECS sana`.

### Autoscaling (ECS + Application Auto Scaling)

Aquí hay **dos niveles** de escalado que conviene no confundir:

1. **Número de tasks (lo que hace esta plantilla)** — *horizontal scaling*.
   Se usa **Application Auto Scaling** sobre el `desired_count` del servicio ECS
   (`modules/ecs`):
   - `min`/`max` tasks (por defecto 1 a 3, configurable por variable).
   - Política **Target Tracking** sobre la métrica
     `ECSServiceAverageCPUUtilization`: AWS intenta mantener la CPU media en el
     objetivo (`autoscaling_cpu_target`, 75% por defecto). Si sube, **añade**
     tasks; si baja, **quita** tasks.
   - *Cooldowns* (`scale_in/out_cooldown`) para no oscilar.
   - Como el autoscaling gestiona `desired_count`, en el servicio se usa
     `lifecycle { ignore_changes = [desired_count] }` para que Terraform no pelee
     con el escalador.
   - Las tasks nuevas se registran solas en el target group del ALB → el balanceo
     y el escalado trabajan juntos: más carga → más tasks → el ALB reparte entre
     todas.

2. **Tamaño de cada task** — *vertical scaling*. Es ajustar `cpu`/`memory` de la
   task definition (256/512 aquí). No es automático: se cambia el valor y se
   redespliega.

> 💡 Otras métricas habituales para escalar: memoria
> (`ECSServiceAverageMemoryUtilization`), número de peticiones por target del ALB
> (`ALBRequestCountPerTarget`), o **scheduled scaling** si la carga es predecible.

## Notas de seguridad / producción / coste

Recordatorio: esto es una **demo**. Antes de llevarlo a producción, como mínimo:

- **RDS — reconfigurar por completo.** En esta plantilla está como *demo*:
  `publicly_accessible = true`, security group **allow-all (0.0.0.0/0)**, sin
  cifrado, sin backups y sin Multi-AZ. En producción debería ser **prácticamente
  otro módulo**:
  - instancia en **subnets privadas**, `publicly_accessible = false`;
  - acceso permitido **solo desde el security group de ECS** (no `0.0.0.0/0`);
  - `storage_encrypted = true` (KMS), `backup_retention_period > 0`,
    `deletion_protection = true`, `skip_final_snapshot = false`;
  - `multi_az = true` para alta disponibilidad;
  - credenciales gestionadas con **Secrets Manager**.
- **Secretos**: sin autenticación/gestión avanzada en la demo. En producción usa
  **Secrets Manager / SSM** e inyéctalos como `secrets` en la task definition, no
  como variables de entorno en claro.
- **WAF**: no incluido. Añade un **AWS WAF (`aws_wafv2_web_acl`)** asociado al ALB.
- **Coste**: defaults orientados a **free tier** (`db.t3.micro`, 20 GB, sin
  Multi-AZ, sin backups, un único NAT Gateway compartido).
- Nunca commitees `terraform.tfvars` ni los `*.tfstate` (ya están en `.gitignore`):
  contienen secretos.
