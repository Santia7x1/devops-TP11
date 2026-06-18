output "postgres_volume_name" {
  description = "Nombre del volumen creado para Postgres"
  value       = docker_volume.postgres_data.name
}

output "grafana_volume_name" {
  description = "Nombre del volumen creado para Grafana"
  value       = docker_volume.grafana_data.name
}

output "prometheus_volume_name" {
  description = "Nombre del volumen creado para Prometheus"
  value       = docker_volume.prometheus_data.name
}
