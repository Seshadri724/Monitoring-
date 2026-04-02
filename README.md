# 📊 Monitoring Stack (Prometheus + Grafana + Alertmanager)

A professional-grade observability stack built with the `kube-prometheus-stack` Helm chart, optimized for **Minikube** and integrated with **Telegram** for real-time alerting.

---

## 🏗️ Architecture & Features

This project implements the **Four Golden Signals** (Latency, Traffic, Errors, Saturation) for a sample Node.js application:

-   **📈 Prometheus**: Scrapes metrics from the cluster and application every 15 seconds. High-resolution alerts for performance and health.
-   **🖼️ Grafana**: Pre-configured sidecar to automatically inject dashboards via ConfigMaps. Includes a custom "Application Metrics" dashboard.
-   **🚨 Alertmanager**: Routes fires and resolutions to a **Telegram Bot** using custom HTML templates.
-   **⚙️ Node Exporter & Kube State Metrics**: Full visibility into node resources and Kubernetes object statuses.
-   **📦 Instrumented App**: A sample Node.js app that tracks HTTP request rates, status codes, and latencies.

---

## 📁 Directory Structure

```bash
monitoring-project/
├── helm/
│   └── kube-prometheus-stack/
│       └── values.yaml               # Minikube + Telegram configuration
├── prometheus/
│   ├── rules/
│   │   └── application-alerts.yaml   # Custom Pod & HTTP alert rules
│   └── configmaps/
│       └── custom-dashboards.yaml    # Automated Grafana dashboard injection
├── app/
│   ├── server.js                     # Instrumented Node.js application
│   └── deployment.yaml               # K8s manifest with Prometheus annotations
├── scripts/
│   ├── install.sh                    # Automated stack deployment
│   └── load-test.sh                  # Traffic generation script
└── README.md
```

---

## 🛠️ Prerequisites

-   **Minikube** installed and running.
-   **kubectl** and **Helm** installed.
-   **Telegram Bot**:
    -   Create one via [@BotFather](https://t.me/botfather) and get the `bot_token`.
    -   Get your chat ID via [@IDBot](https://t.me/myidbot) or [@get_id_bot](https://t.me/get_id_bot).

---

## 🚀 Installation

1.  **Configure Credentials**:
    Open `helm/kube-prometheus-stack/values.yaml` and update the Telegram credentials:
    ```yaml
    telegram_configs:
    - bot_token: 'YOUR_BOT_TOKEN'
      chat_id: YOUR_CHAT_ID
    ```

2.  **Run Deployment**:
    ```bash
    chmod +x ./scripts/install.sh
    ./scripts/install.sh
    ```

3.  **Verify Status**:
    ```bash
    kubectl get pods -n monitoring
    kubectl get pods -l app=myapp
    ```

---

## 🧪 Testing and Verification

### 1. Accessing Dashboards
-   **Grafana** (Port 3000):
    `kubectl port-forward svc/kube-prometheus-stack-grafana 3000:80 -n monitoring`
    *Login: `admin` / `prom-operator`*
-   **Prometheus** (Port 9090):
    `kubectl port-forward svc/kube-prometheus-stack-prometheus 9090:9090 -n monitoring`

### 2. Generate Traffic
Run the load test script to see the RPS surge and trigger alerts:
```bash
./scripts/load-test.sh
```

### 3. Check Alerts
Visit the Prometheus UI alert tab or check your Telegram bot. You should see alerts like `HighHTTPErrorRate` when the `/error` endpoint is hammered.

---

## 🧹 Cleanup

To remove the monitoring stack and sample app:
```bash
helm uninstall kube-prometheus-stack -n monitoring
kubectl delete namespace monitoring
kubectl delete -f ./app/deployment.yaml
```
