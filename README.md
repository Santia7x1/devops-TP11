# TP11 — Infraestructura como Código con Terraform

## Recursos creados

| Recurso | Tipo | Módulo |
|---|---|---|
| Red app (`*-app-dev`) | `docker_network` | network |
| Red monitoring (`*-monitoring-dev`) | `docker_network` | network |
| Volumen Postgres | `docker_volume` | storage |
| Volumen Grafana | `docker_volume` | storage |
| Volumen Prometheus | `docker_volume` | storage |
| Contenedor Postgres | `docker_container` | app |
| Contenedor Backend (×N) | `docker_container` | app |
| Contenedor Frontend | `docker_container` | app |

## Uso

Ejecutar en bash
```bash
# Copiar y editar variables
cp terraform.tfvars.example terraform.tfvars

# Ciclo completo
terraform init
terraform validate
terraform plan
terraform apply

# Ver outputs
terraform output

# Destruir
terraform destroy

Multi-entorno
# Desarrollo (defaults)
terraform apply

# Producción
terraform apply -var-file=envs/prod/terraform.tfvars
Estructura de módulos
modules/
├── network/   → redes Docker con subnets dedicadas
├── storage/   → volúmenes persistentes con labels
└── app/       → contenedores con healthchecks y dependencias
---------
El concepto central del TP11 es el “state file”: Terraform no ejecuta comandos directamente contra la infraestructura, sino que compara el estado deseado (tu código HCL) contra el estado actual (lo que está en `terraform.tfstate`) y calcula solo los cambios necesarios. Eso significa que si corrés `terraform apply` dos veces sin cambiar nada, la segunda vez no hace nada. Y si alguien modifica la infraestructura manualmente fuera de Terraform, el próximo `terraform plan` te muestra la diferencia. Por eso el `terraform.tfstate` es el archivo más importante del proyecto y nunca debe ir al repositorio: contiene contraseñas, IPs y otros datos sensibles en texto plano.
