# Retail Store GitOps (Argo CD)

Kho cấu hình triển khai GitOps cho đồ án **NT548.R12 — Công nghệ DevOps và Ứng dụng**, quản lý trạng thái cụm **Amazon EKS 1.36** thông qua **Argo CD** theo mô hình **App-of-Apps** cho cả hai môi trường `retail-dev` và `retail-prod`.

- **Kho mã nguồn chính:** [DevOps-retails-shop](https://github.com/hoi3dkhoiche-byte/DevOps-retails-shop)

## Thành phần quản lý

- **Root & Platform:** Argo CD (`retail-root`), External Secrets Operator, Argo Rollouts, AWS Load Balancer Controller, Metrics Server, Prometheus & Grafana (`kube-prometheus-stack`).
- **Ứng dụng (`retail-dev` & `retail-prod`):** 5 microservices (`ui`, `catalog`, `cart`, `checkout`, `orders`) ghim bất biến theo mã băm `@sha256`, tách biệt theo namespace, NetworkPolicy, `SecretStore` / `ExternalSecret` và ALB Ingress riêng.
- **Quy trình promote `dev` → `prod`:** Môi trường `dev` tự động đồng bộ và tự động promote UI Blue/Green; môi trường `prod` yêu cầu bằng chứng nghiệm thu `accepted.json`, đồng bộ thủ công trên Argo CD và promote UI Blue/Green thủ công qua Argo Rollouts.

## Cấu trúc thư mục

```text
.
├── argocd/                  # Application gốc retail-root (App-of-Apps)
├── bootstrap/               # Helm chart khởi tạo Namespace, AppProject, StorageClass và Platform Apps
├── applications/            # Helm chart cấu hình SecretStore, ExternalSecret, NetworkPolicy, Ingress và 5 dịch vụ
├── argocd-secrets/          # Đồng bộ bí mật vận hành Argo CD qua ESO
├── platform/                # Giá trị cấu hình các thành phần nền tảng
├── platform-resources/      # PodMonitor, PrometheusRule và Dashboard Grafana
├── environments/            # Cấu hình và danh sách image digest cho dev và prod
├── profiles/                # Cấu hình tài nguyên tối ưu cho nhóm node management
├── scripts/                 # Công cụ kiểm tra release, cấu hình, ngân sách tài nguyên và nghiệm thu dev
├── tests/                   # Bộ kiểm thử hợp đồng GitOps và Helm rendering
├── validate.py              # Trình kiểm định tổng thể toàn bộ đồ thị GitOps offline
├── config.yaml              # Thông số cụm EKS đích (không chứa mật khẩu)
└── versions.yaml            # Khóa phiên bản Helm chart nền tảng
```
