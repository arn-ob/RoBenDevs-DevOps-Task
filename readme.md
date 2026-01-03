# Readme

## The Full path from Browser to everything

Details:

- Browser: Sends HTTP/HTTPS request
- Ingress: Routes traffic by host/path
- Service (ClusterIP): Load-balances to Pods
- Pod: Application processes request
- PostgreSQL: Stores and returns data

```
┌──────────┐
│ Browser  │
│ (Client) │
└────┬─────┘
     │ HTTPS / HTTP Request
     ▼
┌───────────────┐
│ Ingress       │
│ (NGINX /      │
│ Traefik etc.) │
└────┬──────────┘
     │ Routes based on Host / Path
     ▼
┌────────────────┐
│ Kubernetes     │
│ Service        │
│ (ClusterIP)    │
└────┬───────────┘
     │ Load-balances traffic
     ▼
┌────────────────────┐
│ Pod                │
│ (Backend App)      │
│ Node.js / FastAPI  │
└────┬───────────────┘
     │ DB Connection (TCP 5432)
     ▼
┌────────────────────┐
│ PostgreSQL         │
│ (StatefulSet /    │
│ External DB)      │
└────────────────────┘
```

## How to k8s DNS Resolves services

Every Kubernetes Service automatically gets a DNS name managed by CoreDNS.
Pods inside the cluster can access a Service using its DNS name instead of an IP address.

How it works:
- A Pod sends a DNS request for a Service name.
- CoreDNS receives the request and returns the Service’s ClusterIP.
- kube-proxy routes the traffic and load-balances it across the backend Pods.

## Debug if the ingress or frontend backend not talks

The ingress is not reaching the backend.
First, need to check whether the Service and port are configured correctly.

Need to check:
- The backend Service is deployed properly
- The backend Pods are running
- The Service selector matches the Pod labels
- The backend port number is correct
- The backend is reachable through the Service (test using port-forwarding)

---

## Explain of design Microservice setup

Backend Microservices Desgin

Suppose we are using e-commerce application so here the list of microservice design

- All the module/service deployed in different deployment. One module calling an service
- All the deployment ingress is sigle based url. And serive will connect from sub path. like if using auth module and payment module then the service will acknowledgement by sub path

For Example: 

Auth - https://api.example.com/auth-service
Payment - https://api.example.com/payment-service

If the service need to communicate in internal. Then it will communicate based on the server to service

Auth - http://auth-service
Payment - http://payment-service

---

## Explain How CI secrets are store

CI secrets can be stored in cloud services like AWS Secrets Manager or Google Secret Manager.

Developers can access these secrets through the cloud console and update them as needed.

If you want to manage secrets locally, you can use HashiCorp Vault or Kubernetes Secrets.

## Rollback strategy

If you use gitops then ArgoCD can Rollback from ArgoCD Application History. 

Select you Revision version, then click rollback. I will rollback from the previous version.

If not using any gitops then give an manually patch/set from deployment. 

Example:

```yaml
kubectl set image deployment/backend-api backend-api=arnobdev/api:v2.1.0
```

## Log Investication:

- DB Connnectivity issue: First, check whether the database is running. If the database is private, verify the VPC and IP configuration. If the database is public, check whether CPU usage is high. If the database is running normally, then check the backend service, Verify environment variables. Confirm configuration settings are correct. 
These checks should help resolve the database connectivity issue.

- Backend error: If the backend application is using NestJS or Express, the backend team should send logs with proper tags such as error, warning, and info. This will help investigators understand issues more easily. Logs with the error or critical tags can be sent to Slack as notifications, so investigators can quickly review and act on them. 

- Ingress routing problem: If there is an ingress routing issue, first check the ingress controller (NGINX or Traefik). Verify whether the external service is working or broken. Check the external service error logs. If no issue is found, review the logs of the problematic ingress. If the issue still persists and no errors are visible, try increasing the HPA for the affected service.

